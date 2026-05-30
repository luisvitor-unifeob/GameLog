import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/game_view_model.dart';
import '../models/game_model.dart';
import '../services/game_service.dart';
import '../helpers/auth_storage.dart';

class DesejosPage extends StatefulWidget {
  const DesejosPage({super.key});

  @override
  State<DesejosPage> createState() => _DesejosPageState();
}

class _DesejosPageState extends State<DesejosPage> {
  final _orcamentoController = TextEditingController();
  double _orcamento = 0;
  Map<int, List<Map<String, dynamic>>> _precosCache = {};
  Set<int> _carregandoPrecos = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<GameViewModel>().carregarBiblioteca());
  }

  @override
  void dispose() {
    _orcamentoController.dispose();
    super.dispose();
  }

  Future<void> _buscarPrecos(GameModel game) async {
    if (_precosCache.containsKey(game.rawgId)) return;
    if (_carregandoPrecos.contains(game.rawgId)) return;

    setState(() => _carregandoPrecos.add(game.rawgId));

    try {
      final token = await AuthStorage.getToken();
      if (token != null) {
        final precos = await GameService().buscarPrecos(game.nome, token);
        setState(() {
          _precosCache[game.rawgId] = precos;
          _carregandoPrecos.remove(game.rawgId);
        });
      }
    } catch (e) {
      setState(() => _carregandoPrecos.remove(game.rawgId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GameViewModel>();
    final desejos = vm.biblioteca.where((g) => g.status == 'quero_comprar').toList();

    // Busca preços para todos os jogos
    for (final game in desejos) {
      _buscarPrecos(game);
    }

    // Calcula menor preço disponível para cada jogo
    double totalMinimo = 0;
    for (final game in desejos) {
      final precos = _precosCache[game.rawgId] ?? [];
      final disponivel = precos.where((p) => p['disponivel'] == true).toList();
      if (disponivel.isNotEmpty) {
        final menor = disponivel.map((p) => (p['preco'] as num).toDouble()).reduce((a, b) => a < b ? a : b);
        totalMinimo += menor;
      } else if (game.preco != null) {
        totalMinimo += game.preco!;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Lista de Desejos',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('💰 Meu Orçamento',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                TextField(
                  controller: _orcamentoController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Valor disponível (R\$)',
                    prefixIcon: const Icon(Icons.attach_money),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (v) =>
                      setState(() => _orcamento = double.tryParse(v) ?? 0),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total mínimo da lista:',
                        style: TextStyle(color: Colors.black54)),
                    Text('R\$ ${totalMinimo.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                if (_orcamento > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Saldo após compras:',
                          style: TextStyle(color: Colors.black54)),
                      Text(
                        'R\$ ${(_orcamento - totalMinimo).toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: (_orcamento - totalMinimo) >= 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: vm.isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.orange))
                : desejos.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined,
                                size: 64, color: Colors.black26),
                            SizedBox(height: 16),
                            Text('Nenhum jogo na lista de desejos',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: desejos.length,
                        itemBuilder: (context, index) {
                          final game = desejos[index];
                          final precos = _precosCache[game.rawgId] ?? [];
                          final carregando = _carregandoPrecos.contains(game.rawgId);
                          final disponiveis = precos.where((p) => p['disponivel'] == true).toList();

                          double? menorPreco;
                          if (disponiveis.isNotEmpty) {
                            menorPreco = disponiveis.map((p) => (p['preco'] as num).toDouble()).reduce((a, b) => a < b ? a : b);
                          }

                          final dentroOrcamento = _orcamento > 0 && menorPreco != null && menorPreco <= _orcamento;
                          final foraOrcamento = _orcamento > 0 && menorPreco != null && menorPreco > _orcamento;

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
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 2)),
                                ],
                                border: Border.all(
                                  color: dentroOrcamento ? Colors.green : foraOrcamento ? Colors.red : Colors.grey[200]!,
                                  width: dentroOrcamento || foraOrcamento ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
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
                                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis),
                                            if (game.genero != null)
                                              Text(game.genero!,
                                                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      if (dentroOrcamento)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 12),
                                          child: Icon(Icons.check_circle, color: Colors.green),
                                        )
                                      else if (foraOrcamento)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 12),
                                          child: Icon(Icons.cancel, color: Colors.red),
                                        ),
                                    ],
                                  ),
                                  if (carregando)
                                    const Padding(
                                      padding: EdgeInsets.all(8),
                                      child: LinearProgressIndicator(color: Colors.orange),
                                    )
                                  else if (precos.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                                      child: Column(
                                        children: precos.map((preco) {
                                          final bool disponivel = preco['disponivel'] == true;
                                          final double? valor = preco['preco'] != null
                                              ? (preco['preco'] as num).toDouble()
                                              : null;

                                          Color lojaColor = Colors.grey;
                                          if (preco['loja'] == 'Steam') lojaColor = const Color(0xFF1B2838);
                                          if (preco['loja'] == 'Epic Games') lojaColor = Colors.black;
                                          if (preco['loja'] == 'Nuuvem') lojaColor = const Color(0xFF00A651);

                                          return Padding(
                                            padding: const EdgeInsets.only(top: 4),
                                            child: Row(
                                              children: [
                                                Icon(Icons.store, size: 14, color: disponivel ? lojaColor : Colors.grey),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(preco['loja'],
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          color: disponivel ? lojaColor : Colors.grey,
                                                          fontWeight: FontWeight.w500)),
                                                ),
                                                Text(
                                                  disponivel ? 'R\$ ${valor!.toStringAsFixed(2)}' : 'Indisponível',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.bold,
                                                      color: disponivel ? lojaColor : Colors.grey),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}