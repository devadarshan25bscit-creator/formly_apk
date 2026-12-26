import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/help_center_entity.dart';

/// Persists local Help Centre support tickets, feedback, and info reports.
class HelpCenterController extends ChangeNotifier {
  HelpCenterController({this._prefs});

  final SharedPreferences? _prefs;
  final List<HelpTicketEntity> _tickets = [];

  List<HelpTicketEntity> get tickets => List.unmodifiable(_tickets);

  Future<SharedPreferences> get _instance async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<void> load() async {
    final prefs = await _instance;
    final raw = prefs.getString(AppConstants.helpTicketsStorageKey);
    if (raw == null || raw.trim().isEmpty) return;

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _tickets
        ..clear()
        ..addAll(
          decoded.map(
            (e) => HelpTicketEntity.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          ),
        );
    } catch (_) {
      _tickets.clear();
    }
    notifyListeners();
  }

  /// Creates and persists a ticket, returning the generated reference ID.
  Future<HelpTicketEntity> submitTicket({
    required HelpTicketType type,
    required String subject,
    required String message,
    String? tag,
    int? rating,
  }) async {
    final now = DateTime.now();
    final refSuffix = (now.millisecondsSinceEpoch % 100000)
        .toString()
        .padLeft(5, '0');
    final prefix = switch (type) {
      HelpTicketType.support => 'SUP',
      HelpTicketType.feedback => 'FDB',
      HelpTicketType.reportInfo => 'RPT',
    };

    final ticket = HelpTicketEntity(
      id: '$prefix-$refSuffix',
      type: type,
      subject: subject.trim(),
      message: message.trim(),
      createdAt: now,
      tag: tag,
      rating: rating,
    );
    _tickets.insert(0, ticket);
    notifyListeners();
    await _save();
    return ticket;
  }

  Future<void> deleteTicket(String id) async {
    _tickets.removeWhere((item) => item.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await _instance;
    await prefs.setString(
      AppConstants.helpTicketsStorageKey,
      jsonEncode(_tickets.map((t) => t.toJson()).toList()),
    );
  }
}
