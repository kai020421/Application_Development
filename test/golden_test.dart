import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mock_exam/domain/repositories/lost_found_respository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mock_exam/domain/entities/lost_found_item.dart';
import 'package:mock_exam/domain/usecases/usecase.dart';
import 'package:mock_exam/presentation/bloc/auth_bloc.dart';
import 'package:mock_exam/presentation/bloc/items_bloc.dart';
import 'package:mock_exam/presentation/pages/list.dart';

class _MockRepo extends Mock implements LostFoundRepository {}

class _FakeAuthBloc extends Fake implements AuthBloc {
  @override
  AuthState get state =>
      const AuthState(status: AuthStatus.authenticated, userId: 'u1');
  @override
  Stream<AuthState> get stream => const Stream.empty();
}

void main() {
  testWidgets('loaded list golden', (tester) async {
    final repo = _MockRepo();
    when(() => repo.watchItems()).thenAnswer(
      (_) => Stream.value([
        const LostFoundItem(
          id: '1',
          title: 'ID Card',
          description: 'Student Name Kashaf',
          category: 'ID Cards',
          location: 'Aman',
          type: ItemType.lost,
          status: ItemStatus.open,
          creatorId: 'u1',
        ),
      ]),
    );

    final bloc = ItemsBloc(repo, ClaimItemUseCase(repo))..add(const WatchItems());

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: _FakeAuthBloc()),
            BlocProvider<ItemsBloc>.value(value: bloc),
          ],
          child: const LostFoundListPage(),
        ),
      ),
    );

    // Stream event aur BLoC emission ke liye
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    await expectLater(
      find.byType(LostFoundListPage),
      matchesGoldenFile('goldens/list_loaded.png'),
    );

    await bloc.close();
  });
}