import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

class ProductionEntryPage extends StatefulWidget {
  final Box box; // Box do Hive para salvar registros

  const ProductionEntryPage({super.key, required this.box});

  @override
  State<ProductionEntryPage> createState() => _ProductionEntryPageState();
}

class _ProductionEntryPageState extends State<ProductionEntryPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController dateController = TextEditingController();
  final TextEditingController startTimeController = TextEditingController();
  final TextEditingController endTimeController = TextEditingController();
  final TextEditingController productController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController discardedController = TextEditingController();
  final TextEditingController operatorController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  static const backgroundColor = Color(0xFF1A2E3B);
  static const fieldColor = Color(0xFF2E3E4E);
  static const textColor = Colors.white;
  static const buttonColor = Color(0xFF0078D4);
  static const buttonShadow = Color(0xFF005A9E);

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final record = {
        'data': dateController.text,
        'inicio': startTimeController.text,
        'fim': endTimeController.text,
        'produto': productController.text,
        'quantidade': int.tryParse(quantityController.text) ?? 0,
        'descartada': int.tryParse(discardedController.text) ?? 0,
        'operador': operatorController.text,
        'observacoes': notesController.text,
      };

      widget.box.add(record); // salva no Hive
      Navigator.pop(context);
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          dialogBackgroundColor: backgroundColor,
          colorScheme: const ColorScheme.dark(primary: buttonColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      controller.text = "${picked.day.toString().padLeft(2, '0')}/"
          "${picked.month.toString().padLeft(2, '0')}/"
          "${picked.year}";
    }
  }

  Future<void> _pickTime(TextEditingController controller) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          dialogBackgroundColor: backgroundColor,
          colorScheme: const ColorScheme.dark(primary: buttonColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      controller.text = picked.format(context);
    }
  }

  Widget _buildField(String label, TextEditingController controller,
      {bool readOnly = false, VoidCallback? onTap, bool number = false, IconData icon = Icons.edit}) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.openSans(color: textColor),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: fieldColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
    );
  }

  Widget _buildSaveButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _submitForm,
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
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.save, color: Colors.white),
              const SizedBox(width: 8),
              Text("Salvar Registro", style: GoogleFonts.openSans(color: Colors.white, fontSize: 16)),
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
        title: Text("Registro de Produção", style: GoogleFonts.openSans(fontWeight: FontWeight.w600)),
        backgroundColor: backgroundColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildField("Data", dateController, readOnly: true, onTap: () => _pickDate(dateController), icon: Icons.calendar_today),
              const SizedBox(height: 16),
              _buildField("Hora Inicial", startTimeController, readOnly: true, onTap: () => _pickTime(startTimeController), icon: Icons.access_time),
              const SizedBox(height: 16),
              _buildField("Hora Final", endTimeController, readOnly: true, onTap: () => _pickTime(endTimeController), icon: Icons.access_time),
              const SizedBox(height: 16),
              _buildField("Produto Produzido", productController),
              const SizedBox(height: 16),
              _buildField("Quantidade Produzida", quantityController, number: true),
              const SizedBox(height: 16),
              _buildField("Quantidade Descartada", discardedController, number: true),
              const SizedBox(height: 16),
              _buildField("Operador Responsável", operatorController),
              const SizedBox(height: 16),
              _buildField("Observações", notesController),
              const SizedBox(height: 32),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }
}
