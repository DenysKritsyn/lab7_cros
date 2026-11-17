import 'dart:convert';

import 'package:nova_poshta_mail_tracker/data/models/saved_phone.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service responsible for persisting user data locally via SharedPreferences.
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _shipmentsPrefix = 'favorite_shipments_';
  static const String _phonesPrefix = 'saved_phones_';

  String _shipmentsKey(String? userId) =>
      '$_shipmentsPrefix${userId ?? 'guest'}';

  String _phonesKey(String? userId) => '$_phonesPrefix${userId ?? 'guest'}';

  /// Loads favorite shipments for [userId], initializing with default demo data
  /// on first launch.
  Future<List<Shipment>> loadFavoriteShipments(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _shipmentsKey(userId);
    final rawJson = prefs.getString(key);

    if (rawJson == null) {
      await saveFavoriteShipments(userId, Shipment.defaultFavoriteShipments);
      return List<Shipment>.from(Shipment.defaultFavoriteShipments);
    }

    try {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .map((item) => Shipment.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List<Shipment>.from(Shipment.defaultFavoriteShipments);
    }
  }

  /// Saves favorite [shipments] for [userId] into SharedPreferences.
  Future<void> saveFavoriteShipments(
    String? userId,
    List<Shipment> shipments,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _shipmentsKey(userId);
    final encoded = jsonEncode(shipments.map((s) => s.toJson()).toList());
    await prefs.setString(key, encoded);
  }

  /// Loads saved phone numbers for [userId], initializing with default numbers
  /// on first launch.
  Future<List<SavedPhone>> loadSavedPhones(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _phonesKey(userId);
    final rawJson = prefs.getString(key);

    if (rawJson == null) {
      await saveSavedPhones(userId, SavedPhone.defaultPhones);
      return List<SavedPhone>.from(SavedPhone.defaultPhones);
    }

    try {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .map((item) => SavedPhone.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List<SavedPhone>.from(SavedPhone.defaultPhones);
    }
  }

  /// Saves [phones] for [userId] into SharedPreferences.
  Future<void> saveSavedPhones(
    String? userId,
    List<SavedPhone> phones,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _phonesKey(userId);
    final encoded = jsonEncode(phones.map((p) => p.toJson()).toList());
    await prefs.setString(key, encoded);
  }
}

