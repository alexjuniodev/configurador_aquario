import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/aquarium_model.dart';
import '../models/movel_model.dart';
import '../models/mdf_model.dart';
import '../models/orcamento_model.dart';

class BudgetService {
  final _supabase = Supabase.instance.client;

  // Busca todos os aquários disponíveis
  Future<List<Aquario>> fetchAquarios() async {
    final response = await _supabase
        .from('aquarios')
        .select()
        .order('capacidade', ascending: true);

    return (response as List).map((json) => Aquario.fromJson(json)).toList();
  }

  // Busca o móvel compatível com o aquário selecionado
  Future<Movel?> fetchMovelPorAquario(int aquarioId) async {
    final response = await _supabase
        .from('moveis')
        .select()
        .eq('aquario_id_fk', aquarioId)
        .maybeSingle();

    if (response == null) return null;
    return Movel.fromJson(response);
  }

  // Busca as cores de MDF disponíveis
  Future<List<CorMDF>> fetchCoresMDF() async {
    final response = await _supabase.from('cores_de_mdf').select();
    return (response as List).map((json) => CorMDF.fromJson(json)).toList();
  }

  // Salva o orçamento inicial (antes do nome/whatsapp)
  Future<int> salvarOrcamento(Orcamento orcamento) async {
    final response = await _supabase
        .from('orcamentos')
        .insert(orcamento.toMap())
        .select('id')
        .single();

    return response['id'];
  }

  // Atualiza o orçamento com dados do cliente (quando ele clica em enviar WhatsApp)
  Future<void> atualizarDadosCliente(
      int id, String nome, String whatsapp) async {
    await _supabase.from('orcamentos').update({
      'cliente_nome': nome,
      'cliente_contato': whatsapp,
    }).eq('id', id);
  }
}
