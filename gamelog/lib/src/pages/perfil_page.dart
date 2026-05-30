import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../viewmodel/perfil_view_model.dart';
import '../viewmodel/game_view_model.dart';
import '../widgets/button_widget.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final _nomeController = TextEditingController();
  final _picker = ImagePicker();
  String? _fotoPerfil;
  String? _fotoCapa;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await context.read<PerfilViewModel>().carregarPerfil();
      await context.read<GameViewModel>().carregarBiblioteca();
      final perfil = context.read<PerfilViewModel>().perfil;
      if (perfil != null) {
        _nomeController.text = perfil.nome;
        setState(() {
          _fotoPerfil = perfil.fotoPerfil;
          _fotoCapa = perfil.fotoCapa;
        });
      }
    });
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _selecionarImagem(String tipo) async {
    final XFile? imagem = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 70,
    );
    if (imagem != null) {
      final bytes = await imagem.readAsBytes();
      final base64 = base64Encode(bytes);
      setState(() {
        if (tipo == 'perfil') {
          _fotoPerfil = base64;
        } else {
          _fotoCapa = base64;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PerfilViewModel>();
    final gameVm = context.watch<GameViewModel>();
    final jogandoAgora = gameVm.biblioteca.where((g) => g.status == 'jogando').toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 220,
                  pinned: true,
                  backgroundColor: const Color(0xFF6C63FF),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.wallpaper, color: Colors.white),
                      tooltip: 'Alterar capa',
                      onPressed: () => _selecionarImagem('capa'),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        _fotoCapa != null
                            ? Image.memory(base64Decode(_fotoCapa!), fit: BoxFit.cover)
                            : Container(color: const Color(0xFF6C63FF)),
                        Container(color: Colors.black26),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => _selecionarImagem('perfil'),
                                child: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 36,
                                      backgroundColor: Colors.white,
                                      backgroundImage: _fotoPerfil != null
                                          ? MemoryImage(base64Decode(_fotoPerfil!))
                                          : null,
                                      child: _fotoPerfil == null
                                          ? const Icon(Icons.person, size: 36, color: Color(0xFF6C63FF))
                                          : null,
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF6C63FF),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                vm.perfil?.nome ?? '',
                                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Editar Perfil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nomeController,
                          decoration: InputDecoration(
                            labelText: 'Nome',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ButtonWidget(
                          texto: 'Salvar Alterações',
                          isLoading: vm.isLoading,
                          onPressed: () async {
                            final sucesso = await vm.atualizarPerfil(
                              _nomeController.text,
                              _fotoPerfil,
                              _fotoCapa,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(sucesso ? 'Perfil atualizado!' : 'Erro ao atualizar'),
                                  backgroundColor: sucesso ? Colors.green : Colors.red,
                                ),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 24),
                        const Text('🎮 Jogando Agora', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        jogandoAgora.isEmpty
                            ? const Text('Nenhum jogo em andamento', style: TextStyle(color: Colors.grey))
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: jogandoAgora.length,
                                itemBuilder: (context, index) {
                                  final game = jogandoAgora[index];
                                  return ListTile(
                                    leading: game.capa != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.network(game.capa!, width: 50, height: 50, fit: BoxFit.cover),
                                          )
                                        : const Icon(Icons.sports_esports),
                                    title: Text(game.nome),
                                    subtitle: const Text('Jogando', style: TextStyle(color: Colors.green)),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}