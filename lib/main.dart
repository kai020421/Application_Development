import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mock_exam/presentation/pages/lostfound_list.dart';
import 'firebase_options.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IBA Lost & Found',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 134, 170, 200),
        useMaterial3: true,
      ),
      home: const LostFoundListPage(),
    );
  }
}