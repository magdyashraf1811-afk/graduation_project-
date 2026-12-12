import 'package:flutter/material.dart';
import 'package:athaar_app/api/api_exception.dart';
import 'package:athaar_app/api/availability_service.dart';
import 'package:athaar_app/api/booking_api.dart';
import 'package:athaar_app/api/api_format.dart';
import 'package:athaar_app/providers/tickets_provider.dart';
import 'book_your_visit_screen2.dart';
import 'contact_details_screen.dart';
import 'models/availability_info.dart';
import 'models/booking_draft.dart';
import 'models/museum_option.dart';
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
import 'widgets/booking/time_slot_selector.dart';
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

  /// رد الـ API (المواعيد والأسعار واللغات والدول وطرق الدفع)
  AvailabilityInfo? _info;
  bool _loadingInfo = false;
  String? _infoError;
  int _requestId = 0; // عشان نتجاهل الردود القديمة لو اليوزر غيّر اختياره بسرعة
  TimeSlot? _selectedSlot;

  // ---- الخطوة 2 ----
  int _adults = 1;
  int _children = 0;
  int _students = 0;
  TicketCategory _category = TicketCategory.egyptian; // بتحدد الأسعار
  ApiCountry? _nationality; // جنسية الزائر من القايمة (من الـ API)
  ApiLanguage? _selectedLanguage;

  /// أقصى عدد زوار في الحجز الواحد: من السيرفر (maxPeople)
  /// ولو لسه ماجاش: الروبوت 10 والباقي 30.
  int get _maxTotal =>
      _info?.maxPeople ?? (_selectedType == TicketType.robot ? 10 : 30);

  int get _totalVisitors => _adults + _children + _students;

  /// أسعار الفئة المختارة (من الـ API)
  TicketPrices get _prices => _info!.priceFor(_category);

  bool get _isEgyptian => _category == TicketCategory.egyptian;

  /// اللغة مطلوبة لو السيرفر قال كده (الروبوت والـ Self-guided)
  bool get _needsLanguage =>
      _info?.languageRequired ?? (_selectedType != TicketType.regular);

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

  // ======================= المواعيد والأسعار من الـ API =======================

  /// بتجيب المواعيد والأسعار واللغات... للمتحف والتاريخ ونوع التذكرة المختارين
  Future<void> _loadInfo() async {
    final museum = _selectedMuseum;
    final date = _selectedDate;
    if (museum == null || date == null) {
      setState(() {
        _info = null;
        _selectedSlot = null;
        _infoError = null;
      });
      return;
    }

    final id = ++_requestId;
    setState(() {
      _loadingInfo = true;
      _infoError = null;
    });
    try {
      final info = await AvailabilityService.fetch(
        museumId: museum.id,
        date: date,
        tourType: tourTypeToApi(_selectedType),
      );
      if (!mounted || id != _requestId) return;
      setState(() {
        _info = info;
        _loadingInfo = false;
        // نحافظ على الموعد المختار لو لسه متاح، وإلا نشيله
        final keep = info.times.where(
              (t) => t.time == _selectedSlot?.time && t.available,
        );
        _selectedSlot = keep.isNotEmpty ? keep.first : null;
        // اللغة المختارة لسه موجودة؟
        if (_selectedLanguage != null &&
            !info.languages.any((l) => l.code == _selectedLanguage!.code)) {
          _selectedLanguage = null;
        }
        // لو الحد الأقصى اتغير نقلّل الأعداد
        _clampVisitors();
      });
    } on ApiException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _info = null;
        _loadingInfo = false;
        _infoError = e.message;
      });
    } catch (e) {
      debugPrint('AVAILABILITY ERROR: $e');
      if (!mounted || id != _requestId) return;
      setState(() {
        _info = null;
        _loadingInfo = false;
        _infoError = 'Could not reach the server';
      });
    }
  }

  /// لو المجموع أكبر من الحد نقلّل (طالب ثم طفل ثم بالغ) وفاضل زائر على الأقل
  void _clampVisitors() {
    var extra = _totalVisitors - _maxTotal;
    if (extra <= 0) return;
    final cutStudents = extra < _students ? extra : _students;
    _students -= cutStudents;
    extra -= cutStudents;
    final cutChildren = extra < _children ? extra : _children;
    _children -= cutChildren;
    extra -= cutChildren;
    if (extra > 0) _adults = (_adults - extra).clamp(1, _maxTotal);
  }

  // ======================= التذكرة والحجز =======================

  TicketModel _buildTicket({String? bookingRef}) {
    final museum = _selectedMuseum ?? MuseumOption.all.first;
    return TicketModel(
      museumName: museum.name,
      date: _selectedDate != null
          ? VisitDateField.format(_selectedDate!)
          : 'Nov 15,2026',
      time: _selectedSlot?.rangeLabel ?? '',
      // التذكرة العادية من غير لغة جولة
      language: _needsLanguage ? (_selectedLanguage?.name ?? '') : 'Self-paced',
      visitorType: _visitorType,
      imageAsset: museum.imageAsset,
      bookingRef: bookingRef ?? '${museum.refPrefix}-${DateTime.now().millisecondsSinceEpoch}',
      type: _selectedType,
    );
  }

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
  Future<void> _goNext() async {
    if (_selectedMuseum == null) {
      _showMessage('Please choose a museum');
      return;
    }
    if (_selectedDate == null) {
      _showMessage('Please choose a visit date');
      return;
    }
    // لو الداتا لسه ماجتش (أو فشلت) نحاول تاني قبل ما نكمل
    if (_info == null && !_loadingInfo) await _loadInfo();
    if (_loadingInfo) return; // لسه بيحمّل
    if (_info == null) {
      _showMessage(_infoError ?? 'Could not load available times');
      return;
    }
    if (_selectedSlot == null) {
      _showMessage('Please choose a time');
      return;
    }
    setState(() => _step = 2);
  }

  /// Continue: نتأكد من البيانات وبعدين نفتح خطوات الـ checkout
  /// (بيانات التواصل ← كود التحقق ← الدفع ← تأكيد الحجز)
  Future<void> _startCheckout() async {
    final info = _info;
    final slot = _selectedSlot;
    if (_selectedMuseum == null || _selectedDate == null || info == null) {
      _showMessage('Please choose a museum and date');
      return;
    }
    if (slot == null) {
      _showMessage('Please choose a time');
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
    // الأماكن المتبقية في الموعد (الروبوت)
    if (slot.remaining != null && _totalVisitors > slot.remaining!) {
      _showMessage('Only ${slot.remaining} places left for this time');
      return;
    }
    // حجز شخص واحد في الروبوت بيتقبل بس لو الرحلة فيها مكان فردي
    if (_totalVisitors == 1 &&
        slot.remainingSingle != null &&
        slot.remainingSingle! <= 0) {
      _showMessage('Single bookings are full for this time. Add another visitor or choose another time.');
      return;
    }

    final draft = BookingDraft(
      info: info,
      museumId: _selectedMuseum!.id,
      visitDate: toApiDate(_selectedDate!),
      timeCode: slot.time,
      tourType: tourTypeToApi(_selectedType),
      languageCode: _needsLanguage ? _selectedLanguage!.code : null,
      ticketTypeLabel: switch (_selectedType) {
        TicketType.regular => 'Museum Ticket',
        TicketType.robot => 'Robot Tour',
        _ => 'Self-Guided Tour',
      },
      museumName: _selectedMuseum!.name,
      dateLabel: VisitDateField.format(_selectedDate!),
      timeLabel: slot.rangeLabel,
      languageLabel: _needsLanguage ? _selectedLanguage!.name : null,
      adults: _adults,
      children: _children,
      students: _students,
      category: _category,
      prices: _prices,
      nationalityCode: _isEgyptian ? 'EG' : _nationality?.code,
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

  /// بتتنفّذ لما اليوزر يدوس Confirm Booking: بتبعت الحجز للسيرفر (كل الأنواع).
  /// لو فشل بترمي ApiException والشاشة بتعرض الرسالة.
  Future<TicketModel> _createTicket(BookingDraft draft) async {
    try {
      final result = await BookingApi.create(draft);
      return _buildTicket(
        bookingRef: result.qrCode ?? (result.id != null ? 'BK-${result.id}' : null),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 409) {
        // الوقت اتملى: نحدّث المواعيد ونرجّع للخطوة 1 عشان تختاري وقت تاني
        await _loadInfo();
        if (mounted) setState(() => _step = 1);
      }
      rethrow;
    }
  }

  /// بتفضّي كل اختيارات الحجز وترجّع الشاشة للخطوة 1
  void _resetForm() {
    setState(() {
      _step = 1;
      _selectedType = TicketType.regular;
      _selectedMuseum = null;
      _selectedDate = null;
      _info = null;
      _infoError = null;
      _loadingInfo = false;
      _selectedSlot = null;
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
                    child: (_step == 1 || _info == null)
                        ? _buildStep1()
                        : _buildStep2(),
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
              _selectedSlot = null;
            });
            _loadInfo(); // المواعيد والأسعار بتختلف حسب نوع التذكرة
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
            _loadInfo();
          },
        ),
        const SizedBox(height: 22),
        const _SectionLabel('Date'),
        VisitDateField(
          selectedDate: _selectedDate,
          onChanged: (date) {
            setState(() => _selectedDate = date);
            _loadInfo();
          },
        ),
        const SizedBox(height: 22),
        const _SectionLabel('Time'),
        _buildTimes(),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildTimes() {
    const hint = TextStyle(color: Color(0xFFB0B0B0), fontSize: 13);
    if (_selectedMuseum == null || _selectedDate == null) {
      return const Text('Choose a museum and a date to see available times',
          style: hint);
    }
    if (_loadingInfo) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Color(0xFFE6B84A),
            ),
          ),
        ),
      );
    }
    if (_infoError != null || _info == null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              _infoError ?? 'Could not load available times',
              style: const TextStyle(color: Color(0xFFE5484D), fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: _loadInfo,
            child: const Text(
              'Retry',
              style: TextStyle(color: Color(0xFFE6B84A)),
            ),
          ),
        ],
      );
    }
    return TimeSlotSelector(
      slots: _info!.times,
      selected: _selectedSlot?.time,
      onChanged: (slot) => setState(() => _selectedSlot = slot),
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
          VisitDropdownField<ApiCountry>(
            label: 'Nationality',
            placeholder: 'Select your nationality',
            icon: Icons.public,
            // الدول من الـ API (من غير مصر لأن الفئة دي لغير المصريين)
            options: _info!.countries.where((c) => c.code != 'EG').toList(),
            value: _nationality,
            labelOf: (c) => c.label,
            onChanged: (c) => setState(() => _nationality = c),
          ),
        ],
        // اللغة بتظهر للروبوت والـ Self-guided بس
        if (_needsLanguage) ...[
          const SizedBox(height: 22),
          VisitDropdownField<ApiLanguage>(
            label: 'Tour language',
            placeholder: 'Choose your tour language',
            icon: Icons.translate,
            options: _info!.languages,
            value: _selectedLanguage,
            labelOf: (l) => l.name,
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
