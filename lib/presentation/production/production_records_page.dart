import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'production_entry_page.dart';

class ProductionRecordsPage extends StatefulWidget {
  const ProductionRecordsPage({super.key});

  @override
  State<ProductionRecordsPage> createState() => _ProductionRecordsPageState();
}

class _ProductionRecordsPageState extends State<ProductionRecordsPage> {
  final List<Map<String, dynamic>> records = [];

  String? filterDate;
  String? filterProduct;
  String? filterOperator;

  void _addRecord(Map<String, dynamic> record) {
    setState(() => records.add(record));
  }

  @override
  Widget build(BuildContext context) {
    final filteredRecords = records.where((r) {
      final matchesDate = filterDate == null || r['data'].toString().contains(filterDate!);
      final matchesProduct = filterProduct == null || r['produto'].toString().toLowerCase().contains(filterProduct!.toLowerCase());
      final matchesOperator = filterOperator == null || r['operador'].toString().toLowerCase().contains(filterOperator!.toLowerCase());
      return matchesDate && matchesProduct && matchesOperator;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text("Registros de Produção", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 2,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Novo Registro",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductionEntryPage(onSave: _addRecord),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildFilterField("Filtrar por Data", (value) => setState(() => filterDate = value)),
                _buildFilterField("Filtrar por Produto", (value) => setState(() => filterProduct = value)),
                _buildFilterField("Filtrar por Operador", (value) => setState(() => filterOperator = value)),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      filterDate = null;
                      filterProduct = null;
                      filterOperator = null;
                    });
                  },
                  icon: const Icon(Icons.clear),
                  label: const Text("Limpar filtros"),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filteredRecords.isEmpty
                ? const Center(child: Text("📭 Nenhum registro encontrado"))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredRecords.length,
                    itemBuilder: (context, index) {
                      final r = filteredRecords[index];
                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("📅 ${r['data']} | ⏱ ${r['inicio']} - ${r['fim']}", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text("🧪 Produto: ${r['produto']}", style: GoogleFonts.poppins()),
                              Text("✅ Produzido: ${r['quantidade']} unidades", style: GoogleFonts.poppins()),
                              Text("❌ Descartado: ${r['descartada']} unidades", style: GoogleFonts.poppins()),
                              Text("👷 Operador: ${r['operador']}", style: GoogleFonts.poppins()),
                              if ((r['observacoes'] as String).isNotEmpty)
                                Text("📝 Obs: ${r['observacoes']}", style: GoogleFonts.poppins()),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterField(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
