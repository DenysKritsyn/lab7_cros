import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:nova_poshta_mail_tracker/data/auth/auth_exception.dart';
import 'package:nova_poshta_mail_tracker/data/auth/auth_repository.dart';
import 'package:nova_poshta_mail_tracker/data/models/saved_phone.dart';
import 'package:nova_poshta_mail_tracker/data/models/user_profile.dart';
import 'package:nova_poshta_mail_tracker/data/repositories/user_profile_repository.dart';
import 'package:nova_poshta_mail_tracker/data/storage/cloud_storage_repository.dart';
import 'package:nova_poshta_mail_tracker/data/storage/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ChangeNotifier provider managing authentication, Cloud Firestore user profile,
// saved phone numbers, and Supabase Storage avatar uploads.
class UserProfileProvider extends ChangeNotifier {
  UserProfileProvider({
    AuthRepository? authRepository,
    UserProfileRepository? profileRepository,
    CloudStorageRepository? cloudStorageRepository,
    LocalStorageService? storageService,
  }) : _authRepository = authRepository ?? AuthRepository.instance,
       _profileRepository =
           profileRepository ?? FirestoreUserProfileRepository(),
       _cloudStorageRepository =
           cloudStorageRepository ?? SupabaseStorageRepository(),
       _storageService = storageService ?? LocalStorageService.instance {
    _userSubscription = _authRepository.userChanges().listen(_onUserChanged);
    loadProfileData();
  }

  final AuthRepository _authRepository;
  final UserProfileRepository _profileRepository;
  final CloudStorageRepository _cloudStorageRepository;
  final LocalStorageService _storageService;

  StreamSubscription<User?>? _userSubscription;
  StreamSubscription<UserProfile?>? _profileSubscription;
  StreamSubscription<List<SavedPhone>>? _phonesSubscription;

  UserProfile? _firestoreProfile;
  List<SavedPhone> _savedPhones = const [];
  bool _isLoading = false;
  bool _isUploadingAvatar = false;
  String? _errorMessage;
  String? _loadedUserId;

  List<SavedPhone> get savedPhones => List<SavedPhone>.unmodifiable(_savedPhones);
  UserProfile? get firestoreProfile => _firestoreProfile;
  bool get isLoading => _isLoading;
  bool get isUploadingAvatar => _isUploadingAvatar;
  String? get errorMessage => _errorMessage;

  User? get currentUser => _authRepository.currentUser;
  bool get isAuthenticated => _authRepository.currentUser != null;

  String get displayName {
    final remoteName = _firestoreProfile?.displayName.trim();
    if (remoteName != null && remoteName.isNotEmpty) {
      return remoteName;
    }
    return _authRepository.displayName;
  }

  String get email {
    final remoteEmail = _firestoreProfile?.email.trim();
    if (remoteEmail != null && remoteEmail.isNotEmpty) {
      return remoteEmail;
    }
    return _authRepository.email;
  }

  String? get photoUrl {
    final remotePhoto = _firestoreProfile?.photoUrl?.trim();
    if (remotePhoto != null && remotePhoto.isNotEmpty) {
      return remotePhoto;
    }
    return _authRepository.photoUrl;
  }

  String get initials => AuthRepository.computeInitials(
    name: displayName,
    email: email,
  );

  void _onUserChanged(User? user) {
    final newUid = user?.uid;
    if (newUid != _loadedUserId) {
      loadProfileData();
    } else {
      notifyListeners();
    }
  }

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

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _cancelFirestoreSubscriptions();
      await _authRepository.signOut();
      _loadedUserId = null;
      _firestoreProfile = null;
      _savedPhones = const [];
      notifyListeners();
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<String> uploadAvatar(File imageFile) async {
    final user = _authRepository.currentUser;
    if (user == null) {
      throw const CloudStorageException('Користувач не авторизований.');
    }

    _isUploadingAvatar = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _cloudStorageRepository.uploadAvatar(
        userId: user.uid,
        imageFile: imageFile,
      );
    } on CloudStorageException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _isUploadingAvatar = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    _setLoading(true);
    try {
      final previousPhotoUrl = this.photoUrl;

      await _authRepository.updateProfile(
        displayName: displayName,
        photoUrl: photoUrl,
      );

      final user = _authRepository.currentUser;
      if (user != null) {
        final normalizedPhoto = photoUrl == null
            ? this.photoUrl
            : (photoUrl.trim().isEmpty ? null : photoUrl.trim());
        final updatedProfile = UserProfile(
          uid: user.uid,
          displayName: (displayName?.trim().isNotEmpty == true)
              ? displayName!.trim()
              : this.displayName,
          email: user.email ?? email,
          photoUrl: normalizedPhoto,
        );
        await _profileRepository.saveProfile(updatedProfile);
        _firestoreProfile = updatedProfile;

        if (previousPhotoUrl != null &&
            previousPhotoUrl.isNotEmpty &&
            previousPhotoUrl != normalizedPhoto) {
          await _cloudStorageRepository.deleteAvatarByUrl(previousPhotoUrl);
        }
      }

      notifyListeners();
    } on AuthException catch (e) {
      _errorMessage = e.message;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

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

  Future<void> loadProfileData() async {
    await _cancelFirestoreSubscriptions();

    final user = _authRepository.currentUser;
    _loadedUserId = user?.uid;

    if (user == null) {
      _firestoreProfile = null;
      _savedPhones = const [];
      notifyListeners();
      return;
    }

    _savedPhones = await _storageService.loadSavedPhones(user.uid);
    notifyListeners();

    try {
      await _ensureFirestoreProfileExists(user);
      await _seedDefaultPhonesIfFirstSync(user.uid);

      _profileSubscription = _profileRepository
          .watchProfile(user.uid)
          .listen(
            (profile) {
              _firestoreProfile = profile;
              notifyListeners();
            },
            onError: (Object error) {
              debugPrint('[UserProfileProvider] Profile stream error: $error');
            },
          );

      _phonesSubscription = _profileRepository
          .watchPhones(user.uid)
          .listen(
            (phones) {
              _savedPhones = phones;
              _storageService.saveSavedPhones(user.uid, phones);
              notifyListeners();
            },
            onError: (Object error) {
              debugPrint('[UserProfileProvider] Phones stream error: $error');
            },
          );
    } catch (e) {
      debugPrint('[UserProfileProvider] Firestore sync error: $e');
    }
  }

  Future<void> _ensureFirestoreProfileExists(User user) async {
    final existing = await _profileRepository.getProfile(user.uid);
    if (existing != null) {
      _firestoreProfile = existing;
      notifyListeners();
      return;
    }

    final initialProfile = UserProfile(
      uid: user.uid,
      displayName: _authRepository.displayName,
      email: user.email ?? '',
      photoUrl: _authRepository.photoUrl,
    );
    await _profileRepository.saveProfile(initialProfile);
    _firestoreProfile = initialProfile;
    notifyListeners();
  }

  Future<void> _seedDefaultPhonesIfFirstSync(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final seedFlagKey = 'firestore_phones_seeded_$uid';
    if (prefs.getBool(seedFlagKey) == true) return;

    final existingPhones = await _profileRepository.getPhones(uid);
    if (existingPhones.isEmpty) {
      for (final phone in SavedPhone.defaultPhones) {
        await _profileRepository.addPhone(uid, phone);
      }
    }
    await prefs.setBool(seedFlagKey, true);
  }

  Future<void> addPhone({required String number, required String label}) async {
    final newPhone = SavedPhone(
      id: 'phone_${DateTime.now().millisecondsSinceEpoch}',
      number: number.trim(),
      label: label.trim().isEmpty ? 'Додатковий' : label.trim(),
      createdAt: DateTime.now(),
    );
    _savedPhones = [..._savedPhones, newPhone];
    notifyListeners();

    final uid = _loadedUserId;
    if (uid != null) {
      await _profileRepository.addPhone(uid, newPhone);
    }
    await _storageService.saveSavedPhones(uid, _savedPhones);
  }

  Future<void> updatePhone({
    required String id,
    required String number,
    required String label,
  }) async {
    SavedPhone? updatedItem;
    _savedPhones = _savedPhones.map((phone) {
      if (phone.id == id) {
        updatedItem = phone.copyWith(
          number: number.trim(),
          label: label.trim().isEmpty ? phone.label : label.trim(),
        );
        return updatedItem!;
      }
      return phone;
    }).toList();
    notifyListeners();

    final uid = _loadedUserId;
    if (uid != null && updatedItem != null) {
      await _profileRepository.updatePhone(uid, updatedItem!);
    }
    await _storageService.saveSavedPhones(uid, _savedPhones);
  }

  Future<void> deletePhone(String id) async {
    _savedPhones = _savedPhones.where((phone) => phone.id != id).toList();
    notifyListeners();

    final uid = _loadedUserId;
    if (uid != null) {
      await _profileRepository.deletePhone(uid, id);
    }
    await _storageService.saveSavedPhones(uid, _savedPhones);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  Future<void> _cancelFirestoreSubscriptions() async {
    await _profileSubscription?.cancel();
    _profileSubscription = null;
    await _phonesSubscription?.cancel();
    _phonesSubscription = null;
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    _profileSubscription?.cancel();
    _phonesSubscription?.cancel();
    super.dispose();
  }
}
