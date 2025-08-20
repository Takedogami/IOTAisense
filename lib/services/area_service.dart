import 'dart:convert';
import 'package:http/http.dart' as http;

/// Serviço responsável por integrar o app Flutter com a API backend.
/// Permite criar áreas, equipamentos e buscar dados do servidor.
class AreaService {
  final String baseUrl;

  AreaService({required this.baseUrl});

  /// Cria uma nova área e retorna o ID gerado pelo backend.
  Future<int?> createArea({
    required String name,
    required int userId,
  }) async {
    final url = Uri.parse('$baseUrl/areas');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'user_id': userId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['area_id'];
    } else {
      print('[ÁreaService] Erro ao criar área: ${response.body}');
      return null;
    }
  }

  /// Cria um novo equipamento vinculado a uma área.
  Future<int?> createEquipamento({
    required String name,
    required int areaId,
  }) async {
    final url = Uri.parse('$baseUrl/equipamentos');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'area_id': areaId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['equipamento_id'];
    } else {
      print('[ÁreaService] Erro ao criar equipamento: ${response.body}');
      return null;
    }
  }

  /// (Opcional) Recupera lista de áreas com equipamentos.
  /// Esse método depende do endpoint `GET /areas` no backend.
  Future<List<Map<String, dynamic>>> getAreasWithEquipamentos() async {
    final url = Uri.parse('$baseUrl/areas');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data);
    } else {
      print('[ÁreaService] Erro ao buscar áreas: ${response.body}');
      return [];
    }
  }
}
