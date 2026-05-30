import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/login_view_model.dart';
import '../widgets/button_widget.dart';
import '../widgets/campo_formulario_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              const Icon(Icons.sports_esports, size: 80, color: Color(0xFF6C63FF)),
              const SizedBox(height: 16),
              const Text(
                'GameLog',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const Text(
                'Sua biblioteca de jogos',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              CampoFormularioWidget(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email,
              ),
              const SizedBox(height: 16),
              CampoFormularioWidget(
                label: 'Senha',
                controller: _senhaController,
                obscureText: true,
                prefixIcon: Icons.lock,
              ),
              const SizedBox(height: 8),
              if (vm.errorMessage != null)
                Text(vm.errorMessage!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 24),
              ButtonWidget(
                texto: 'Entrar',
                isLoading: vm.isLoading,
                onPressed: () async {
                  final sucesso = await vm.login(
                    _emailController.text,
                    _senhaController.text,
                  );
                  if (sucesso && context.mounted) {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/cadastro'),
                child: const Text(
                  'Não tem conta? Cadastre-se',
                  style: TextStyle(color: Color(0xFF6C63FF)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}