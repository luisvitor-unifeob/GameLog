import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/game_view_model.dart';
import '../models/game_model.dart';

class BibliotecaPage extends StatefulWidget {
  const BibliotecaPage({super.key});

  @override
  State<BibliotecaPage> createState() => _BibliotecaPageState();
}

class _BibliotecaPageState extends State<BibliotecaPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<GameViewModel>().carregarBiblioteca());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    final jogando = vm.biblioteca.where((g) => g.status == 'jogando').toList();
    final zerados = vm.biblioteca.where((g) => g.status == 'zerado').toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Minha Biblioteca',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: (jogando.isEmpty && zerados.isEmpty)
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_esports, size: 64, color: Colors.black26),
                  SizedBox(height: 16),
                  Text('Nenhum jogo na biblioteca',
                      style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('Busque jogos e adicione como Jogando ou Zerado',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (jogando.isNotEmpty) ...[
                  _secaoTitulo('🎮 Jogando', Colors.green),
                  ...jogando.map((g) => _gameCard(context, vm, g, Colors.green, 'Jogando')),
                  const SizedBox(height: 16),
                ],
                if (zerados.isNotEmpty) ...[
                  _secaoTitulo('🏆 Zerados', const Color(0xFFFFD700)),
                  ...zerados.map((g) => _gameCard(context, vm, g, const Color(0xFFFFD700), 'Zerado')),
                ],
              ],
            ),
    );
  }

  Widget _secaoTitulo(String titulo, Color cor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(titulo,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cor)),
    );
  }

  Widget _gameCard(BuildContext context, GameViewModel vm, GameModel game,
      Color statusColor, String statusTexto) {
    return Dismissible(
      key: Key(game.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => vm.deletarJogo(game.id!),
      child: GestureDetector(
        onTap: () => _mostrarOpcoes(context, vm, game),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                child: game.capa != null
                    ? Image.network(game.capa!, width: 90, height: 75, fit: BoxFit.cover)
                    : Container(width: 90, height: 75, color: Colors.grey[200]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(game.nome,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (game.genero != null)
                      Text(game.genero!,
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    if (game.notaPessoal != null)
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          Text(' ${game.notaPessoal!.toStringAsFixed(1)}',
                              style: const TextStyle(color: Colors.black54, fontSize: 12)),
                        ],
                      )
                    else
                      const Text('Toque para avaliar',
                          style: TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor),
                ),
                child: Text(statusTexto,
                    style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarOpcoes(BuildContext context, GameViewModel vm, GameModel game) {
    final notaController = TextEditingController(
        text: game.notaPessoal?.toStringAsFixed(1) ?? '');

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(game.nome,
                style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
            const SizedBox(height: 16),
            const Text('Alterar Status',
                style: TextStyle(color: Colors.black54, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      vm.atualizarStatus(game.id!, 'jogando');
                      Navigator.pop(context);
                    },
                    icon: const Text('🎮'),
                    label: const Text('Jogando'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      vm.atualizarStatus(game.id!, 'zerado');
                      Navigator.pop(context);
                    },
                    icon: const Text('🏆'),
                    label: const Text('Zerado'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFFD700),
                      side: const BorderSide(color: Color(0xFFFFD700)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Minha Avaliação',
                style: TextStyle(color: Colors.black54, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: notaController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Nota (0-5)',
                prefixIcon: const Icon(Icons.star, color: Colors.amber),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final nota = double.tryParse(notaController.text);
                  if (nota != null) {
                    await vm.atualizarNota(game.id!, nota);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Salvar Avaliação',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}