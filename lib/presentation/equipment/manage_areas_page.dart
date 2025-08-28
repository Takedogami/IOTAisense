import 'package:flutter/material.dart';
import '../../../data/equipment_database.dart';
import '../../../data/equipment_model.dart';

class ManageAreasPage extends StatefulWidget {
  const ManageAreasPage({super.key});

  @override
  State<ManageAreasPage> createState() => _ManageAreasPageState();
}

class _ManageAreasPageState extends State<ManageAreasPage> {
  List<EquipmentArea> areas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() => isLoading = true);
    final loaded = await EquipmentDatabase.getAllAreas();
    setState(() {
      areas = loaded;
      isLoading = false;
    });
  }

  Future<void> _createArea() async {
    final controller = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nova Área"),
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
      await EquipmentDatabase.insertAreaIfNotExists(controller.text.trim());
      await _loadAreas();
    }
  }

  Future<void> _renameArea(EquipmentArea area) async {
    final controller = TextEditingController(text: area.name);
    final renamed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Renomear Área"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Novo nome da área"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Salvar")),
        ],
      ),
    );

    if (renamed == true && controller.text.trim().isNotEmpty) {
      final db = await EquipmentDatabase.database;
      await db.update(
        'equipment_area',
        {'name': controller.text.trim()},
        where: 'dbId = ?',
        whereArgs: [area.dbId],
      );
      // Atualiza todos os equipamentos vinculados para refletir o novo nome
      await db.update(
        'equipment',
        {'area': controller.text.trim()},
        where: 'areaId = ?',
        whereArgs: [area.dbId],
      );
      await _loadAreas();
    }
  }

  Future<void> _deleteArea(EquipmentArea area) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Excluir Área"),
        content: Text(
          "Tem certeza que deseja excluir '${area.name}'?\n\n"
          "Todos os equipamentos dessa área serão movidos para 'Sem Área'.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Excluir")),
        ],
      ),
    );

    if (confirm == true) {
      final db = await EquipmentDatabase.database;
      // Remove a referência da área nos equipamentos
      await db.update(
        'equipment',
        {'areaId': null, 'area': null},
        where: 'areaId = ?',
        whereArgs: [area.dbId],
      );
      // Deleta a área
      await EquipmentDatabase.deleteArea(area.dbId!);
      await _loadAreas();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gerenciar Áreas"),
        backgroundColor: Colors.blueGrey.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Nova Área",
            onPressed: _createArea,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : areas.isEmpty
              ? const Center(child: Text("Nenhuma área cadastrada"))
              : ListView.builder(
                  itemCount: areas.length,
                  itemBuilder: (context, index) {
                    final area = areas[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: const Icon(Icons.folder, color: Colors.blueGrey),
                        title: Text(area.name),
                        subtitle: Text("${area.equipments.length} equipamentos"),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              tooltip: "Renomear",
                              onPressed: () => _renameArea(area),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: "Excluir",
                              onPressed: () => _deleteArea(area),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
