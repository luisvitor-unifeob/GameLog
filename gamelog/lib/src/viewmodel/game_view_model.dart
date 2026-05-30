import 'package:flutter/material.dart';
import '../services/game_service.dart';
import '../models/game_model.dart';
import '../helpers/auth_storage.dart';

class GameViewModel extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  List<GameModel> resultadoBusca = [];
  List<GameModel> biblioteca = [];

  Future<void> buscarJogos(String query) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      resultadoBusca = await GameService().buscarJogos(query);
    } catch (e) {
      errorMessage = 'Erro ao buscar jogos';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> carregarBiblioteca() async {
    isLoading = true;
    notifyListeners();

    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        biblioteca = await GameService().listarBiblioteca(token);
      }
    } catch (e) {
      errorMessage = 'Erro ao carregar biblioteca';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> salvarJogo(GameModel game) async {
    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        final sucesso = await GameService().salvarJogo(game, token);
        if (sucesso) await carregarBiblioteca();
        return sucesso;
      }
    } catch (e) {
      errorMessage = 'Erro ao salvar jogo';
    }
    return false;
  }

  Future<void> deletarJogo(int id) async {
    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        await GameService().deletarJogo(id, token);
        await carregarBiblioteca();
      }
    } catch (e) {
      errorMessage = 'Erro ao deletar jogo';
    }
  }

  Future<void> atualizarStatus(int id, String status) async {
    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        await GameService().atualizarStatus(id, status, token);
        await carregarBiblioteca();
      }
    } catch (e) {
      errorMessage = 'Erro ao atualizar status';
    }
  }

  Future<void> atualizarNota(int id, double nota) async {
    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        await GameService().atualizarNota(id, nota, token);
        await carregarBiblioteca();
      }
    } catch (e) {
      errorMessage = 'Erro ao atualizar nota';
    }
  }
}