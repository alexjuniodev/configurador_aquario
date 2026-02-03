import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/budget_provider.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BudgetProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Resumo do Orçamento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detalhamento',
                style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            _buildRow('Aquário ${provider.selectedAquario?.tamanho}',
                provider.selectedAquario?.preco ?? 0),
            if (provider.temSump)
              _buildRow(
                  'Adicional Sump', provider.selectedAquario?.precoSump ?? 0),
            if (provider.temMovel)
              _buildRow(
                  'Móvel sob medida',
                  provider.temMovel
                      ? (provider.selectedCorMDF?.nome == 'Branco'
                          ? provider.selectedMovel!.priceBranco
                          : provider.selectedMovel!.priceCor)
                      : 0),
            if (provider.temTampa)
              _buildRow(
                  'Tampa de madeira', provider.selectedMovel?.priceTampa ?? 0),
            _buildRow('Frete (${provider.cidadeFrete})', provider.precoFrete),

            const Divider(height: 40),

            // TOTAL
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('TOTAL:',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(
                  'R\$ ${provider.precoTotal.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF673AB7)),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // FORMAS DE PAGAMENTO
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.pix, color: Colors.green),
                  const SizedBox(width: 12),
                  Text(
                      'À vista no PIX: R\$ ${provider.precoTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.credit_card, color: Colors.blue),
                  const SizedBox(width: 12),
                  Text(
                      'Cartão: 10x de R\$ ${(provider.precoTotal * 1.15 / 10).toStringAsFixed(2)}'),
                ],
              ),
            ),

            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () => _enviarWhatsApp(provider),
                icon: const Icon(Icons.chat),
                label: const Text('Finalizar no WhatsApp'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text('R\$ ${value.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _enviarWhatsApp(BudgetProvider provider) async {
    final mensagem = "Olá! Gostaria de um orçamento para:\n"
        "- Aquário: ${provider.selectedAquario?.tamanho}\n"
        "- Sump: ${provider.temSump ? 'Sim' : 'Não'}\n"
        "- Móvel: ${provider.temMovel ? 'Sim (${provider.selectedCorMDF?.nome})' : 'Não'}\n"
        "- Frete: ${provider.cidadeFrete}\n"
        "*Valor Total: R\$ ${provider.precoTotal.toStringAsFixed(2)}*";

    final url =
        "https://wa.me/SEU_NUMERO_AQUI?text=${Uri.encodeComponent(mensagem)}";
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }
}
