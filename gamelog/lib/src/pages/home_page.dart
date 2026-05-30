import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../helpers/auth_storage.dart';
import '../viewmodel/perfil_view_model.dart';
import '../viewmodel/game_view_model.dart';
import 'perfil_page.dart';
import 'desejos_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String nome = '';

  @override
  void initState() {
    super.initState();
    _carregarNome();
  }

  Future<void> _carregarNome() async {
    final n = await AuthStorage.getNome();
    setState(() => nome = n ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('GameLog',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MultiProvider(
                    providers: [
                      ChangeNotifierProvider(create: (_) => PerfilViewModel()),
                    ],
                    child: const PerfilPage(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              await AuthStorage.limpar();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, $nome! 👾',
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 8),
            const Text('O que você quer fazer hoje?',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            _menuCard(
              context,
              icon: Icons.search,
              titulo: 'Buscar Jogos',
              subtitulo: 'Pesquise jogos na RAWG',
              cor: const Color(0xFF6C63FF),
              onTap: () => Navigator.pushNamed(context, '/busca'),
            ),
            const SizedBox(height: 16),
            _menuCard(
              context,
              icon: Icons.library_books,
              titulo: 'Minha Biblioteca',
              subtitulo: 'Jogos que está jogando e zerados',
              cor: Colors.green,
              onTap: () => Navigator.pushNamed(context, '/biblioteca'),
            ),
            const SizedBox(height: 16),
            _menuCard(
              context,
              icon: Icons.shopping_cart,
              titulo: 'Lista de Desejos',
              subtitulo: 'Jogos que você quer comprar',
              cor: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DesejosPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(BuildContext context, {
    required IconData icon,
    required String titulo,
    required String subtitulo,
    required Color cor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 2)),
          ],
          border: Border.all(color: cor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: cor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  Text(subtitulo,
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: cor, size: 16),
          ],
        ),
      ),
    );
  }
}