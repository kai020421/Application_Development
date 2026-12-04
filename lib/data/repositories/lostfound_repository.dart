import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mock_exam/domain/repositories/lost_found_respository.dart';
import 'package:mock_exam/domain/usecases/usecase.dart';
import '../../domain/entities/lost_found_item.dart';
import '../models/item_model.dart';

class FirebaseAuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  FirebaseAuthRepositoryImpl(this._auth);

  @override
  Stream<String?> authStateChanges() => _auth.authStateChanges().map((u) => u?.uid);

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  @override
  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);

  @override
  Future<void> signOut() => _auth.signOut();
}

class LostFoundRepositoryImpl implements LostFoundRepository {
  final FirebaseFirestore _db;
  LostFoundRepositoryImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('items');

  @override
  Stream<List<LostFoundItem>> watchItems() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => ItemModel.fromMap(d.id, d.data())).toList());

  @override
  Future<void> createItem(LostFoundItem item) =>
      _col.add({...ItemModel.toMap(item), 'createdAt': FieldValue.serverTimestamp()});

  @override
  Future<void> claimItem({required String itemId, required String userId}) async {
    final ref = _col.doc(itemId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (!snap.exists || data == null) throw StateError('Item not found');
      if (data['status'] == ItemStatus.claimed.name) {
        throw const AlreadyClaimedException();
      }
      tx.update(ref, {
        'status': ItemStatus.claimed.name,
        'claimedById': userId,
        'claimedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}