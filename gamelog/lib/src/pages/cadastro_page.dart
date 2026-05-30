import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/cadastro_view_model.dart';
import '../widgets/button_widget.dart';
import '../widgets/campo_formulario_widget.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CadastroViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Criar conta', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Icon(Icons.sports_esports, size: 60, color: Color(0xFF6C63FF)),
              const SizedBox(height: 8),
              const Text(
                'Crie sua conta',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
              ),
              const Text(
                'Comece a montar sua biblioteca',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 32),
              CampoFormularioWidget(
                label: 'Nome',
                controller: _nomeController,
                prefixIcon: Icons.person,
              ),
              const SizedBox(height: 16),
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
                texto: 'Cadastrar',
                isLoading: vm.isLoading,
                onPressed: () async {
                  final sucesso = await vm.cadastrar(
                    _nomeController.text,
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
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Já tem conta? Faça login',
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