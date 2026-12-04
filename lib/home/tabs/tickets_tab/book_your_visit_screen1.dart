import 'package:flutter/material.dart';
import 'package:athaar_app/api/api_exception.dart';
import 'package:athaar_app/api/api_format.dart';
import 'package:athaar_app/api/bookings_service.dart';
import 'package:athaar_app/providers/tickets_provider.dart';
import 'book_your_visit_screen2.dart';
import 'contact_details_screen.dart';
import 'models/booking_draft.dart';
import 'models/museum_option.dart';
import 'models/nationality_option.dart';
import 'models/ticket_category.dart';
import 'models/ticket_model1.dart';
import 'models/ticket_type.dart';
import 'widgets/booking/booking_progress_bar.dart';
import 'widgets/booking/step_action_button.dart';
import 'widgets/booking/step_header.dart';
import 'widgets/booking/ticket_category_tabs.dart';
import 'widgets/booking/ticket_type_selector.dart';
import 'widgets/booking/view_tickets_button.dart';
import 'widgets/booking/visit_date_field.dart';
import 'widgets/booking/visit_dropdown_field.dart';
import 'widgets/booking/visit_time_selector.dart';
import 'widgets/booking/visitor_counters_card.dart';
import 'widgets/important_info_dialog.dart';
import 'widgets/max_tickets_dialog.dart';

class BookYourVisitScreen1 extends StatefulWidget {
  /// true لما الشاشة تتفتح من تفاصيل المتحف (محتاجة زرار رجوع)
  final bool showBackButton;

  const BookYourVisitScreen1({super.key, this.showBackButton = false});

  @override
  State<BookYourVisitScreen1> createState() => _BookYourVisitScreen1State();
}

class _BookYourVisitScreen1State extends State<BookYourVisitScreen1> {
  int _step = 1; // 1 = Visit details، 2 = Who is visiting?

  // ---- الخطوة 1 ----
  TicketType _selectedType = TicketType.regular;
  MuseumOption? _selectedMuseum;
  DateTime? _selectedDate;
  String _selectedTime = VisitTimeSelector.times.first;
  Set<String> _fullTimes = {}; // الأوقات المقفولة (من الـ API)

  // ---- الخطوة 2 ----
  int _adults = 1;
  int _children = 0;
  int _students = 0;
  TicketCategory _category = TicketCategory.egyptian; // بتحدد الأسعار
  NationalityOption? _nationality; // جنسية الزائر من القايمة
  TourLanguageOption? _selectedLanguage;

  /// أقصى عدد زوار في الحجز الواحد (المجموع): الروبوت 10، الباقي 30
  static const int _robotMaxTotal = 10;
  static const int _defaultMaxTotal = 30;

  int get _maxTotal =>
      _selectedType == TicketType.robot ? _robotMaxTotal : _defaultMaxTotal;

  int get _totalVisitors => _adults + _children + _students;
  /// أسعار النوع (عادية/روبوت/Self-guided) × الفئة المختارة
  TicketPrices get _prices => _category.pricesFor(_selectedType);

  bool get _isEgyptian => _category == TicketCategory.egyptian;

  /// اللغة مطلوبة للروبوت والـ Self-guided بس (العادية مش محتاجاها)
  bool get _needsLanguage => _selectedType != TicketType.regular;

  /// الوصف اللي بيظهر في التذكرة
  String get _visitorType {
    final who = _category.label;
    final n = _totalVisitors;
    return '$who · $n ${n == 1 ? 'visitor' : 'visitors'}';
  }

  @override
  void initState() {
    super.initState();
    // لما الشاشة تتفتح من "Book Now" في تفاصيل المتحف (الشاشة بتتبني وقتها بالظبط).
    // أما لما ندخل من تاب Tickets، النافذة بتتفتح من home_screen.dart.
    if (widget.showBackButton) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ImportantInfoDialog.show(context);
      });
    }
  }

  void _showMessage(String text) {
    debugPrint('MSG: $text');
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  // ======================= الأوقات المقفولة =======================

  /// بتحدّث الأوقات المقفولة، ولو الوقت المختار اتقفل بتنقل لأول وقت متاح
  void _setFullTimes(Set<String> fullTimes) {
    setState(() {
      _fullTimes = fullTimes;
      if (_fullTimes.contains(_selectedTime)) {
        _selectedTime = VisitTimeSelector.times.firstWhere(
              (t) => !_fullTimes.contains(t),
          orElse: () => _selectedTime,
        );
      }
    });
  }

  /// بتجيب الأوقات المقفولة من السيرفر (للروبوت بس، ولمتحف محدد)
  Future<void> _refreshSlots() async {
    if (_selectedType != TicketType.robot ||
        _selectedDate == null ||
        _selectedMuseum == null) {
      _setFullTimes({});
      return;
    }
    try {
      final closed = await BookingsService.getUnavailableTimes(
        museumId: _selectedMuseum!.id,
        date: _selectedDate!,
        tourType: 'robot',
      );
      if (!mounted) return;
      _setFullTimes(
        VisitTimeSelector.times
            .where((t) => closed.contains(toApiTime(t)))
            .toSet(),
      );
    } on ApiException catch (e) {
      _showMessage(e.message);
    } catch (e, st) {
      debugPrint('REAL ERROR: $e');
      debugPrint('$st');
      _showMessage('Could not reach the server');
    }
  }

  // ======================= التذكرة والحجز =======================

  TicketModel _buildTicket({String? bookingRef}) {
    final museum = _selectedMuseum ?? MuseumOption.all.first;
    final language = _selectedLanguage ?? TourLanguageOption.all.first;
    return TicketModel(
      museumName: museum.name,
      date: _selectedDate != null
          ? VisitDateField.format(_selectedDate!)
          : 'Nov 15,2026',
      time: _selectedTime,
      // التذكرة العادية من غير لغة جولة
      language: _needsLanguage ? language.label : 'Self-paced',
      visitorType: _visitorType,
      imageAsset: museum.imageAsset,
      bookingRef: bookingRef ?? _localBookingRef(museum),
      type: _selectedType,
    );
  }

  /// كود محلي مؤقت للتذاكر اللي لسه مش مربوطة بالـ API
  String _localBookingRef(MuseumOption museum) =>
      '${museum.refPrefix}-${DateTime.now().millisecondsSinceEpoch}';

  /// بتفتح شاشة التذاكر. بنرجّع الشاشة للخطوة 1 قبل ما نفتح، عشان لما ندوس
  /// Book a New Ticket ونرجع، نلاقي الخطوة الأولى مش التانية.
  void _openTicketScreen(TicketModel ticket) {
    setState(() => _step = 1);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookYourVisitScreen2(ticket: ticket),
      ),
    );
  }

  /// Next: نتأكد من بيانات الخطوة 1 وبعدين نروح للخطوة 2
  void _goNext() {
    if (_selectedMuseum == null) {
      _showMessage('Please choose a museum');
      return;
    }
    if (_selectedDate == null) {
      _showMessage('Please choose a visit date');
      return;
    }
    setState(() => _step = 2);
  }

  /// Continue: نتأكد من البيانات وبعدين نفتح خطوات الـ checkout
  /// (بيانات التواصل ← كود التحقق ← الدفع ← تأكيد الحجز)
  Future<void> _startCheckout() async {
    if (_selectedMuseum == null) {
      _showMessage('Please choose a museum');
      return;
    }
    if (_selectedDate == null) {
      _showMessage('Please choose a visit date');
      return;
    }
    if (_needsLanguage && _selectedLanguage == null) {
      _showMessage('Please choose a tour language');
      return;
    }

    if (_totalVisitors > _maxTotal) {
      await MaxTicketsDialog.show(context, max: _maxTotal);
      return;
    }

    final draft = BookingDraft(
      ticketTypeLabel: switch (_selectedType) {
        TicketType.regular => 'Museum Ticket',
        TicketType.robot => 'Robot Tour',
        _ => 'Self-Guided Tour',
      },
      museumName: _selectedMuseum!.name,
      dateLabel: VisitDateField.format(_selectedDate!),
      timeLabel: _selectedTime,
      languageLabel: _needsLanguage ? _selectedLanguage!.label : null,
      adults: _adults,
      children: _children,
      students: _students,
      category: _category,
      prices: _prices,
      nationality: _isEgyptian ? 'Egypt (مصر)' : _nationality?.name,
    );

    final ticket = await Navigator.push<TicketModel>(
      context,
      MaterialPageRoute(
        builder: (_) => ContactDetailsScreen(
          draft: draft,
          onConfirmBooking: _createTicket,
        ),
      ),
    );

    // رجع من غير تذكرة = اليوزر رجع بدري، نفضل في الخطوة 2
    if (ticket == null || !mounted) return;

    TicketsProvider.instance.addTicket(ticket);
    _resetForm(); // الحجز الجديد يبدأ من الصفر
    _openTicketScreen(ticket);
  }

  /// بتتنفّذ لما اليوزر يدوس Confirm Booking: الروبوت بيتحجز من السيرفر،
  /// والباقي محلي لسه. لو فشل بترمي ApiException والشاشة بتعرض الرسالة.
  Future<TicketModel> _createTicket(BookingDraft draft) async {
    if (_selectedType == TicketType.robot) {
      try {
        final qr = await BookingsService.createBooking(
          museumId: _selectedMuseum!.id,
          date: _selectedDate!,
          uiTime: _selectedTime,
          tourType: 'robot',
          isEgyptian: _isEgyptian,
          isStudent: _students > 0,
          tourLanguage: _selectedLanguage!.apiValue,
        );
        return _buildTicket(bookingRef: qr); // الـ QR من السيرفر
      } on SlotFullException {
        // الوقت اتملى: نحدّث الأوقات ونرجّع للخطوة 1 عشان تختاري وقت تاني
        await _refreshSlots();
        if (mounted) setState(() => _step = 1);
        rethrow;
      }
    }
    return _buildTicket();
  }

  /// بتفضّي كل اختيارات الحجز وترجّع الشاشة للخطوة 1
  void _resetForm() {
    setState(() {
      _step = 1;
      _selectedType = TicketType.regular;
      _selectedMuseum = null;
      _selectedDate = null;
      _selectedTime = VisitTimeSelector.times.first;
      _fullTimes = {};
      _adults = 1;
      _children = 0;
      _students = 0;
      _category = TicketCategory.egyptian;
      _nationality = null;
      _selectedLanguage = null;
    });
  }

  void _openMyBooking() {
    final tickets = TicketsProvider.instance.tickets;
    _openTicketScreen(tickets.isNotEmpty ? tickets.last : _buildTicket());
  }

  // ======================= العدّادات =======================

  void _onCounterChanged(VisitorKind kind, int value) {
    setState(() {
      switch (kind) {
        case VisitorKind.adult:
          _adults = value;
        case VisitorKind.child:
          _children = value;
        case VisitorKind.student:
          _students = value;
      }
    });
  }

  /// "View Discounts & Free Admission"
  /// TODO: ابعتي لي تفاصيل الخصومات والدخول المجاني وأحطها هنا.
  void _showDiscountsInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF171717),
        title: const Text(
          'Discounts & Free Admission',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        content: const Text(
          'Details will be available soon.',
          style: TextStyle(color: Color(0xFFB0B0B0)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFFE6B84A)),
            ),
          ),
        ],
      ),
    );
  }

  // ======================= الواجهة =======================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // في الخطوة 2: زرار الرجوع بتاع السيستم بيرجّع للخطوة 1 مش بيقفل الشاشة
      canPop: _step == 1,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 1);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              children: [
                BookingProgressBar(step: _step),
                const SizedBox(height: 18),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(_step), // كل خطوة تبدأ من فوق
                    child: _step == 1 ? _buildStep1() : _buildStep2(),
                  ),
                ),
                const SizedBox(height: 12),
                if (_step == 1)
                  StepActionButton(label: 'Next', onPressed: _goNext)
                else
                  StepActionButton(
                    label: 'Continue',
                    onPressed: _startCheckout,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StepHeader(
          step: 1,
          title: 'Book your',
          highlight: 'museum visit',
          subtitle: 'Plan your journey through Egyptian history',
          onBack: widget.showBackButton ? () => Navigator.pop(context) : null,
        ),
        const SizedBox(height: 20),
        // View My Tickets: قبل نوع التذكرة، وبيظهر بس لو فيه تذكرة محجوزة
        ListenableBuilder(
          listenable: TicketsProvider.instance,
          builder: (context, _) {
            if (TicketsProvider.instance.tickets.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ViewTicketsButton(onPressed: _openMyBooking),
            );
          },
        ),
        const _SectionLabel('Ticket type'),
        TicketTypeSelector(
          selected: _selectedType,
          onChanged: (type) {
            setState(() {
              _selectedType = type;
              // لو المجموع أكبر من الحد الجديد (مثلاً الروبوت 10) نقلّله
              var extra = _totalVisitors - _maxTotal;
              for (final k in [VisitorKind.student, VisitorKind.child]) {
                if (extra <= 0) break;
                final cur = k == VisitorKind.student ? _students : _children;
                final cut = extra < cur ? extra : cur;
                if (k == VisitorKind.student) {
                  _students -= cut;
                } else {
                  _children -= cut;
                }
                extra -= cut;
              }
              if (extra > 0) _adults -= extra;
            });
            _refreshSlots();
          },
        ),
        const SizedBox(height: 22),
        VisitDropdownField<MuseumOption>(
          label: 'Museum',
          placeholder: 'Select your destination',
          icon: Icons.account_balance,
          options: MuseumOption.all,
          value: _selectedMuseum,
          labelOf: (m) => m.name,
          onChanged: (museum) {
            setState(() => _selectedMuseum = museum);
            _refreshSlots(); // الأوقات بتتحدث للمتحف الجديد
          },
        ),
        const SizedBox(height: 22),
        const _SectionLabel('Date'),
        VisitDateField(
          selectedDate: _selectedDate,
          onChanged: (date) {
            setState(() => _selectedDate = date);
            _refreshSlots();
          },
        ),
        const SizedBox(height: 22),
        const _SectionLabel('Time'),
        VisitTimeSelector(
          selected: _selectedTime,
          unavailable: _fullTimes,
          onChanged: (time) => setState(() => _selectedTime = time),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StepHeader(
          step: 2,
          title: 'Who is',
          highlight: 'visiting?',
          subtitle: 'Pick a ticket category and how many of each',
          onBack: () => setState(() => _step = 1),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Expanded(child: _SectionLabel('Select ticket')),
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x26E6B84A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_totalVisitors ${_totalVisitors == 1 ? 'visitor' : 'visitors'}',
                style: const TextStyle(
                  color: Color(0xFFE6B84A),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        TicketCategoryTabs(
          selected: _category,
          onChanged: (TicketCategory category) => setState(() {
            _category = category;
            if (category == TicketCategory.egyptian) _nationality = null;
          }),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _showDiscountsInfo,
          child: const Text(
            'View Discounts & Free Admission',
            style: TextStyle(
              color: Color(0xFFE6B84A),
              fontSize: 13,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: Color(0xFFE6B84A),
            ),
          ),
        ),
        const SizedBox(height: 16),
        VisitorCountersCard(
          adultCount: _adults,
          childCount: _children,
          studentCount: _students,
          category: _category,
          prices: _prices,
          onChanged: _onCounterChanged,
          maxTotal: _maxTotal,
          // الرسالة بتظهر لما العدد يوصل الحد (10 روبوت / 30 الباقي)
          onMaxReached: () =>
              MaxTicketsDialog.show(context, max: _maxTotal),
        ),
        // الجنسية بتظهر بس مع Other Nationality و Expatriate
        if (!_isEgyptian) ...[
          const SizedBox(height: 22),
          VisitDropdownField<NationalityOption>(
            label: 'Nationality',
            placeholder: 'Select your nationality',
            icon: Icons.public,
            options: NationalityOption.all,
            value: _nationality,
            labelOf: (n) => n.name,
            onChanged: (n) => setState(() => _nationality = n),
          ),
        ],
        // اللغة بتظهر للروبوت والـ Self-guided بس
        if (_needsLanguage) ...[
          const SizedBox(height: 22),
          VisitDropdownField<TourLanguageOption>(
            label: 'Tour language',
            placeholder: 'Choose your tour language',
            icon: Icons.translate,
            options: TourLanguageOption.all,
            value: _selectedLanguage,
            labelOf: (l) => l.label,
            onChanged: (lang) => setState(() => _selectedLanguage = lang),
          ),
        ],
        const SizedBox(height: 12),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}