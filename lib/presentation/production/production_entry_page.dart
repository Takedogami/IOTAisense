import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';

class ProductionEntryPage extends StatefulWidget {
  final Box box;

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

  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() => _opacity = 1);
    });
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

      widget.box.add(record);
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        style: GoogleFonts.poppins(color: textColor),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          filled: true,
          fillColor: fieldColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
      ),
    );
  }

  Widget _buildSaveButton() {
    return GestureDetector(
      onTap: _submitForm,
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
              Icon(Icons.save, color: Colors.white),
              SizedBox(width: 8),
              Text("Salvar Registro", style: TextStyle(color: Colors.white, fontSize: 16)),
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
        title: Text("Registro de Produção", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
          AnimatedOpacity(
            duration: const Duration(milliseconds: 700),
            opacity: _opacity,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildField("Data", dateController, readOnly: true, onTap: () => _pickDate(dateController), icon: Icons.calendar_today),
                    _buildField("Hora Inicial", startTimeController, readOnly: true, onTap: () => _pickTime(startTimeController), icon: Icons.access_time),
                    _buildField("Hora Final", endTimeController, readOnly: true, onTap: () => _pickTime(endTimeController), icon: Icons.access_time),
                    _buildField("Produto Produzido", productController),
                    _buildField("Quantidade Produzida", quantityController, number: true),
                    _buildField("Quantidade Descartada", discardedController, number: true),
                    _buildField("Operador Responsável", operatorController),
                    _buildField("Observações", notesController),
                    const SizedBox(height: 24),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
