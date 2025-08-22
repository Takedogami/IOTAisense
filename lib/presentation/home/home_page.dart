import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';
import '../../data/bluetooth/ble_service.dart';
import '../equipment/equipment_page.dart';
import '../login/login_page.dart';
import '../create_user/create_user_page.dart';
import '../production/production_entry_page.dart';
import '../production/production_records_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _username = '';
  String _domain = '';
  double _opacity = 0;

  final BleService bleService = BleService();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() => _opacity = 1);
    });
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username') ?? '';
      _domain = prefs.getString('domain') ?? '';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF1A2E3B); // fundo escuro
    const textColor = Colors.white;
    const subtitleColor = Colors.white70;
    const buttonColor = Color(0xFF0078D4);
    const buttonShadow = Color(0xFF005A9E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'AiSense Painel',
          style: GoogleFonts.openSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: _logout,
          ),
        ],
      ),
      body: AnimatedOpacity(
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        opacity: _opacity,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset('assets/logo.png', height: 80),
              const SizedBox(height: 20),
              Text(
                'Bem-vindo, $_username',
                style: GoogleFonts.openSans(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Domínio: $_domain',
                style: GoogleFonts.openSans(fontSize: 16, color: subtitleColor),
              ),
              const SizedBox(height: 32),
              _buildMainButton(
                icon: Icons.memory,
                label: 'Gerenciar Equipamentos',
                color: buttonColor,
                shadowColor: buttonShadow,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EquipmentPage(bleService: bleService),
                    ),
                  );
                },
              ),
              if (_domain == 'admin') ...[
                const SizedBox(height: 16),
                _buildMainButton(
                  icon: Icons.person_add,
                  label: 'Criar Novo Usuário',
                  color: buttonColor,
                  shadowColor: buttonShadow,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CreateUserPage()),
                    );
                  },
                ),
              ],
              const SizedBox(height: 16),
              _buildMainButton(
                icon: Icons.edit_note,
                label: 'Registrar Produção',
                color: buttonColor,
                shadowColor: buttonShadow,
                onPressed: () async {
                  // Abre o registro de produção com Hive
                  final box = await Hive.openBox('productionBox');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductionEntryPage(box: box),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMainButton(
                icon: Icons.list_alt,
                label: 'Visualizar Registros',
                color: buttonColor,
                shadowColor: buttonShadow,
                onPressed: () async {
                  // Abre os registros existentes
                  final box = await Hive.openBox('productionBox');
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductionRecordsPage(box: box),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color shadowColor,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onPressed,
      child: Ink(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: color,
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.openSans(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
