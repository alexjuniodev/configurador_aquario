import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/budget_provider.dart';
import '../models/aquarium_model.dart';
import 'summary_page.dart';

class SelectionPage extends StatefulWidget {
  const SelectionPage({super.key});

  @override
  State<SelectionPage> createState() => _SelectionPageState();
}

class _SelectionPageState extends State<SelectionPage> {
  // Controlador para o scroll automático
  final ScrollController _scrollController = ScrollController();
  // Chave para identificar onde a seção de personalização começa
  final GlobalKey _glassSectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => Provider.of<BudgetProvider>(context, listen: false).init());
  }

  // Função para rolar a tela suavemente
  void _scrollToGlassSection() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_glassSectionKey.currentContext != null) {
        Scrollable.ensureVisible(
          _glassSectionKey.currentContext!,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BudgetProvider>(
      builder: (context, provider, child) {
        // DEFINIÇÃO DA VARIÁVEL QUE ESTAVA FALTANDO:
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Orçamento Automatizado',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            leading: const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Color(0xFFE1F5FE),
                child: Text('SJC',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue)),
              ),
            ),
          ),
          body: provider.aquarios.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: _scrollController, // Atribuindo o controlador
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(context, 'Tamanho do aquário'),
                      const SizedBox(height: 12),

                      // GRID DE AQUÁRIOS (2 POR LINHA)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 270,
                        ),
                        itemCount: provider.aquarios.length,
                        itemBuilder: (context, index) {
                          final aquario = provider.aquarios[index];
                          final isSelected =
                              provider.selectedAquario?.id == aquario.id;

                          return _buildAquariumCard(
                              context, aquario, isSelected, () {
                            provider.selectAquario(aquario);
                            _scrollToGlassSection(); // Rola ao clicar
                          });
                        },
                      ),

                      if (provider.selectedAquario != null) ...[
                        const Divider(height: 40),

                        // MARCADOR DA SEÇÃO (Onde o scroll vai parar)
                        Container(key: _glassSectionKey),

                        _buildSectionTitle(context, 'Personalização do Vidro'),
                        const SizedBox(height: 16),
                        const Text('Cor do Silicone:',
                            style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildImageOption(
                              context,
                              title: 'Incolor',
                              imageUrl:
                                  'https://vxsvwohrxvbdkhuatexn.supabase.co/storage/v1/object/public/publicBucket/aquarios/60x30x40.png',
                              isSelected: provider.corDoSilicone == 'Incolor',
                              onTap: () {
                                provider.atualizar(
                                    () => provider.corDoSilicone = 'Incolor');
                              },
                            ),
                            const SizedBox(
                                width: 15), // Espaçamento entre os quadros
                            _buildImageOption(
                              context,
                              title: 'Preto',
                              imageUrl:
                                  'https://vxsvwohrxvbdkhuatexn.supabase.co/storage/v1/object/public/publicBucket/aquarios/silicone_preto.jpg',
                              isSelected: provider.corDoSilicone == 'Preto',
                              onTap: () {
                                provider.atualizar(
                                    () => provider.corDoSilicone = 'Preto');
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Com Sump?'),
                          subtitle: const Text(
                              'Filtragem extra lateral ou traseira.'),
                          secondary:
                              const Icon(Icons.waves, color: Color(0xFF673AB7)),
                          value: provider.temSump,
                          onChanged: (val) => provider.setTemSump(val),
                        ),

                        const Divider(height: 40),

                        _buildSectionTitle(context, 'Móvel de Madeira'),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Deseja comprar com o móvel?'),
                          activeColor: const Color(0xFF673AB7),
                          value: provider.temMovel,
                          onChanged: (val) =>
                              provider.setTemMovel(val ?? false),
                        ),

                        if (provider.temMovel) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  colorScheme.primaryContainer.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SwitchListTile(
                                  title: const Text('Tampa de Madeira?'),
                                  value: provider.temTampa,
                                  onChanged: (val) => provider
                                      .atualizar(() => provider.temTampa = val),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text('Espessura da madeira:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500)),
                                ),
                                Row(
                                  children: [
                                    _buildChoiceChip(context, '15mm',
                                        provider.espessuraMDF == 15, () {
                                      provider.atualizar(
                                          () => provider.espessuraMDF = 15);
                                    }),
                                    const SizedBox(width: 10),
                                    _buildChoiceChip(context, '18mm',
                                        provider.espessuraMDF == 18, () {
                                      provider.atualizar(
                                          () => provider.espessuraMDF = 18);
                                    }),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Text('Cor do móvel:',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w500)),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: provider.coresMDF.map((cor) {
                                    return _buildChoiceChip(context, cor.nome,
                                        provider.selectedCorMDF?.id == cor.id,
                                        () {
                                      provider.atualizar(
                                          () => provider.selectedCorMDF = cor);
                                    });
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const Divider(height: 40),

                        _buildSectionTitle(context, 'Entrega / Frete'),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: provider.cidadeFrete,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: [
                            'Retirada',
                            'SJC',
                            'Jacareí',
                            'Caçapava',
                            'Taubaté',
                            'Pindamonhangaba',
                            'Outros'
                          ]
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (val) =>
                              provider.setCidade(val ?? 'Retirada'),
                        ),

                        const SizedBox(height: 40),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9C27B0),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 4,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const SummaryPage()),
                              );
                            },
                            child: const Text('Gerar Orçamento',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 120),
                      ],
                    ],
                  ),
                ),
          bottomSheet: Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2))
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Estimado:',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                Text(
                  'R\$ ${provider.precoTotal.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF673AB7)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // WIDGETS AUXILIARES REUTILIZÁVEIS
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF311B92)),
    );
  }

  Widget _buildChoiceChip(BuildContext context, String label, bool isSelected,
      VoidCallback onSelected) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: const Color(0xFFEDE7F6),
      checkmarkColor: const Color(0xFF673AB7),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF673AB7) : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildImageOption(
    BuildContext context, {
    required String title,
    required String imageUrl,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    // Cor ativa (pode trocar por Theme.of(context).primaryColor se preferir)
    final activeColor = Colors.teal;
    final borderColor = isSelected ? activeColor : Colors.grey.shade400;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          // Altura fixa para manter o aspecto quadrado/retangular
          height: 140,
          decoration: BoxDecoration(
            border: Border.all(
              color: borderColor,
              width: isSelected ? 2.0 : 1.0,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(7), // Levemente menor que a borda
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. A Imagem de fundo
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                        child: Icon(Icons.broken_image, color: Colors.grey));
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2));
                  },
                ),

                // 2. O Rótulo (Texto) no canto superior esquerdo
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ),

                // 3. O Indicador (Radio Button) no canto superior direito
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white, // Fundo branco para destacar o ícone
                    ),
                    child: Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: isSelected ? activeColor : Colors.grey,
                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAquariumCard(BuildContext context, Aquario aquario,
      bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isSelected ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: isSelected ? const Color(0xFF673AB7) : Colors.transparent,
              width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: aquario.imagemAquario != null
                        ? DecorationImage(
                            image: NetworkImage(aquario.imagemAquario!),
                            fit: BoxFit.cover)
                        : null,
                    color: Colors.grey.shade100,
                  ),
                  child: aquario.imagemAquario == null
                      ? const Icon(Icons.image, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              Text(aquario.tamanho,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text('${aquario.capacidade} L',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 4),
              Text('R\$ ${aquario.preco.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Color(0xFF673AB7))),
            ],
          ),
        ),
      ),
    );
  }
}
