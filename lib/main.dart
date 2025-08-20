import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'application/auth_repository.dart';
import 'presentation/login/login_bloc.dart';
import 'presentation/login/login_page.dart';
import 'data/equipment_model.dart'; // ⬅️ certifique-se de que esse arquivo existe e contém o adaptador gerado

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Hive e registra o adaptador
  await Hive.initFlutter();
  Hive.registerAdapter(EquipmentModelAdapter());
  await Hive.openBox<EquipmentModel>('equipments');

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
