import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nova_poshta_mail_tracker/data/auth/auth_repository.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:nova_poshta_mail_tracker/data/storage/local_storage_service.dart';

/// ChangeNotifier provider that manages the list of favorite shipments,
/// searching by TTN, editing personal notes, and deleting shipments
/// (Tasks 3.3 and 3.4).
class ShipmentsProvider extends ChangeNotifier {
  ShipmentsProvider({
    AuthRepository? authRepository,
    LocalStorageService? storageService,
  }) : _authRepository = authRepository ?? AuthRepository.instance,
       _storageService = storageService ?? LocalStorageService.instance {
    _authSubscription = _authRepository.authStateChanges().listen(
      _onAuthChanged,
    );
    loadShipments();
  }

  final AuthRepository _authRepository;
  final LocalStorageService _storageService;
  StreamSubscription<User?>? _authSubscription;

  List<Shipment> _favoriteShipments = List<Shipment>.from(
    Shipment.defaultFavoriteShipments,
  );
  bool _isLoading = false;
  String? _loadedUserId;

  List<Shipment> get favoriteShipments =>
      List<Shipment>.unmodifiable(_favoriteShipments);
  bool get isLoading => _isLoading;

  void _onAuthChanged(User? user) {
    final newUid = user?.uid;
    if (newUid != _loadedUserId) {
      loadShipments();
    }
  }

  /// Loads favorite shipments from SharedPreferences.
  Future<void> loadShipments() async {
    _isLoading = true;
    notifyListeners();

    _loadedUserId = _authRepository.currentUser?.uid;
    _favoriteShipments = await _storageService.loadFavoriteShipments(
      _loadedUserId,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Returns a shipment from Favorites by its [id], or `null` if not found.
  Shipment? getById(String id) {
    for (final shipment in _favoriteShipments) {
      if (shipment.id == id) return shipment;
    }
    return null;
  }

  /// Searches the hardcoded catalog by 14-digit [ttn] and attaches [phoneNumber].
  /// Returns `null` if no shipment with this TTN exists in the hardcoded catalog.
  Shipment? searchByTtn({
    required String ttn,
    String? phoneNumber,
  }) {
    final normalizedTtn = ttn.trim();
    final cleanPhone = phoneNumber?.trim();
    final effectivePhone =
        (cleanPhone != null && cleanPhone.isNotEmpty) ? cleanPhone : null;

    for (final item in Shipment.hardcodedCatalog) {
      if (item.ttn == normalizedTtn) {
        final phoneKey = effectivePhone?.replaceAll(RegExp(r'\s+'), '') ?? 'nophone';
        return item.copyWith(
          id: 'fav_${normalizedTtn}_$phoneKey',
          linkedPhone: effectivePhone,
          clearLinkedPhone: effectivePhone == null,
        );
      }
    }
    return null;
  }

  /// Checks whether a shipment with the same [ttn] and [phoneNumber] is already
  /// in Favorites (FR9: same shipment can only be added again with a different phone).
  bool isDuplicate({
    required String ttn,
    String? phoneNumber,
  }) {
    final normalizedTtn = ttn.trim();
    final normalizedPhone = _normalizePhone(phoneNumber);

    return _favoriteShipments.any(
      (item) =>
          item.ttn == normalizedTtn &&
          _normalizePhone(item.linkedPhone) == normalizedPhone,
    );
  }

  /// Adds [shipment] to the Favorites list and persists to SharedPreferences.
  /// Returns `false` if an identical (TTN + phone) entry already exists.
  Future<bool> addToFavorites(Shipment shipment) async {
    if (isDuplicate(ttn: shipment.ttn, phoneNumber: shipment.linkedPhone)) {
      return false;
    }

    _favoriteShipments = [shipment, ..._favoriteShipments];
    notifyListeners();
    await _storageService.saveFavoriteShipments(
      _loadedUserId,
      _favoriteShipments,
    );
    return true;
  }

  /// Updates the personal [note] for the shipment with [shipmentId] (FR11).
  Future<void> updateNote({
    required String shipmentId,
    required String note,
  }) async {
    final trimmedNote = note.trim();
    _favoriteShipments = _favoriteShipments.map((shipment) {
      if (shipment.id == shipmentId) {
        return shipment.copyWith(note: trimmedNote);
      }
      return shipment;
    }).toList();
    notifyListeners();
    await _storageService.saveFavoriteShipments(
      _loadedUserId,
      _favoriteShipments,
    );
  }

  /// Removes the shipment with [shipmentId] from Favorites (FR14).
  Future<void> removeFromFavorites(String shipmentId) async {
    _favoriteShipments = _favoriteShipments
        .where((shipment) => shipment.id != shipmentId)
        .toList();
    notifyListeners();
    await _storageService.saveFavoriteShipments(
      _loadedUserId,
      _favoriteShipments,
    );
  }

  String _normalizePhone(String? phone) {
    if (phone == null) return '';
    return phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

