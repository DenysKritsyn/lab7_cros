import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nova_poshta_mail_tracker/data/api/nova_poshta_api_repository.dart';
import 'package:nova_poshta_mail_tracker/data/auth/auth_repository.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:nova_poshta_mail_tracker/data/repositories/shipments_repository.dart';
import 'package:nova_poshta_mail_tracker/data/storage/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ChangeNotifier provider managing favorite shipments in Cloud Firestore,
// live tracking & automatic status updates via Nova Poshta REST API,
// editing personal notes, and deleting shipments.
class ShipmentsProvider extends ChangeNotifier {
  ShipmentsProvider({
    AuthRepository? authRepository,
    ShipmentsRepository? shipmentsRepository,
    NovaPoshtaApiRepository? apiRepository,
    LocalStorageService? storageService,
  }) : _authRepository = authRepository ?? AuthRepository.instance,
       _shipmentsRepository =
           shipmentsRepository ?? FirestoreShipmentsRepository(),
       _apiRepository = apiRepository ?? DioNovaPoshtaApiRepository(),
       _storageService = storageService ?? LocalStorageService.instance {
    _authSubscription = _authRepository.authStateChanges().listen(
      _onAuthChanged,
    );
    loadShipments();
    _startAutoRefreshTimer();
  }

  final AuthRepository _authRepository;
  final ShipmentsRepository _shipmentsRepository;
  final NovaPoshtaApiRepository _apiRepository;
  final LocalStorageService _storageService;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<Shipment>>? _shipmentsSubscription;
  Timer? _autoRefreshTimer;

  List<Shipment> _favoriteShipments = const [];
  bool _isLoading = false;
  bool _isSearching = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  String? _loadedUserId;

  List<Shipment> get favoriteShipments =>
      List<Shipment>.unmodifiable(_favoriteShipments);
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;

  void _startAutoRefreshTimer() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => refreshStatuses(),
    );
  }

  Future<void> loadShipments() async {
    await _shipmentsSubscription?.cancel();
    _shipmentsSubscription = null;

    final user = _authRepository.currentUser;
    _loadedUserId = user?.uid;

    if (user == null) {
      _favoriteShipments = const [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _favoriteShipments = await _storageService.loadFavoriteShipments(user.uid);
    notifyListeners();

    try {
      await _seedDefaultShipmentsIfFirstSync(user.uid);

      _shipmentsSubscription = _shipmentsRepository
          .watchFavoriteShipments(user.uid)
          .listen(
            (shipments) {
              _favoriteShipments = shipments;
              _isLoading = false;
              _storageService.saveFavoriteShipments(user.uid, shipments);
              notifyListeners();
            },
            onError: (Object error) {
              debugPrint('[ShipmentsProvider] Firestore stream error: $error');
              _isLoading = false;
              _errorMessage = 'Не вдалося синхронізувати список із Firestore.';
              notifyListeners();
            },
          );

      unawaited(refreshStatuses());
    } catch (e) {
      debugPrint('[ShipmentsProvider] Failed to load from Firestore: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _seedDefaultShipmentsIfFirstSync(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final seedFlagKey = 'firestore_shipments_seeded_$uid';
    if (prefs.getBool(seedFlagKey) == true) return;

    final existing = await _shipmentsRepository.getFavoriteShipments(uid);
    if (existing.isEmpty) {
      for (final shipment in Shipment.defaultFavoriteShipments) {
        await _shipmentsRepository.addFavoriteShipment(uid, shipment);
      }
    }
    await prefs.setBool(seedFlagKey, true);
  }

  void _onAuthChanged(User? user) {
    final newUid = user?.uid;
    if (newUid != _loadedUserId) {
      loadShipments();
    }
  }

  Shipment? getById(String id) {
    for (final shipment in _favoriteShipments) {
      if (shipment.id == id) return shipment;
    }
    return null;
  }

  bool isDuplicate({required String ttn, String? phoneNumber}) {
    final normalizedTtn = ttn.trim();
    final normalizedPhone = _normalizePhone(phoneNumber);

    return _favoriteShipments.any(
      (item) =>
          item.ttn == normalizedTtn &&
          _normalizePhone(item.linkedPhone) == normalizedPhone,
    );
  }

  Future<Shipment?> searchByTtn({
    required String ttn,
    String? phoneNumber,
  }) async {
    _isSearching = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _apiRepository.trackShipment(
        ttn: ttn,
        phoneNumber: phoneNumber,
      );
    } on NovaPoshtaApiException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<void> refreshStatuses() async {
    final uid = _loadedUserId;
    if (uid == null || _favoriteShipments.isEmpty || _isRefreshing) return;

    _isRefreshing = true;
    notifyListeners();

    try {
      final currentList = List<Shipment>.from(_favoriteShipments);
      final refreshedList = await _apiRepository.refreshShipments(currentList);

      for (int i = 0; i < currentList.length && i < refreshedList.length; i++) {
        final before = currentList[i];
        final after = refreshedList[i];
        final hasChanged =
            before.statusCode != after.statusCode ||
            before.destinationFull != after.destinationFull ||
            before.expectedArrivalFull != after.expectedArrivalFull ||
            before.deliveryCost != after.deliveryCost;

        if (hasChanged) {
          await _shipmentsRepository.updateFavoriteShipment(uid, after);
        }
      }
    } catch (e) {
      debugPrint('[ShipmentsProvider] Refresh error: $e');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  Future<bool> addToFavorites(Shipment shipment) async {
    if (isDuplicate(ttn: shipment.ttn, phoneNumber: shipment.linkedPhone)) {
      return false;
    }

    final shipmentWithTime = shipment.copyWith(
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    _favoriteShipments = [shipmentWithTime, ..._favoriteShipments];
    notifyListeners();

    final uid = _loadedUserId;
    if (uid != null) {
      await _shipmentsRepository.addFavoriteShipment(uid, shipmentWithTime);
    }
    await _storageService.saveFavoriteShipments(uid, _favoriteShipments);
    return true;
  }

  Future<void> updateNote({
    required String shipmentId,
    required String note,
  }) async {
    final trimmedNote = note.trim();
    _favoriteShipments = _favoriteShipments.map((shipment) {
      if (shipment.id == shipmentId) {
        return shipment.copyWith(note: trimmedNote, updatedAt: DateTime.now());
      }
      return shipment;
    }).toList();
    notifyListeners();

    final uid = _loadedUserId;
    if (uid != null) {
      await _shipmentsRepository.updateNote(uid, shipmentId, trimmedNote);
    }
    await _storageService.saveFavoriteShipments(uid, _favoriteShipments);
  }

  Future<void> removeFromFavorites(String shipmentId) async {
    _favoriteShipments = _favoriteShipments
        .where((shipment) => shipment.id != shipmentId)
        .toList();
    notifyListeners();

    final uid = _loadedUserId;
    if (uid != null) {
      await _shipmentsRepository.deleteFavoriteShipment(uid, shipmentId);
    }
    await _storageService.saveFavoriteShipments(uid, _favoriteShipments);
  }

  String _normalizePhone(String? phone) {
    if (phone == null) return '';
    return phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _authSubscription?.cancel();
    _shipmentsSubscription?.cancel();
    super.dispose();
  }
}
