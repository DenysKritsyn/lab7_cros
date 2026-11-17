import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nova_poshta_mail_tracker/data/auth/auth_exception.dart';
import 'package:nova_poshta_mail_tracker/data/auth/auth_repository.dart';
import 'package:nova_poshta_mail_tracker/data/models/saved_phone.dart';
import 'package:nova_poshta_mail_tracker/data/storage/local_storage_service.dart';

/// ChangeNotifier provider that manages authentication state, user profile
/// attributes, and saved phone numbers (Tasks 3.1, 3.2, 3.4).
class UserProfileProvider extends ChangeNotifier {
  UserProfileProvider({
    AuthRepository? authRepository,
    LocalStorageService? storageService,
  }) : _authRepository = authRepository ?? AuthRepository.instance,
       _storageService = storageService ?? LocalStorageService.instance {
    _userSubscription = _authRepository.userChanges().listen(_onUserChanged);
    loadProfileData();
  }

  final AuthRepository _authRepository;
  final LocalStorageService _storageService;
  StreamSubscription<User?>? _userSubscription;

  List<SavedPhone> _savedPhones = List<SavedPhone>.from(
    SavedPhone.defaultPhones,
  );
  bool _isLoading = false;
  String? _errorMessage;
  String? _loadedUserId;

  List<SavedPhone> get savedPhones => List<SavedPhone>.unmodifiable(_savedPhones);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _authRepository.currentUser;
  bool get isAuthenticated => _authRepository.currentUser != null;
  String get displayName => _authRepository.displayName;
  String get email => _authRepository.email;
  String? get photoUrl => _authRepository.photoUrl;
  String get initials => _authRepository.initials;

  void _onUserChanged(User? user) {
    final newUid = user?.uid;
    if (newUid != _loadedUserId) {
      loadProfileData();
    } else {
      notifyListeners();
    }
  }

  /// Loads the user's saved phone numbers from local storage.
  Future<void> loadProfileData() async {
    _loadedUserId = _authRepository.currentUser?.uid;
    _savedPhones = await _storageService.loadSavedPhones(_loadedUserId);
    notifyListeners();
  }

  /// Signs in a user with [email] and [password].
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _authRepository.signIn(email: email, password: password);
      await loadProfileData();
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Registers a new user with [email] and [password].
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _authRepository.signUp(email: email, password: password);
      await loadProfileData();
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Sends a password reset link to [email].
  Future<void> sendPasswordResetEmail({required String email}) async {
    _setLoading(true);
    try {
      await _authRepository.sendPasswordResetEmail(email: email);
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates the user's [displayName] and [photoUrl].
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    _setLoading(true);
    try {
      await _authRepository.updateProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );
      notifyListeners();
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Changes the user's password after reauthenticating with [currentPassword].
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    try {
      await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authRepository.signOut();
      _loadedUserId = null;
      notifyListeners();
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Adds a new phone number to the user's profile and saves it locally.
  Future<void> addPhone({
    required String number,
    required String label,
  }) async {
    final newPhone = SavedPhone(
      id: 'phone_${DateTime.now().millisecondsSinceEpoch}',
      number: number.trim(),
      label: label.trim().isEmpty ? 'Додатковий' : label.trim(),
    );
    _savedPhones = [..._savedPhones, newPhone];
    notifyListeners();
    await _storageService.saveSavedPhones(_loadedUserId, _savedPhones);
  }

  /// Updates an existing phone number by [id].
  Future<void> updatePhone({
    required String id,
    required String number,
    required String label,
  }) async {
    _savedPhones = _savedPhones.map((phone) {
      if (phone.id == id) {
        return phone.copyWith(
          number: number.trim(),
          label: label.trim().isEmpty ? phone.label : label.trim(),
        );
      }
      return phone;
    }).toList();
    notifyListeners();
    await _storageService.saveSavedPhones(_loadedUserId, _savedPhones);
  }

  /// Removes a phone number by [id].
  Future<void> deletePhone(String id) async {
    _savedPhones = _savedPhones.where((phone) => phone.id != id).toList();
    notifyListeners();
    await _storageService.saveSavedPhones(_loadedUserId, _savedPhones);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}

