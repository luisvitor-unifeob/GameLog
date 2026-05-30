import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_model.dart';

class GameService {
  static const String baseUrl = 'http://localhost:3000';
  static const String rawgKey = '9f776deb94d545119d17bffab4828aeb';
  static const String rawgUrl = 'https://api.rawg.io/api';

  Future<List<GameModel>> buscarJogos(String query) async {
    final response = await http.get(
      Uri.parse('$rawgUrl/games?key=$rawgKey&search=$query&page_size=10'),
    );
    final data = jsonDecode(response.body);
    final List results = data['results'];
    return results.map((e) => GameModel.fromJson(e)).toList();
  }

  Future<GameModel> buscarDetalhes(int rawgId) async {
    final response = await http.get(
      Uri.parse('$rawgUrl/games/$rawgId?key=$rawgKey'),
    );
    final data = jsonDecode(response.body);
    return GameModel.fromJson(data);
  }

  Future<List<Map<String, dynamic>>> buscarPrecos(String nome, String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/games/precos?nome=${Uri.encodeComponent(nome)}'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final data = jsonDecode(response.body);
    final List precos = data['precos'] ?? [];
    return precos.cast<Map<String, dynamic>>();
  }

  Future<List<GameModel>> listarBiblioteca(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/games'),
      headers: {'Authorization': 'Bearer $token'},
    );
    final List data = jsonDecode(response.body);
    return data.map((e) => GameModel.fromJson(e)).toList();
  }

  Future<bool> salvarJogo(GameModel game, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/games'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'rawg_id': game.rawgId,
        'nome': game.nome,
        'capa': game.capa,
        'nota': game.nota,
        'genero': game.genero,
        'status': game.status,
        'preco': game.preco,
        'nota_pessoal': game.notaPessoal,
      }),
    );
    return response.statusCode == 201;
  }

  Future<bool> deletarJogo(int id, String token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/games/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response.statusCode == 200;
  }

  Future<bool> atualizarStatus(int id, String status, String token) async {
    final response = await http.put(
      Uri.parse('$baseUrl/games/$id/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );
    return response.statusCode == 200;
  }

  Future<bool> atualizarNota(int id, double nota, String token) async {
    final response = await http.put(
      Uri.parse('$baseUrl/games/$id/nota'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'nota_pessoal': nota}),
    );
    return response.statusCode == 200;
  }
}