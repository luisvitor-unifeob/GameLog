import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/perfil_model.dart';

class PerfilService {
  static const String baseUrl = 'http://localhost:3000';

  Future<PerfilModel?> getPerfil(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/perfil'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return PerfilModel.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  Future<bool> atualizarPerfil(String token, String nome, String? fotoPerfil, String? fotoCapa) async {
    final response = await http.put(
      Uri.parse('$baseUrl/perfil'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'nome': nome,
        'foto_perfil': fotoPerfil,
        'foto_capa': fotoCapa,
      }),
    );
    return response.statusCode == 200;
  }
}