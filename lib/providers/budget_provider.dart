import 'package:flutter/material.dart';
import '../models/aquarium_model.dart';
import '../models/movel_model.dart';
import '../models/mdf_model.dart';
import '../models/orcamento_model.dart';
import '../services/budget_service.dart';

class BudgetProvider with ChangeNotifier {
  final BudgetService _service = BudgetService();

  // Dados vindos do Supabase
  List<Aquario> aquarios = [];
  List<CorMDF> coresMDF = [];

  // Seleções atuais do usuário
  Aquario? selectedAquario;
  Movel? selectedMovel;
  CorMDF? selectedCorMDF;

  // Variáveis de configuração
  bool temSump = false;
  bool temMovel = false;
  bool temTampa = false;
  int espessuraMDF = 15;
  String corDoSilicone = 'Incolor'; // Esta era a variável que estava faltando!
  String cidadeFrete = 'Retirada';

  // Carregamento inicial de dados
  Future<void> init() async {
    try {
      aquarios = await _service.fetchAquarios();
      coresMDF = await _service.fetchCoresMDF();
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao carregar dados: $e');
    }
  }

  // Quando o usuário clica em um aquário
  void selectAquario(Aquario? aquario) async {
    selectedAquario = aquario;
    temMovel = false; // Resetamos o móvel se ele trocar de aquário
    selectedMovel = null;
    selectedCorMDF = null;

    if (aquario != null) {
      selectedMovel = await _service.fetchMovelPorAquario(aquario.id);
    }
    notifyListeners();
  }

  // Métodos de atualização simples
  void setTemSump(bool value) {
    temSump = value;
    notifyListeners();
  }

  void setTemMovel(bool value) {
    temMovel = value;
    if (!value) {
      temTampa = false;
      selectedCorMDF = null;
    }
    notifyListeners();
  }

  void setCidade(String cidade) {
    cidadeFrete = cidade;
    notifyListeners();
  }

  // --- LÓGICA DE CÁLCULO DE PREÇOS ---

  double get precoFrete {
    switch (cidadeFrete) {
      case 'SJC':
      case 'Jacareí':
      case 'Caçapava':
        return 50.0;
      case 'Taubaté':
      case 'Pindamonhangaba':
        return 100.0;
      default:
        return 0.0;
    }
  }

  double get precoMovelCalculado {
    if (!temMovel || selectedMovel == null) return 0.0;

    // Se a cor for diferente de "Branco", usamos o preço de cor
    bool isColorido =
        selectedCorMDF != null && selectedCorMDF!.nome != 'Branco';
    double basePrice =
        isColorido ? selectedMovel!.priceCor : selectedMovel!.priceBranco;

    double adicionalTampa = temTampa ? selectedMovel!.priceTampa : 0.0;
    double adicionalCor = selectedCorMDF?.precoAdicional ?? 0.0;

    return basePrice + adicionalTampa + adicionalCor;
  }

  double get precoTotal {
    if (selectedAquario == null) return 0.0;

    double total = selectedAquario!.preco;

    if (temSump && selectedAquario!.precoSump != null) {
      total += selectedAquario!.precoSump!;
    }

    return total + precoMovelCalculado + precoFrete;
  }

  // Cálculos para a tela de Resumo
  double get totalCartao => precoTotal * 1.15; // 15% de taxa para 10x
  double get valorParcela => totalCartao / 10;

  // FUNÇÃO PARA SALVAR NO SUPABASE
  Future<int> gerarOrcamentoNoBanco() async {
    final novoOrcamento = Orcamento(
      aquarioTamanho: selectedAquario?.tamanho ?? '',
      temSump: temSump,
      isMovel: temMovel,
      corDoMovel: selectedCorMDF?.nome ?? 'N/A',
      freteCidade: cidadeFrete,
      precoAquario: selectedAquario?.preco ?? 0,
      precoMovel: precoMovelCalculado,
      precoFrete: precoFrete,
      pricePix: precoTotal,
      precoCC: totalCartao,
    );

    return await _service.salvarOrcamento(novoOrcamento);
  }

  // Atalho para atualizar qualquer campo e avisar a tela
  void atualizar(VoidCallback fn) {
    fn();
    notifyListeners();
  }
}
