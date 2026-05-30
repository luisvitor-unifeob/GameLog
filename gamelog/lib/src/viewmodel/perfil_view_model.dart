import 'package:flutter/material.dart';
import '../services/perfil_service.dart';
import '../models/perfil_model.dart';
import '../helpers/auth_storage.dart';

class PerfilViewModel extends ChangeNotifier {
  bool isLoading = false;
  PerfilModel? perfil;
  String? errorMessage;

  Future<void> carregarPerfil() async {
    isLoading = true;
    notifyListeners();

    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        perfil = await PerfilService().getPerfil(token);
      }
    } catch (e) {
      errorMessage = 'Erro ao carregar perfil';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> atualizarPerfil(String nome, String? fotoPerfil, String? fotoCapa) async {
    isLoading = true;
    notifyListeners();

    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        final sucesso = await PerfilService().atualizarPerfil(token, nome, fotoPerfil, fotoCapa);
        if (sucesso) await carregarPerfil();
        isLoading = false;
        notifyListeners();
        return sucesso;
      }
    } catch (e) {
      errorMessage = 'Erro ao atualizar perfil';
    }

    isLoading = false;
    notifyListeners();
    return false;
  }
}