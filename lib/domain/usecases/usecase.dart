
import 'package:mock_exam/domain/repositories/lost_found_respository.dart';

class AlreadyClaimedException implements Exception {
  final String message;
  const AlreadyClaimedException([this.message = 'Already claimed']);
  @override
  String toString() => message;
}

class ClaimItemUseCase {
  final LostFoundRepository repo;
  const ClaimItemUseCase(this.repo);

  Future<void> call({required String itemId, required String userId}) async {
    await (repo as dynamic).claimItem(itemId: itemId, userId: userId);
  }
}