import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'production_entry_page.dart';

class ProductionRecordsPage extends StatefulWidget {
  final Box box; // Box do Hive para ler os registros

  const ProductionRecordsPage({super.key, required this.box});

  @override
  State<ProductionRecordsPage> createState() => _ProductionRecordsPageState();
}

class _ProductionRecordsPageState extends State<ProductionRecordsPage> {
  String? filterDate;
  String? filterProduct;
  String? filterOperator;

  static const backgroundColor = Color(0xFF1A2E3B);
  static const fieldColor = Color(0xFF2E3E4E);
  static const textColor = Colors.white;
  static const buttonColor = Color(0xFF0078D4);
  static const buttonShadow = Color(0xFF005A9E);

  List<Map<String, dynamic>> get records {
    return widget.box.values.cast<Map<String, dynamic>>().toList();
  }

  List<Map<String, dynamic>> get filteredRecords {
    return records.where((r) {
      final matchesDate = filterDate == null || r['data'].toString().contains(filterDate!);
      final matchesProduct = filterProduct == null || r['produto'].toString().toLowerCase().contains(filterProduct!.toLowerCase());
      final matchesOperator = filterOperator == null || r['operador'].toString().toLowerCase().contains(filterOperator!.toLowerCase());
      return matchesDate && matchesProduct && matchesOperator;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      filterDate = null;
      filterProduct = null;
      filterOperator = null;
    });
  }

  void _deleteRecord(int index) {
    widget.box.deleteAt(index);
    setState(() {});
  }

  Widget _buildFilterField(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        style: const TextStyle(color: textColor),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.openSans(color: textColor),
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          filled: true,
          fillColor: fieldColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> r, int index) {
    return Card(
      color: fieldColor,
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📅 ${r['data']} | ⏱ ${r['inicio']} - ${r['fim']}",
                style: GoogleFonts.openSans(color: textColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("🧪 Produto: ${r['produto']}", style: GoogleFonts.openSans(color: textColor)),
            Text("✅ Produzido: ${r['quantidade']} unidades", style: GoogleFonts.openSans(color: textColor)),
            Text("❌ Descartado: ${r['descartada']} unidades", style: GoogleFonts.openSans(color: textColor)),
            Text("👷 Operador: ${r['operador']}", style: GoogleFonts.openSans(color: textColor)),
            if ((r['observacoes'] as String).isNotEmpty)
              Text("📝 Obs: ${r['observacoes']}", style: GoogleFonts.openSans(color: textColor)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => _deleteRecord(index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductionEntryPage(box: widget.box),
          ),
        ).then((_) => setState(() {})); // atualiza lista após salvar
      },
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: buttonShadow.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Colors.white),
              SizedBox(width: 8),
              Text("Novo Registro", style: TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text("Registros de Produção", style: GoogleFonts.openSans(fontWeight: FontWeight.w600)),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildFilterField("Filtrar por Data", (value) => setState(() => filterDate = value)),
            _buildFilterField("Filtrar por Produto", (value) => setState(() => filterProduct = value)),
            _buildFilterField("Filtrar por Operador", (value) => setState(() => filterOperator = value)),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear, color: Colors.white70),
              label: const Text("Limpar filtros", style: TextStyle(color: Colors.white70)),
            ),
            const Divider(height: 32, color: Colors.white24),
            Expanded(
              child: filteredRecords.isEmpty
                  ? const Center(child: Text("📭 Nenhum registro encontrado", style: TextStyle(color: Colors.white70)))
                  : ListView.builder(
                      itemCount: filteredRecords.length,
                      itemBuilder: (context, index) {
                        final r = filteredRecords[index];
                        final realIndex = records.indexOf(r); // índice real na Box
                        return _buildRecordCard(r, realIndex);
                      },
                    ),
            ),
            const SizedBox(height: 16),
            _buildAddButton(),
          ],
        ),
      ),
    );
  }
}
