class Movel {
  final int id;
  final String tamanho;
  final bool is1door;
  final bool is2doors;
  final bool is3doors;
  final double priceBranco;
  final double priceCor;
  final double priceTampa;
  final int aquarioIdFk;

  Movel({
    required this.id,
    required this.tamanho,
    required this.is1door,
    required this.is2doors,
    required this.is3doors,
    required this.priceBranco,
    required this.priceCor,
    required this.priceTampa,
    required this.aquarioIdFk,
  });

  factory Movel.fromJson(Map<String, dynamic> json) {
    return Movel(
      id: json['id'],
      tamanho: json['tamanho'],
      is1door: json['is1door'] ?? false,
      is2doors: json['is2doors'] ?? false,
      is3doors: json['is3doors'] ?? false,
      priceBranco: (json['price_branco'] as num).toDouble(),
      priceCor: (json['price_cor'] as num).toDouble(),
      priceTampa: (json['price_tampa'] as num).toDouble(),
      aquarioIdFk: json['aquario_id_fk'],
    );
  }
}
