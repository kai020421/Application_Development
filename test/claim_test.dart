import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/domain/repositories/lost_found_respository.dart';
import 'package:mock_exam/domain/usecases/usecase.dart';
import 'package:mocktail/mocktail.dart';


class _MockLostFoundRepo extends Mock implements LostFoundRepository {}

void main() {
  test('claims open item and rejects already claimed item', () async {
    final repo = _MockLostFoundRepo();
    final useCase = ClaimItemUseCase(repo);

    when(() => repo.claimItem(itemId: '1', userId: 'u2')).thenAnswer((_) async {});
    await useCase(itemId: '1', userId: 'u2');
    verify(() => repo.claimItem(itemId: '1', userId: 'u2')).called(1);

    when(() => repo.claimItem(itemId: '1', userId: 'u3'))
        .thenThrow(const AlreadyClaimedException());
    expect(() => useCase(itemId: '1', userId: 'u3'), throwsA(isA<AlreadyClaimedException>()));
  });
}