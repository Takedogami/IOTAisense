import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductionEntryPage extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;

  const ProductionEntryPage({super.key, required this.onSave});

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

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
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
    );
    if (picked != null) {
      controller.text = picked.format(context);
    }
  }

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

      widget.onSave(record); // ✅ Agora salva corretamente
      Navigator.pop(context); // Volta para a tela anterior
    }
  }

  Widget _buildInteractiveField(String label, TextEditingController controller, {required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
      ),
    );
  }

  Widget _buildGradientButton(String label, IconData icon, LinearGradient gradient, VoidCallback onPressed) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onPressed,
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.blueAccent.withOpacity(0.3),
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
              Text(label, style: GoogleFonts.poppins(color: Colors.white, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(colors: [Colors.lightBlueAccent, Colors.blueAccent]);

    return Scaffold(
      appBar: AppBar(
        title: Text("Registro de Produção", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        elevation: 2,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildInteractiveField("Data", dateController, onTap: () => _pickDate(dateController)),
              _buildInteractiveField("Hora Inicial", startTimeController, onTap: () => _pickTime(startTimeController)),
              _buildInteractiveField("Hora Final", endTimeController, onTap: () => _pickTime(endTimeController)),
              _buildTextField("Produto Produzido", productController),
              _buildTextField("Quantidade Produzida", quantityController, number: true),
              _buildTextField("Quantidade Descartada", discardedController, number: true),
              _buildTextField("Operador Responsável", operatorController),
              _buildTextField("Observações", notesController),
              const SizedBox(height: 24),
              _buildGradientButton("Salvar Registro", Icons.save, gradient, _submitForm),
            ],
          ),
        ),
      ),
    );
  }
}
