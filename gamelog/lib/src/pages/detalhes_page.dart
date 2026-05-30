import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_model.dart';
import '../viewmodel/game_view_model.dart';
import '../widgets/button_widget.dart';

class DetalhesPage extends StatefulWidget {
  final GameModel game;
  final List<Map<String, dynamic>> precos;
  final bool jaNaLista;

  const DetalhesPage({
    super.key,
    required this.game,
    required this.precos,
    this.jaNaLista = false,
  });

  @override
  State<DetalhesPage> createState() => _DetalhesPageState();
}

class _DetalhesPageState extends State<DetalhesPage> {
  String _statusSelecionado = 'jogando';
  final _notaController = TextEditingController();
  final _precoController = TextEditingController();

  @override
  void dispose() {
    _notaController.dispose();
    _precoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          widget.game.nome,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.game.capa != null)
              Image.network(
                widget.game.capa!,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.game.nome,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  if (widget.game.genero != null)
                    Row(
                      children: [
                        const Icon(Icons.gamepad, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(widget.game.genero!,
                              style: const TextStyle(color: Colors.black54)),
                        ),
                      ],
                    ),
                  const SizedBox(height: 4),
                  if (widget.game.nota != null)
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text('${widget.game.nota!.toStringAsFixed(1)} / 5',
                            style: const TextStyle(color: Colors.black54)),
                      ],
                    ),
                  if (widget.game.descricao != null && widget.game.descricao!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Sobre o jogo',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                    const SizedBox(height: 8),
                    Text(
                      widget.game.descricao!,
                      style: const TextStyle(color: Colors.black54, height: 1.5),
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  // Preços das lojas
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text('💰 Preços nas lojas',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
                  const SizedBox(height: 12),
                  if (widget.precos.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.grey),
                          SizedBox(width: 8),
                          Text('Preços não encontrados para este jogo',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  else
                    ...widget.precos.map((preco) {
                      final bool disponivel = preco['disponivel'] == true;
                      final double? valor = preco['preco'] != null
                          ? (preco['preco'] as num).toDouble()
                          : null;

                      Color lojaColor = Colors.grey;
                      if (preco['loja'] == 'Steam') lojaColor = const Color(0xFF1B2838);
                      if (preco['loja'] == 'Epic Games') lojaColor = Colors.black;
                      if (preco['loja'] == 'Nuuvem') lojaColor = const Color(0xFF00A651);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: disponivel ? lojaColor.withValues(alpha: 0.05) : Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: disponivel ? lojaColor.withValues(alpha: 0.3) : Colors.grey[200]!,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.store, color: disponivel ? lojaColor : Colors.grey, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                preco['loja'] ?? '',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: disponivel ? lojaColor : Colors.grey),
                              ),
                            ),
                            disponivel
                                ? Text(
                                    'R\$ ${valor!.toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: lojaColor,
                                        fontSize: 16),
                                  )
                                : const Text('Indisponível',
                                    style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      );
                    }),

                  // Só mostra botões se NÃO estiver na lista de desejos
                  if (!widget.jaNaLista) ...[
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final preco = double.tryParse(_precoController.text);
                        final gameParaSalvar = GameModel(
                          rawgId: widget.game.rawgId,
                          nome: widget.game.nome,
                          capa: widget.game.capa,
                          nota: widget.game.nota,
                          genero: widget.game.genero,
                          status: 'quero_comprar',
                          preco: preco,
                        );
                        final sucesso = await vm.salvarJogo(gameParaSalvar);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(sucesso
                                  ? 'Adicionado à lista de desejos!'
                                  : 'Erro ao adicionar'),
                              backgroundColor: sucesso ? Colors.orange : Colors.red,
                            ),
                          );
                          if (sucesso) Navigator.pop(context);
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Row(
                          children: [
                            const Text('🛒', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Adicionar à Lista de Desejos',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                                  Text('Informe o preço abaixo (opcional)',
                                      style: TextStyle(color: Colors.orange, fontSize: 11)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, color: Colors.orange, size: 16),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _precoController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        labelText: 'Preço (R\$) — opcional',
                        labelStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.attach_money, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text('Adicionar à biblioteca',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _statusSelecionado = 'jogando'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: _statusSelecionado == 'jogando' ? Colors.green : Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _statusSelecionado == 'jogando' ? Colors.green : Colors.grey[300]!,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text('🎮', style: TextStyle(fontSize: 28)),
                                  const SizedBox(height: 4),
                                  Text('Jogando',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: _statusSelecionado == 'jogando' ? Colors.white : Colors.black)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _statusSelecionado = 'zerado'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: _statusSelecionado == 'zerado' ? const Color(0xFFFFD700) : Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _statusSelecionado == 'zerado' ? const Color(0xFFFFD700) : Colors.grey[300]!,
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Text('🏆', style: TextStyle(fontSize: 28)),
                                  const SizedBox(height: 4),
                                  Text('Zerado',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: _statusSelecionado == 'zerado' ? Colors.white : Colors.black)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _notaController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        labelText: 'Minha nota (0-5)',
                        labelStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.star, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ButtonWidget(
                      texto: 'Salvar na Biblioteca',
                      isLoading: vm.isLoading,
                      onPressed: () async {
                        final gameParaSalvar = GameModel(
                          rawgId: widget.game.rawgId,
                          nome: widget.game.nome,
                          capa: widget.game.capa,
                          nota: widget.game.nota,
                          genero: widget.game.genero,
                          status: _statusSelecionado,
                          notaPessoal: double.tryParse(_notaController.text),
                        );
                        final sucesso = await vm.salvarJogo(gameParaSalvar);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(sucesso ? 'Jogo salvo com sucesso!' : 'Erro ao salvar jogo'),
                              backgroundColor: sucesso ? Colors.green : Colors.red,
                            ),
                          );
                          if (sucesso) Navigator.pop(context);
                        }
                      },
                    ),
                  ] else ...[
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('🛒', style: TextStyle(fontSize: 24)),
                          SizedBox(width: 12),
                          Text('Já está na sua lista de desejos',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 16)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}