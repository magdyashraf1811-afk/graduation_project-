import 'package:flutter/material.dart';
import 'package:athaar_app/api/api_exception.dart';
import 'package:athaar_app/api/api_format.dart';
import 'package:athaar_app/api/bookings_service.dart';
import 'package:athaar_app/providers/tickets_provider.dart';
import 'book_your_visit_screen2.dart';
import 'models/museum_option.dart';
import 'models/ticket_model1.dart';
import 'models/ticket_type.dart';
import 'widgets/booking_tabs.dart';
import 'widgets/choice_tabs.dart';
import 'widgets/continue_payment_button.dart';
import 'widgets/ticket_type_selector.dart';
import 'widgets/visit_date_field.dart';
import 'widgets/visit_dropdown_field.dart';
import 'widgets/visit_header.dart';
import 'widgets/visit_time_selector.dart';

class BookYourVisitScreen1 extends StatefulWidget {
  /// true لما الشاشة تتفتح من تفاصيل المتحف (محتاجة زرار رجوع)
  final bool showBackButton;

  const BookYourVisitScreen1({super.key, this.showBackButton = false});

  @override
  State<BookYourVisitScreen1> createState() => _BookYourVisitScreen1State();
}

class _BookYourVisitScreen1State extends State<BookYourVisitScreen1> {
  TicketType _selectedType = TicketType.regular;
  MuseumOption? _selectedMuseum;
  TourLanguageOption? _selectedLanguage;
  DateTime? _selectedDate;
  String _selectedTime = VisitTimeSelector.times.first;
  Set<String> _fullTimes = {}; // الأوقات المقفولة (من الـ API)
  bool _isEgyptian = true;
  bool _isStudent = false;
  bool _booking = false; // عشان نمنع الدوس مرتين

  /// نوع الزائر اللي بيظهر في التذكرة
  String get _visitorType {
    if (!_isEgyptian) return 'Foreigner';
    return _isStudent ? 'Student' : 'Egyptian';
  }

  void _showMessage(String text) {
    debugPrint('MSG: $text');
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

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

  TicketModel _buildTicket({String? bookingRef}) {
    final museum = _selectedMuseum ?? MuseumOption.all.first;
    final language = _selectedLanguage ?? TourLanguageOption.all.first;
    return TicketModel(
      museumName: museum.name,
      date: _selectedDate != null
          ? VisitDateField.format(_selectedDate!)
          : 'Nov 15,2026',
      time: _selectedTime,
      language: language.label,
      visitorType: _visitorType,
      imageAsset: museum.imageAsset,
      bookingRef: bookingRef ?? _localBookingRef(museum),
      type: _selectedType,
    );
  }

  /// كود محلي مؤقت للتذاكر اللي لسه مش مربوطة بالـ API
  String _localBookingRef(MuseumOption museum) =>
      '${museum.refPrefix}-${DateTime.now().millisecondsSinceEpoch}';

  void _openTicketScreen(TicketModel ticket) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookYourVisitScreen2(ticket: ticket),
      ),
    );
  }

  /// Continue: الروبوت بيتحجز من السيرفر، والباقي محلي لسه
  Future<void> _bookTicket() async {
    if (_selectedMuseum == null) {
      _showMessage('Please choose a museum');
      return;
    }
    if (_selectedDate == null) {
      _showMessage('Please choose a visit date');
      return;
    }
    if (_selectedLanguage == null) {
      _showMessage('Please choose a tour language');
      return;
    }
    if (_booking) return;

    TicketModel ticket;

    if (_selectedType == TicketType.robot) {
      setState(() => _booking = true);
      try {
        final qr = await BookingsService.createBooking(
          museumId: _selectedMuseum!.id,
          date: _selectedDate!,
          uiTime: _selectedTime,
          tourType: 'robot',
          isEgyptian: _isEgyptian,
          isStudent: _isStudent,
          tourLanguage: _selectedLanguage!.apiValue,
        );
        ticket = _buildTicket(bookingRef: qr); // الـ QR من السيرفر
      } on SlotFullException catch (e) {
        _showMessage(e.message);
        await _refreshSlots(); // نقفل الوقت اللي اتملى
        if (mounted) setState(() => _booking = false);
        return;
      } on ApiException catch (e) {
        _showMessage(e.message);
        if (mounted) setState(() => _booking = false);
        return;
      } catch (e) {
        debugPrint('ERROR: $e');
        _showMessage('Could not reach the server');
        if (mounted) setState(() => _booking = false);
        return;
      }
      if (!mounted) return;
      setState(() => _booking = false);
    } else {
      ticket = _buildTicket();
    }

    TicketsProvider.instance.addTicket(ticket);
    _openTicketScreen(ticket);
  }

  void _openMyBooking() {
    final tickets = TicketsProvider.instance.tickets;
    _openTicketScreen(tickets.isNotEmpty ? tickets.last : _buildTicket());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // زرار الرجوع: بيظهر بس لما الشاشة تتفتح من تفاصيل المتحف
                if (widget.showBackButton)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_outlined,
                        color: Color(0xFFE6B84A),
                      ),
                    ),
                  ),
                const VisitHeader(),
                const SizedBox(height: 20),
                ListenableBuilder(
                  listenable: TicketsProvider.instance,
                  builder: (context, _) => BookingTabs(
                    isMyBookingSelected: false,
                    showMyBooking: TicketsProvider.instance.tickets.isNotEmpty,
                    onMyBookingTap: _openMyBooking,
                  ),
                ),
                const SizedBox(height: 20),
                TicketTypeSelector(
                  selected: _selectedType,
                  onChanged: (type) {
                    setState(() => _selectedType = type);
                    _refreshSlots();
                  },
                ),
                const SizedBox(height: 20),
                VisitDropdownField<MuseumOption>(
                  label: 'Choose a Museum',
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
                const SizedBox(height: 20),
                const _SectionLabel('Select Date'),
                VisitDateField(
                  selectedDate: _selectedDate,
                  onChanged: (date) {
                    setState(() => _selectedDate = date);
                    _refreshSlots();
                  },
                ),
                const SizedBox(height: 20),
                const _SectionLabel('Select Time'),
                VisitTimeSelector(
                  selected: _selectedTime,
                  unavailable: _fullTimes,
                  onChanged: (time) => setState(() => _selectedTime = time),
                ),
                const SizedBox(height: 20),
                VisitDropdownField<TourLanguageOption>(
                  label: 'Tour Language',
                  placeholder: 'Choose your tour language',
                  icon: Icons.translate,
                  options: TourLanguageOption.all,
                  value: _selectedLanguage,
                  labelOf: (l) => l.label,
                  onChanged: (lang) => setState(() => _selectedLanguage = lang),
                ),
                const SizedBox(height: 20),
                const _SectionLabel('Nationality'),
                ChoiceTabs(
                  options: const ['Egyptian', 'Foreign'],
                  selectedIndex: _isEgyptian ? 0 : 1,
                  onChanged: (index) => setState(() {
                    _isEgyptian = index == 0;
                    if (!_isEgyptian) _isStudent = false;
                  }),
                ),
                const SizedBox(height: 20),
                const _SectionLabel('Are you a Student?'),
                ChoiceTabs(
                  options: const ['Yes', 'No'],
                  // لو أجنبي: مفيش اختيار والتابة مقفولة
                  selectedIndex: !_isEgyptian ? -1 : (_isStudent ? 0 : 1),
                  enabled: _isEgyptian,
                  onChanged: (index) => setState(() => _isStudent = index == 0),
                ),
                if (!_isEgyptian)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Student tickets are available for Egyptian visitors only',
                      style: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ),
                const SizedBox(height: 24),
                ContinuePaymentButton(onPressed: _bookTicket),
              ],
            ),
          ),
        ),
      ),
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