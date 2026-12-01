import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// نافذة "Important Information" اللي بتظهر لما اليوزر يدخل يحجز
class ImportantInfoDialog extends StatelessWidget {
  const ImportantInfoDialog({super.key});

  /// بتفتح النافذة (مع بلور للشاشة اللي وراها)
  static Future<void> show(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: const ImportantInfoDialog(),
      ),
    );
  }

  static const _gold = Color(0xFFE6B84A);
  static const _cardBg = Color(0xFF171717);
  static const _border = Color(0x33E6B84A);
  static const _grey = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return Dialog(
      backgroundColor: const Color(0xFF0D0D0D),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0x80E6B84A)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _openingHoursCard(),
                      _textCard(
                        'Transferability and Refunds: ',
                        'All booked tickets are non-transferable and '
                            'non-refundable, unless a request is submitted at '
                            'least 48 hours prior to the scheduled tour time.',
                      ),
                      _textCard(
                        'Photography & Video: ',
                        'Personal cameras & mobiles are permitted except in '
                            'designated Tutankhamun Galleries areas. '
                            'Commercial use requires written permission.',
                      ),
                      _textCard(
                        'Prohibited Items: ',
                        'Flash photography, tripods, selfie sticks, drones, '
                            'and live streaming are not allowed.',
                      ),
                      _textCard(
                        'Group & School Bookings: ',
                        'Agencies contact booking@gem.eg - '
                            'Schools contact learning@gem.eg',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue to Booking',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Important Information',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Grand Egyptian Museum & Visit Guidelines',
                style: TextStyle(
                  color: _grey,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x26E6B84A),
            ),
            child: const Icon(Icons.close, size: 16, color: _gold),
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  /// كارت نصه: عنوان بالبولد + الشرح
  Widget _textCard(String title, String body) {
    return _card(
      child: Text.rich(
        TextSpan(
          style: const TextStyle(color: Colors.white, fontSize: 12, height: 1.4),
          children: [
            TextSpan(
              text: title,
              style: const TextStyle(fontWeight: FontWeight.w700, color: _gold),
            ),
            TextSpan(text: body),
          ],
        ),
      ),
    );
  }

  Widget _openingHoursCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Museum Opening Hours (Grand Egyptian Museum):',
            style: TextStyle(
              color: _gold,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _hoursRow(
            'Sun, Mon, Tue, Thu, Fri',
            'Complex 8:30 AM - 7:00 PM -\nGalleries 9:00 AM - 6:00 PM',
          ),
          const SizedBox(height: 8),
          _hoursRow(
            'Wednesday & Saturday',
            'Complex 8:30 AM - 10:00 PM -\nGalleries 9:00 AM - 9:00 PM',
          ),
          const SizedBox(height: 8),
          const Text(
            'Last entry is 1 hour before galleries closing time.',
            style: TextStyle(
              color: _grey,
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hoursRow(String days, String hours) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            days,
            style: const TextStyle(color: _grey, fontSize: 11, height: 1.4),
          ),
        ),
        Expanded(
          flex: 6,
          child: Text(
            hours,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}