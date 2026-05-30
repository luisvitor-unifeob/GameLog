class GameModel {
  final int? id;
  final int rawgId;
  final String nome;
  final String? capa;
  final double? nota;
  final String? genero;
  String status;
  final double? preco;
  final double? notaPessoal;
  final String? descricao;

  GameModel({
    this.id,
    required this.rawgId,
    required this.nome,
    this.capa,
    this.nota,
    this.genero,
    required this.status,
    this.preco,
    this.notaPessoal,
    this.descricao,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'],
      rawgId: json['rawg_id'] ?? json['id'],
      nome: json['name'] ?? json['nome'],
      capa: json['background_image'] ?? json['capa'],
      nota: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      genero: json['genres'] != null && (json['genres'] as List).isNotEmpty
          ? (json['genres'] as List).map((g) => g['name']).join(', ')
          : json['genero'],
      status: json['status'] ?? 'jogando',
      preco: json['preco'] != null ? (json['preco'] as num).toDouble() : null,
      notaPessoal: json['nota_pessoal'] != null ? (json['nota_pessoal'] as num).toDouble() : null,
      descricao: json['description_raw'] ?? json['descricao'],
    );
  }
}