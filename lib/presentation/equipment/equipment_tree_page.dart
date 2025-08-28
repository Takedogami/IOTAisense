import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../application/bluetooth/ble_cubit.dart';
import '../../../data/equipment_model.dart';
import '../../../data/equipment_database.dart';
import 'equipment_detail_page.dart';

class EquipmentTreePage extends StatefulWidget {
  const EquipmentTreePage({super.key});

  @override
  State<EquipmentTreePage> createState() => _EquipmentTreePageState();
}

class _EquipmentTreePageState extends State<EquipmentTreePage> {
  List<EquipmentArea> areas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() => isLoading = true);
    final loadedAreas = await EquipmentDatabase.getAllAreasWithEquipments();

    // Debug opcional:
    // debugPrint("Áreas: ${loadedAreas.length}");
    // for (final a in loadedAreas) {
    //   debugPrint("Area ${a.name} -> ${a.equipments.length} equipamentos");
    // }

    setState(() {
      areas = loadedAreas;
      isLoading = false;
    });
  }

  // Salva dispositivos descobertos SEM área (areaId nulo)
  Future<void> _saveDiscoveredEquipments(List<ScanResult> devices) async {
    for (var scanResult in devices) {
      final device = scanResult.device;
      final name = device.platformName.isNotEmpty ? device.platformName : "Dispositivo Sem Nome";
      final equip = Equipment.fromBluetoothDevice(device, area: null);
      await EquipmentDatabase.upsertEquipmentByDeviceId(equip, areaId: null, areaName: null);
    }
    await _loadAreas();
  }

  Future<void> _editEquipmentArea(Equipment equipment) async {
    final allAreas = await EquipmentDatabase.getAllAreas();
    int? selectedAreaId = equipment.area == null
        ? (allAreas.isNotEmpty ? allAreas.first.dbId : null)
        : allAreas.firstWhere((a) => a.name == equipment.area, orElse: () => allAreas.first).dbId;
    String? selectedAreaName = equipment.area ?? (allAreas.isNotEmpty ? allAreas.first.name : null);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Alterar Área"),
          content: allAreas.isEmpty
              ? const Text("Nenhuma área cadastrada. Crie uma área primeiro em outra tela.")
              : DropdownButtonFormField<int>(
                  value: selectedAreaId,
                  items: allAreas.map((area) {
                    return DropdownMenuItem<int>(
                      value: area.dbId,
                      child: Text(area.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    selectedAreaId = value;
                    selectedAreaName = allAreas.firstWhere((a) => a.dbId == value).name;
                  },
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedAreaId != null && selectedAreaName != null && equipment.dbId != null) {
                  await EquipmentDatabase.updateEquipmentArea(equipment.dbId!, selectedAreaId!, selectedAreaName!);
                  await _loadAreas();
                }
                Navigator.pop(context);
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteEquipment(Equipment equipment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Excluir Equipamento"),
        content: Text("Tem certeza que deseja excluir '${equipment.name}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Excluir")),
        ],
      ),
    );

    if (confirm == true && equipment.dbId != null) {
      await EquipmentDatabase.deleteEquipment(equipment.dbId!);
      await _loadAreas();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Equipamento '${equipment.name}' excluído")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BleCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Árvore de Equipamentos"),
        backgroundColor: Colors.blueGrey.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Recarregar lista",
            onPressed: _loadAreas,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: "Salvar dispositivos encontrados (Sem Área)",
            onPressed: () async {
              await _saveDiscoveredEquipments(state.devices);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Dispositivos salvos (Sem Área)")),
              );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : areas.isEmpty
              ? const Center(child: Text("Nenhum equipamento registrado"))
              : ListView.builder(
                  itemCount: areas.length,
                  itemBuilder: (context, index) {
                    final area = areas[index];
                    return ExpansionTile(
                      leading: const Icon(Icons.folder, color: Colors.blueGrey),
                      title: Text(
                        area.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                      ),
                      children: area.equipments.map((equip) {
                        return ListTile(
                          leading: const Icon(Icons.memory, color: Colors.black54),
                          title: Text(equip.name),
                          subtitle: Text("ID: ${equip.id}"),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.info, color: Colors.blue),
                                tooltip: "Ver detalhes",
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EquipmentDetailPage(equipment: equip),
                                    ),
                                  ).then((changed) {
                                    if (changed == true) _loadAreas();
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.orange),
                                tooltip: "Editar área",
                                onPressed: () => _editEquipmentArea(equip),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                tooltip: "Excluir equipamento",
                                onPressed: () => _deleteEquipment(equip),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EquipmentDetailPage(equipment: equip),
                              ),
                            ).then((changed) {
                              if (changed == true) _loadAreas();
                            });
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
    );
  }
}
