import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../application/bluetooth/ble_cubit.dart';
import '../../presentation/ble_config/ble_name_register_page.dart';
import '../../data/bluetooth/ble_service.dart';

class EquipmentDiscoveryPage extends StatelessWidget {
  final BleService bleService;

  const EquipmentDiscoveryPage({super.key, required this.bleService});

  @override
  Widget build(BuildContext context) {
    final bleCubit = context.read<BleCubit>();

    const backgroundColor = Color(0xFF1A2E3B);
    const buttonColor = Color(0xFF0078D4);
    const buttonShadow = Color(0xFF005A9E);
    const textColor = Colors.white;
    const tileColor = Color(0xFF2E3E4E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text('Descobrir Dispositivos', style: GoogleFonts.openSans()),
        backgroundColor: backgroundColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildButton('Iniciar Scan', Icons.search, buttonColor, buttonShadow, () => bleCubit.startScan()),
            const SizedBox(height: 12),
            _buildButton('Parar Scan', Icons.stop, buttonColor, buttonShadow, () => bleCubit.stopScan()),
            const SizedBox(height: 24),
            Expanded(
              child: BlocBuilder<BleCubit, BleState>(
                builder: (context, state) {
                  final devices = state.devices;
                  if (devices.isEmpty) {
                    return const Center(
                      child: Text('Nenhum dispositivo encontrado.', style: TextStyle(color: textColor)),
                    );
                  }
                  return ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      final device = devices[index].device;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            device.platformName ?? device.remoteId.toString(),
                            style: GoogleFonts.openSans(color: textColor, fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            device.remoteId.toString(),
                            style: GoogleFonts.openSans(color: Colors.white70),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BleNameRegisterPage(
                                  device: device,
                                  bleService: bleService,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String label, IconData icon, Color color, Color shadow, VoidCallback onPressed) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onPressed,
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: shadow.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.openSans(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
