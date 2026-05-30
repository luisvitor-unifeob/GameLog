class PerfilModel {
  final int id;
  final String nome;
  final String email;
  final String? fotoPerfil;
  final String? fotoCapa;

  PerfilModel({
    required this.id,
    required this.nome,
    required this.email,
    this.fotoPerfil,
    this.fotoCapa,
  });

  factory PerfilModel.fromJson(Map<String, dynamic> json) {
    return PerfilModel(
      id: json['id'],
      nome: json['nome'],
      email: json['email'],
      fotoPerfil: json['foto_perfil'],
      fotoCapa: json['foto_capa'],
    );
  }
}