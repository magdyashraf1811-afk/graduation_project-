import 'ticket_category.dart';

int? _asInt(Object? v) => v is num ? v.toInt() : null;

/// موعد واحد من الـ API (مثلاً 09:00 - 11:00)
class TimeSlot {
  final String time; // "09:00" (ده اللي بيتبعت في الحجز)
  final String label; // "09:00 AM"
  final String rangeLabel; // "09:00 AM - 11:00 AM"
  final int? remaining; // الأماكن المتبقية (null = مفيش حد)
  final int? remainingSingle; // أماكن الحجز الفردي (الروبوت)
  final int extraPrice;
  final bool available;

  const TimeSlot({
    required this.time,
    required this.label,
    required this.rangeLabel,
    required this.remaining,
    required this.remainingSingle,
    required this.extraPrice,
    required this.available,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> j) {
    final time = j['time']?.toString() ?? '';
    final label = j['label']?.toString() ?? time;
    return TimeSlot(
      time: time,
      label: label,
      rangeLabel: j['rangeLabel']?.toString() ?? label,
      remaining: _asInt(j['remaining']),
      remainingSingle: _asInt(j['remainingSingle']),
      extraPrice: _asInt(j['extraPrice']) ?? 0,
      available: j['available'] != false,
    );
  }
}

/// أسعار فئة واحدة (بالغ / طفل / طالب) بالعملة
class TicketPrices {
  final int adult;
  final int child;
  final int student;
  final String currency;

  const TicketPrices({
    required this.adult,
    required this.child,
    required this.student,
    required this.currency,
  });

  factory TicketPrices.fromJson(Map<String, dynamic> j, String fallbackCurrency) {
    return TicketPrices(
      adult: _asInt(j['adult']) ?? 0,
      child: _asInt(j['child']) ?? 0,
      student: _asInt(j['student']) ?? 0,
      currency: j['currency']?.toString() ?? fallbackCurrency,
    );
  }
}

class ApiCountry {
  final String code; // EG, SA, ... أو other
  final String name;
  final String label; // "Egypt (مصر)"
  final String? dialCode; // "+20" (null مع other)

  const ApiCountry({
    required this.code,
    required this.name,
    required this.label,
    required this.dialCode,
  });

  factory ApiCountry.fromJson(Map<String, dynamic> j) {
    final name = j['name']?.toString() ?? '';
    return ApiCountry(
      code: j['code']?.toString() ?? '',
      name: name,
      label: j['label']?.toString() ?? name,
      dialCode: j['dialCode']?.toString(),
    );
  }

  /// العلم (إيموجي) من كود الدولة
  String get flag {
    if (code.length != 2) return '🌍';
    return String.fromCharCodes(
      code.toUpperCase().codeUnits.map((c) => c + 127397),
    );
  }
}

class ApiLanguage {
  final String code; // ar, en, fr...
  final String name;
  const ApiLanguage({required this.code, required this.name});

  factory ApiLanguage.fromJson(Map<String, dynamic> j) => ApiLanguage(
    code: j['code']?.toString() ?? '',
    name: j['name']?.toString() ?? '',
  );
}

class ApiPaymentMethod {
  final String code; // cash, card, wallet, instapay, apple_pay
  final String name;
  const ApiPaymentMethod({required this.code, required this.name});

  factory ApiPaymentMethod.fromJson(Map<String, dynamic> j) =>
      ApiPaymentMethod(
        code: j['code']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
      );
}

/// رد GET /api/bookings/availability كامل: المواعيد والأسعار واللغات والدول...
class AvailabilityInfo {
  final int museumId;
  final String museumName;
  final String tourType;
  final int maxPeople; // أقصى عدد زوار في الحجز الواحد
  final int? sharedCapacity;
  final bool languageRequired;
  final String currency;
  final List<TimeSlot> times;
  final List<ApiCountry> countries;
  final List<ApiLanguage> languages;
  final List<ApiPaymentMethod> paymentMethods;
  final Map<String, TicketPrices> priceTable;

  const AvailabilityInfo({
    required this.museumId,
    required this.museumName,
    required this.tourType,
    required this.maxPeople,
    required this.sharedCapacity,
    required this.languageRequired,
    required this.currency,
    required this.times,
    required this.countries,
    required this.languages,
    required this.paymentMethods,
    required this.priceTable,
  });

  factory AvailabilityInfo.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        ((j[key] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => f(e.cast<String, dynamic>()))
            .toList();

    final museum = (j['museum'] as Map?)?.cast<String, dynamic>() ?? {};
    final currency = j['currency']?.toString() ?? 'EGP';
    final table = <String, TicketPrices>{};
    ((j['priceTable'] as Map?) ?? const {}).forEach((k, v) {
      if (v is Map) {
        table[k.toString()] =
            TicketPrices.fromJson(v.cast<String, dynamic>(), currency);
      }
    });

    return AvailabilityInfo(
      museumId: _asInt(museum['id']) ?? 0,
      museumName: museum['name']?.toString() ?? '',
      tourType: j['tourType']?.toString() ?? '',
      maxPeople: _asInt(j['maxPeople']) ?? 10,
      sharedCapacity: _asInt(j['sharedCapacity']),
      languageRequired: j['languageRequired'] == true,
      currency: currency,
      times: list('times', TimeSlot.fromJson),
      countries: list('countries', ApiCountry.fromJson),
      languages: list('languages', ApiLanguage.fromJson),
      paymentMethods: list('paymentMethods', ApiPaymentMethod.fromJson),
      priceTable: table,
    );
  }

  /// أسعار الفئة المختارة (مصري / أجنبي / مقيم)
  TicketPrices priceFor(TicketCategory category) =>
      priceTable[category.apiCode] ??
          TicketPrices(adult: 0, child: 0, student: 0, currency: currency);
}