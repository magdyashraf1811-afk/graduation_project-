import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:athaar_app/home/tabs/tickets_tab/models/ticket_model1.dart';
import 'package:athaar_app/home/tabs/tickets_tab/models/ticket_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TicketsProvider extends ChangeNotifier {
  TicketsProvider._();

  static final TicketsProvider instance = TicketsProvider._();

  /// المفتاح اللي بنخزّن تحته التذاكر في الموبايل
  static const _storageKey = 'saved_tickets';

  final List<TicketModel> _tickets = [];

  List<TicketModel> get tickets => List.unmodifiable(_tickets);

  ///لو اليوزر عنده تذكرة Self-Guide (بتفتح Horus)
  bool get hasSelfGuidedTicket =>
      _tickets.any((t) => t.type == TicketType.selfGuided);

  /// بتحمّل التذاكر المحفوظة. بتتنادى مرة واحدة وقت فتح التطبيق (في main).
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null) return;

      final list = jsonDecode(raw) as List<dynamic>;
      _tickets
        ..clear()
        ..addAll(
          list.map((e) => TicketModel.fromJson(e as Map<String, dynamic>)),
        );
      notifyListeners();
    } catch (e) {
      // لو الداتا المحفوظة بايظة منوقعش التطبيق
      debugPrint('Could not load saved tickets: $e');
    }
  }

  void addTicket(TicketModel ticket) {
    _tickets.add(ticket);
    notifyListeners();
    _save();
  }

  /// بتمسح كل التذاكر المحفوظة (مثلاً عند تسجيل الخروج)
  Future<void> clear() async {
    _tickets.clear();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (e) {
      debugPrint('Could not clear tickets: $e');
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_tickets.map((t) => t.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Could not save tickets: $e');
    }
  }

  Future<void> load() async {}
}