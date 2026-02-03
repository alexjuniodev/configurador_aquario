class Orcamento {
  final int? id;
  final String? clienteNome;
  final String? clienteContato;
  final String aquarioTamanho;
  final bool temSump;
  final bool isMovel;
  final String? corDoMovel;
  final String freteCidade;
  final double precoAquario;
  final double precoMovel;
  final double precoFrete;
  final double pricePix;
  final double precoCC;

  Orcamento({
    this.id,
    this.clienteNome,
    this.clienteContato,
    required this.aquarioTamanho,
    required this.temSump,
    required this.isMovel,
    this.corDoMovel,
    required this.freteCidade,
    required this.precoAquario,
    required this.precoMovel,
    required this.precoFrete,
    required this.pricePix,
    required this.precoCC,
  });

  // Converte para Map para salvar no Supabase (Insert)
  Map<String, dynamic> toMap() {
    return {
      'cliente_nome': clienteNome,
      'cliente_contato': clienteContato,
      'aquariotamanho': aquarioTamanho,
      'sump': temSump,
      'ismovel': isMovel,
      'cordomovel': corDoMovel,
      'frete': freteCidade,
      'precoaquario': precoAquario,
      'precomovel': precoMovel,
      'precofrete': precoFrete,
      'pricepix': pricePix,
      'precocc': precoCC,
    };
  }
}
