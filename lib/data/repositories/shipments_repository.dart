import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';

// Contract for persisting tracked favorite shipments and notes in Firestore.
abstract class ShipmentsRepository {
  Future<List<Shipment>> getFavoriteShipments(String uid);
  Stream<List<Shipment>> watchFavoriteShipments(String uid);
  Future<void> addFavoriteShipment(String uid, Shipment shipment);
  Future<void> updateFavoriteShipment(String uid, Shipment shipment);
  Future<void> updateNote(String uid, String shipmentId, String note);
  Future<void> deleteFavoriteShipment(String uid, String shipmentId);
}

// Cloud Firestore implementation for users/{uid}/favorites/{shipmentId}.
class FirestoreShipmentsRepository implements ShipmentsRepository {
  FirestoreShipmentsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favoritesCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('favorites');

  @override
  Future<List<Shipment>> getFavoriteShipments(String uid) async {
    final snapshot = await _favoritesCollection(
      uid,
    ).orderBy('createdAt', descending: true).get();
    return snapshot.docs.map(Shipment.fromFirestore).toList();
  }

  @override
  Stream<List<Shipment>> watchFavoriteShipments(String uid) {
    return _favoritesCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Shipment.fromFirestore).toList());
  }

  @override
  Future<void> addFavoriteShipment(String uid, Shipment shipment) async {
    await _favoritesCollection(uid).doc(shipment.id).set(shipment.toFirestore());
  }

  @override
  Future<void> updateFavoriteShipment(String uid, Shipment shipment) async {
    await _favoritesCollection(uid).doc(shipment.id).set(
      shipment.toFirestore(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> updateNote(String uid, String shipmentId, String note) async {
    await _favoritesCollection(uid).doc(shipmentId).update({
      'note': note.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteFavoriteShipment(String uid, String shipmentId) async {
    await _favoritesCollection(uid).doc(shipmentId).delete();
  }
}

