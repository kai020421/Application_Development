import '../entities/lost_found_item.dart';

abstract class AuthRepository {
  Stream<String?> authStateChanges();
  String? get currentUserId;
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> signOut();
}

abstract class LostFoundRepository {
  Stream<List<LostFoundItem>> watchItems();
  Future<void> createItem(LostFoundItem item);
  Future<void> claimItem({required String itemId, required String userId});
}