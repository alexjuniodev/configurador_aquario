class Aquario {
  final int id;
  final String tamanho;
  final double preco;
  final int capacidade;
  final double? precoSump;
  final String? imagemAquario;

  Aquario({
    required this.id,
    required this.tamanho,
    required this.preco,
    required this.capacidade,
    this.precoSump,
    this.imagemAquario,
  });

  // Converte o JSON do Supabase para o objeto Flutter
  factory Aquario.fromJson(Map<String, dynamic> json) {
    return Aquario(
      id: json['id'],
      tamanho: json['tamanho'],
      preco: (json['preco'] as num).toDouble(),
      capacidade: json['capacidade'],
      precoSump: json['preco_sump'] != null
          ? (json['preco_sump'] as num).toDouble()
          : null,
      imagemAquario: json['imagem_aquario'],
    );
  }
}
