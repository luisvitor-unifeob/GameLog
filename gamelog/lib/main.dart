import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'src/app_gamelog.dart';
import 'src/viewmodel/login_view_model.dart';
import 'src/viewmodel/cadastro_view_model.dart';
import 'src/viewmodel/game_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => CadastroViewModel()),
        ChangeNotifierProvider(create: (_) => GameViewModel()),
      ],
      child: const AppGameLog(),
    ),
  );
}