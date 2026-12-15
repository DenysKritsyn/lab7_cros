import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nova_poshta_mail_tracker/data/models/saved_phone.dart';
import 'package:nova_poshta_mail_tracker/data/models/user_profile.dart';

// Contract for persisting user profile documents and saved phone numbers in Firestore.
abstract class UserProfileRepository {
  Future<UserProfile?> getProfile(String uid);
  Stream<UserProfile?> watchProfile(String uid);
  Future<void> saveProfile(UserProfile profile);

  Future<List<SavedPhone>> getPhones(String uid);
  Stream<List<SavedPhone>> watchPhones(String uid);
  Future<void> addPhone(String uid, SavedPhone phone);
  Future<void> updatePhone(String uid, SavedPhone phone);
  Future<void> deletePhone(String uid, String phoneId);
}

// Cloud Firestore implementation for users/{uid} and users/{uid}/phones/{phoneId}.
class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _phonesCollection(String uid) =>
      _userDoc(uid).collection('phones');

  @override
  Future<UserProfile?> getProfile(String uid) async {
    final snapshot = await _userDoc(uid).get();
    if (!snapshot.exists) return null;
    return UserProfile.fromFirestore(snapshot);
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _userDoc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return UserProfile.fromFirestore(snapshot);
    });
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _userDoc(profile.uid).set(
      profile.toFirestore(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<List<SavedPhone>> getPhones(String uid) async {
    final snapshot = await _phonesCollection(
      uid,
    ).orderBy('createdAt', descending: false).get();
    return snapshot.docs.map(SavedPhone.fromFirestore).toList();
  }

  @override
  Stream<List<SavedPhone>> watchPhones(String uid) {
    return _phonesCollection(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(SavedPhone.fromFirestore).toList());
  }

  @override
  Future<void> addPhone(String uid, SavedPhone phone) async {
    await _phonesCollection(uid).doc(phone.id).set(phone.toFirestore());
  }

  @override
  Future<void> updatePhone(String uid, SavedPhone phone) async {
    await _phonesCollection(uid).doc(phone.id).update({
      'number': phone.number,
      'label': phone.label,
    });
  }

  @override
  Future<void> deletePhone(String uid, String phoneId) async {
    await _phonesCollection(uid).doc(phoneId).delete();
  }
}

