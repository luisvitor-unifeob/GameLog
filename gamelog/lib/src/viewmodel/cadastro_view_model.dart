import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../helpers/auth_storage.dart';

class CadastroViewModel extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;

  Future<bool> cadastrar(String nome, String email, String senha) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await AuthService().cadastrar(nome, email, senha);
      if (data['token'] != null) {
        await AuthStorage.salvar(data['token'], data['user']['nome'], data['user']['id']);
        isLoading = false;
        notifyListeners();
        return true;
      }
      errorMessage = data['message'] ?? 'Erro ao cadastrar';
    } catch (e) {
      errorMessage = 'Erro de conexão com o servidor';
    }

    isLoading = false;
    notifyListeners();
    return false;
  }
}