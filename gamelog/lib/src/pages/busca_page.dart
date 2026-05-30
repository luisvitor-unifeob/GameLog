import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:translator/translator.dart';
import '../viewmodel/game_view_model.dart';
import '../widgets/game_card_widget.dart';
import '../models/game_model.dart';
import '../services/game_service.dart';
import '../helpers/auth_storage.dart';
import 'detalhes_page.dart';

class BuscaPage extends StatefulWidget {
  const BuscaPage({super.key});

  @override
  State<BuscaPage> createState() => _BuscaPageState();
}

class _BuscaPageState extends State<BuscaPage> {
  final _buscaController = TextEditingController();
  final _translator = GoogleTranslator();
  bool _carregandoDetalhes = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<GameViewModel>().carregarBiblioteca());
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _abrirDetalhes(BuildContext context, GameModel game) async {
    final vm = context.read<GameViewModel>();

    final jaNaBiblioteca = vm.biblioteca.any(
      (g) => g.rawgId == game.rawgId && (g.status == 'jogando' || g.status == 'zerado'),
    );

    final jaNaLista = vm.biblioteca.any(
      (g) => g.rawgId == game.rawgId && g.status == 'quero_comprar',
    );

    if (jaNaBiblioteca && context.mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Já na biblioteca'),
          content: Text('${game.nome} já está na sua biblioteca!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (jaNaLista && context.mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Já na lista de desejos'),
          content: Text('${game.nome} já está na sua lista de desejos!'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _carregarEAbrirDetalhes(context, game, jaNaLista: true);
              },
              child: const Text('Ver mesmo assim'),
            ),
          ],
        ),
      );
      return;
    }

    _carregarEAbrirDetalhes(context, game);
  }

  Future<void> _carregarEAbrirDetalhes(BuildContext context, GameModel game, {bool jaNaLista = false}) async {
    setState(() => _carregandoDetalhes = true);

    try {
      final token = await AuthStorage.getToken();
      final detalhes = await GameService().buscarDetalhes(game.rawgId);
      String? descricaoTraduzida;

      if (detalhes.descricao != null && detalhes.descricao!.isNotEmpty) {
        final traducao = await _translator.translate(
          detalhes.descricao!,
          from: 'en',
          to: 'pt',
        );
        descricaoTraduzida = traducao.text;
      }

      List<Map<String, dynamic>> precos = [];
      if (token != null) {
        try {
          precos = await GameService().buscarPrecos(game.nome, token);
        } catch (e) {
          precos = [];
        }
      }

      final gameCompleto = GameModel(
        id: game.id,
        rawgId: game.rawgId,
        nome: game.nome,
        capa: game.capa,
        nota: game.nota,
        genero: game.genero,
        status: game.status,
        preco: game.preco,
        notaPessoal: game.notaPessoal,
        descricao: descricaoTraduzida,
      );

      if (context.mounted) {
        setState(() => _carregandoDetalhes = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalhesPage(
              game: gameCompleto,
              precos: precos,
              jaNaLista: jaNaLista,
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        setState(() => _carregandoDetalhes = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalhesPage(
              game: game,
              precos: const [],
              jaNaLista: jaNaLista,
            ),
          ),
        );
      }
    }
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
        title: const Text('Buscar Jogos',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _buscaController,
                        style: const TextStyle(color: Colors.black),
                        decoration: InputDecoration(
                          hintText: 'Digite o nome do jogo...',
                          hintStyle: const TextStyle(color: Colors.grey),
                          prefixIcon: const Icon(Icons.search, color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (value) {
                          if (value.isNotEmpty) vm.buscarJogos(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (_buscaController.text.isNotEmpty) {
                          vm.buscarJogos(_buscaController.text);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Icon(Icons.search, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
                    : vm.resultadoBusca.isEmpty
                        ? const Center(
                            child: Text('Busque um jogo acima',
                                style: TextStyle(color: Colors.grey)),
                          )
                        : ListView.builder(
                            itemCount: vm.resultadoBusca.length,
                            itemBuilder: (context, index) {
                              final game = vm.resultadoBusca[index];
                              final jaNaLista = vm.biblioteca.any(
                                (g) => g.rawgId == game.rawgId && g.status == 'quero_comprar',
                              );
                              final jaNaBiblioteca = vm.biblioteca.any(
                                (g) => g.rawgId == game.rawgId && (g.status == 'jogando' || g.status == 'zerado'),
                              );
                              return Stack(
                                children: [
                                  GameCardWidget(
                                    game: game,
                                    onTap: () => _abrirDetalhes(context, game),
                                  ),
                                  if (jaNaBiblioteca)
                                    Positioned(
                                      top: 8,
                                      right: 24,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: const Text(
                                          '✅ Na biblioteca',
                                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    )
                                  else if (jaNaLista)
                                    Positioned(
                                      top: 8,
                                      right: 24,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.orange,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: const Text(
                                          '🛒 Na lista',
                                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
              ),
            ],
          ),
          if (_carregandoDetalhes)
            Container(
              color: Colors.black45,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text('Carregando detalhes...',
                        style: TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}