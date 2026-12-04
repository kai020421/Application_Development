import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mock_exam/data/repositories/lostfound_repository.dart';
import 'package:mock_exam/domain/usecases/usecase.dart';
import 'package:mock_exam/presentation/bloc/auth_bloc.dart';
import 'package:mock_exam/presentation/bloc/items_bloc.dart';
import 'package:mock_exam/presentation/pages/auth_page.dart';
import 'package:mock_exam/presentation/pages/list.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final authRepo = FirebaseAuthRepositoryImpl(FirebaseAuth.instance);
  final itemsRepo = LostFoundRepositoryImpl(FirebaseFirestore.instance);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepo)..add(const AuthStarted())),
        BlocProvider(create: (_) => ItemsBloc(itemsRepo, ClaimItemUseCase(itemsRepo))..add(const WatchItems())),
      ],
      child: MaterialApp(
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (_, s) => switch (s.status) {
            AuthStatus.unknown => const Scaffold(body: Center(child: CircularProgressIndicator())),
            AuthStatus.authenticated => const LostFoundListPage(),
            AuthStatus.unauthenticated => const AuthPage(),
          },
        ),
      ),
    ),
  );
}