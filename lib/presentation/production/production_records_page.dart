import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'production_entry_page.dart';
import 'package:aisense_iot/data/production_database.dart'; // Substitua 'seu_app' pelo nome do seu projeto

class ProductionRecordsPage extends StatefulWidget {
  const ProductionRecordsPage({super.key});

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

  List<Map<String, dynamic>> allRecords = [];

  List<Map<String, dynamic>> get filteredRecords {
    return allRecords.where((r) {
      final matchesDate = filterDate == null || r['data'].toString().contains(filterDate!);
      final matchesProduct = filterProduct == null || r['produto'].toString().toLowerCase().contains(filterProduct!.toLowerCase());
      final matchesOperator = filterOperator == null || r['operador'].toString().toLowerCase().contains(filterOperator!.toLowerCase());
      return matchesDate && matchesProduct && matchesOperator;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    final records = await ProductionDatabase.getRecords();
    setState(() => allRecords = records);
  }

  void _clearFilters() {
    setState(() {
      filterDate = null;
      filterProduct = null;
      filterOperator = null;
    });
  }

  void _deleteRecord(int id) async {
    final db = await ProductionDatabase.openDB();
    await db.delete('records', where: 'id = ?', whereArgs: [id]);
    await _loadRecords();
  }

  Widget _buildFilterField(String label, Function(String) onChanged) {
    return SizedBox(
      width: 200,
      child: TextField(
        style: GoogleFonts.poppins(color: textColor),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.white70),
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          filled: true,
          fillColor: fieldColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildRecordCard(Map<String, dynamic> r) {
    return Card(
      color: fieldColor,
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📅 ${r['data']} | ⏱ ${r['inicio']} - ${r['fim']}",
                style: GoogleFonts.poppins(color: textColor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("🧪 Produto: ${r['produto']}", style: GoogleFonts.poppins(color: textColor)),
            Text("✅ Produzido: ${r['quantidade']} unidades", style: GoogleFonts.poppins(color: textColor)),
            Text("❌ Descartado: ${r['descartada']} unidades", style: GoogleFonts.poppins(color: textColor)),
            Text("👷 Operador: ${r['operador']}", style: GoogleFonts.poppins(color: textColor)),
            if ((r['observacoes'] as String).isNotEmpty)
              Text("📝 Obs: ${r['observacoes']}", style: GoogleFonts.poppins(color: textColor)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => _deleteRecord(r['id']),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductionEntryPage()),
        ).then((_) => _loadRecords());
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [buttonColor, buttonShadow],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: buttonShadow.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 6),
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
        title: Text("Registros de Produção", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [buttonColor, buttonShadow],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterField("Data", (value) => setState(() => filterDate = value)),
                      const SizedBox(width: 12),
                      _buildFilterField("Produto", (value) => setState(() => filterProduct = value)),
                      const SizedBox(width: 12),
                      _buildFilterField("Operador", (value) => setState(() => filterOperator = value)),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: fieldColor,
                          foregroundColor: Colors.white70,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.clear),
                        label: const Text("Limpar"),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 32, color: Colors.white24),
                Expanded(
                  child: filteredRecords.isEmpty
                      ? const Center(child: Text("📭 Nenhum registro encontrado", style: TextStyle(color: Colors.white70)))
                      : ListView.builder(
                          itemCount: filteredRecords.length,
                          itemBuilder: (context, index) {
                            final r = filteredRecords[index];
                            return _buildRecordCard(r);
                          },
                        ),
                ),
                const SizedBox(height: 16),
                _buildAddButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
