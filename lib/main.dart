import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'application/auth_repository.dart';
import 'presentation/login/login_bloc.dart';
import 'presentation/login/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = AuthRepository();

  runApp(
    BlocProvider(
      create: (_) => LoginBloc(repository),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Equipamentos',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
