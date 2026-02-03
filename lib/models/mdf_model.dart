class CorMDF {
  final int id;
  final String nome;
  final String? linkParaImagem;
  final int espessura;
  final double precoAdicional;

  CorMDF({
    required this.id,
    required this.nome,
    this.linkParaImagem,
    required this.espessura,
    required this.precoAdicional,
  });

  factory CorMDF.fromJson(Map<String, dynamic> json) {
    return CorMDF(
      id: json['id'],
      nome: json['nome'],
      linkParaImagem: json['link_para_imagem'],
      espessura: json['espessura'],
      precoAdicional: (json['preco_adicional'] as num).toDouble(),
    );
  }
}
