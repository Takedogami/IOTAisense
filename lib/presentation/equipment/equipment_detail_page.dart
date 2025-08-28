import 'package:flutter/material.dart';
import '../../../data/equipment_model.dart';
import '../../../data/equipment_database.dart';

class EquipmentDetailPage extends StatefulWidget {
  final Equipment equipment;

  const EquipmentDetailPage({super.key, required this.equipment});

  @override
  State<EquipmentDetailPage> createState() => _EquipmentDetailPageState();
}

class _EquipmentDetailPageState extends State<EquipmentDetailPage> {
  late Equipment _equipment;
  late TextEditingController _nameController;
  List<EquipmentArea> _allAreas = [];
  int? _selectedAreaId;
  String? _selectedAreaName;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _equipment = widget.equipment;
    _nameController = TextEditingController(text: _equipment.name);
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() => isLoading = true);
    final areas = await EquipmentDatabase.getAllAreas();
    setState(() {
      _allAreas = areas;
      if (areas.isNotEmpty) {
        if (_equipment.area == null) {
          _selectedAreaId = areas.first.dbId;
          _selectedAreaName = areas.first.name;
        } else {
          final currentArea = areas.firstWhere(
            (a) => a.name == _equipment.area,
            orElse: () => areas.first,
          );
          _selectedAreaId = currentArea.dbId;
          _selectedAreaName = currentArea.name;
        }
      } else {
        _selectedAreaId = null;
        _selectedAreaName = null;
      }
      isLoading = false;
    });
  }

  Future<void> _createAreaDialog() async {
    final controller = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Criar nova área"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Nome da área"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Criar")),
        ],
      ),
    );

    if (created == true && controller.text.trim().isNotEmpty) {
      final name = controller.text.trim();
      await EquipmentDatabase.insertAreaIfNotExists(name);
      await _loadAreas();
      if (_allAreas.isNotEmpty) {
        final area = _allAreas.firstWhere((a) => a.name == name, orElse: () => _allAreas.first);
        setState(() {
          _selectedAreaId = area.dbId;
          _selectedAreaName = area.name;
        });
      }
    }
  }

  Future<void> _saveChanges() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("O nome não pode ser vazio")));
      return;
    }

    if (_equipment.dbId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Registro inválido no banco")));
      return;
    }

    // Atualiza nome
    await EquipmentDatabase.updateEquipmentName(_equipment.dbId!, newName);

    // Atualiza área (se houver)
    if (_selectedAreaId != null && _selectedAreaName != null) {
      await EquipmentDatabase.updateEquipmentArea(_equipment.dbId!, _selectedAreaId!, _selectedAreaName!);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Alterações salvas")));
    Navigator.pop(context, true);
  }

  Future<void> _deleteEquipment() async {
    if (_equipment.dbId == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Excluir Equipamento"),
        content: Text("Tem certeza que deseja excluir '${_equipment.name}'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Excluir")),
        ],
      ),
    );
    if (confirm == true) {
      await EquipmentDatabase.deleteEquipment(_equipment.dbId!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Equipamento '${_equipment.name}' excluído")),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_equipment.name),
        backgroundColor: Colors.blueGrey.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            tooltip: "Excluir",
            onPressed: _deleteEquipment,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  const Text("Nome do Equipamento"),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: "Digite o nome",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text("Área"),
                      const SizedBox(width: 12),
                      TextButton.icon(
                        onPressed: _createAreaDialog,
                        icon: const Icon(Icons.add),
                        label: const Text("Nova área"),
                      ),
                    ],
                  ),
                  DropdownButtonFormField<int>(
                    value: _selectedAreaId,
                    items: _allAreas.map((area) {
                      return DropdownMenuItem<int>(
                        value: area.dbId,
                        child: Text(area.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedAreaId = value;
                        _selectedAreaName = _allAreas.firstWhere((a) => a.dbId == value).name;
                      });
                    },
                    hint: const Text("Selecione uma área"),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text("Salvar Alterações"),
                    onPressed: _saveChanges,
                  ),
                  const Divider(height: 32),
                  Text("ID do Equipamento: ${_equipment.id}"),
                  Text("DeviceID: ${_equipment.deviceId}"),
                  if (_equipment.area == null) const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text("Este equipamento ainda não está atribuído a uma área."),
                  ),
                  if (_equipment.device != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text("Este dispositivo está disponível para conexão BLE."),
                    ),
                ],
              ),
            ),
    );
  }
}
