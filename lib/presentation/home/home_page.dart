import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/bluetooth/ble_service.dart';
import '../equipment/equipment_page.dart';
import '../equipment/equipment_tree_page.dart';
import '../equipment/manage_areas_page.dart'; // ⬅️ import da nova página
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
    const backgroundColor = Color(0xFF1A2E3B);
    const textColor = Colors.white;
    const subtitleColor = Colors.white70;
    const buttonColor = Color(0xFF0078D4);
    const buttonShadow = Color(0xFF005A9E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          'AiSense Painel',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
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
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF0078D4), Color(0xFF005A9E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            opacity: _opacity,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: Image.asset('assets/logo.png', height: 80)),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        'Bem-vindo, $_username',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(
                        'Domínio: $_domain',
                        style: GoogleFonts.poppins(fontSize: 16, color: subtitleColor),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Botões já existentes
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
                    const SizedBox(height: 16),

                    _buildMainButton(
                      icon: Icons.device_hub,
                      label: 'Equipamentos Conectados',
                      color: buttonColor,
                      shadowColor: buttonShadow,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EquipmentTreePage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // NOVO botão para a tela de áreas
                    _buildMainButton(
                      icon: Icons.folder,
                      label: 'Gerenciar Áreas',
                      color: buttonColor,
                      shadowColor: buttonShadow,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManageAreasPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    if (_domain == 'admin') ...[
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
                      const SizedBox(height: 16),
                    ],

                    _buildMainButton(
                      icon: Icons.edit_note,
                      label: 'Registrar Produção',
                      color: buttonColor,
                      shadowColor: buttonShadow,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductionEntryPage(),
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
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductionRecordsPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color, shadowColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
