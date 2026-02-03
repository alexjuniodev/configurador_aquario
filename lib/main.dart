import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:typed_data'; // ESSENCIAL para Uint8List
import 'dart:js_interop'; // ESSENCIAL para converter dados para o Navegador (.toJS)
import 'package:web/web.dart' as web_dom;

void main() => runApp(const AppAquario());

class AppAquario extends StatelessWidget {
  const AppAquario({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Configurador de Aquários Pro',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        cardTheme: const CardTheme(elevation: 4),
      ),
      home: const CalculadoraMovel(),
    );
  }
}

class CalculadoraMovel extends StatefulWidget {
  const CalculadoraMovel({super.key});

  @override
  State<CalculadoraMovel> createState() => _CalculadoraMovelState();
}

class _CalculadoraMovelState extends State<CalculadoraMovel> {
  double comprimento = 1000;
  double largura = 400;
  int qtdPortas = 3;
  int espessuraMDF = 15;
  bool portinhaMenor = true;
  bool temTampa = true;
  bool temPrateleira = true;

  List<Map<String, dynamic>> gerarPecas() {
    List<Map<String, dynamic>> pecas = [];

    double ajusteComp = espessuraMDF == 18 ? 6.0 : 0.0;
    double ajusteRodapeEPrateleira = espessuraMDF == 18 ? -6.0 : 0.0;
    double ajusteLarguraExt = espessuraMDF == 18 ? 3.0 : 0.0;
    String nomeMDF = "MDF - $espessuraMDF mm.Branco";

    void addP(String nome, double c, double l, int q, List<String> b,
        {String? m}) {
      if (q <= 0) return;
      pecas.add({
        "nome": nome,
        "mdf": m ?? nomeMDF,
        "comp": c.toStringAsFixed(1),
        "larg": l.toStringAsFixed(1),
        "qtd": q,
        "fc1": b[0],
        "fc2": b[1],
        "fl1": b[2],
        "fl2": b[3]
      });
    }

    if (temTampa) {
      addP("Trava tampa", largura - 30, 120, 1, ["0.4", "0.4", "0.4", "0"]);
      addP("Tampa Lateral", largura + 7, 120, 2, ["0.4", "0.4", "0.4", "0.4"]);
      addP("Tampa Superior A", comprimento + 35 + ajusteComp, 120, 1,
          ["0.4", "0.4", "0.4", "0.4"]);
      addP("Tampa Superior B", comprimento + 35 + ajusteComp, 135, 1,
          ["0.4", "0.4", "0.4", "0.4"]);
      addP("Tampa Superior C", comprimento + 35 + ajusteComp,
          (largura - 115).clamp(0, 600), 1, ["0.4", "0.4", "0.4", "0.4"]);
    }

    int qtdReforco = comprimento >= 1000 ? (comprimento - 500) ~/ 500 : 0;
    addP("Rodapé Interno", comprimento - 26 + ajusteRodapeEPrateleira, 100, 1,
        ["0.4", "0", "0", "0"]);
    addP("Rodapé Lateral", largura - 25 + ajusteRodapeEPrateleira, 100, 2,
        ["0.4", "0", "0", "0"]);
    addP("Rodapé Externo", comprimento + 5, 100, 2, ["0.4", "0", "0", "0"]);
    addP("Rodapé Reforço Sump", largura - 40, 100, qtdReforco,
        ["0.4", "0", "0", "0"]);

    if (temPrateleira) {
      double cP = 0, lP = 0;
      bool usarPortinha = portinhaMenor && qtdPortas == 3;
      if (usarPortinha) {
        cP = 230;
        lP = 330;
      } else if (qtdPortas <= 2) {
        cP = comprimento - 25;
        lP = largura - 70;
      } else if (qtdPortas == 3) {
        cP = (comprimento - 55) / 3;
        lP = largura - 70;
      }

      if (cP > 0) {
        addP("Prateleira", cP + ajusteRodapeEPrateleira, lP, 1,
            ["0.4", "0", "0", "0"]);
      }
    }

    addP("Coluna Interna", 735, largura + 2, (qtdPortas >= 3 ? 3 : 2),
        ["0.4", "0", "0", "0"]);
    addP("Lateral Externa", 890, largura + 20 + ajusteLarguraExt, 2,
        ["0.4", "0.4", "0.4", "0.4"]);
    addP("Base Superior", comprimento + 5, largura + 2, 1,
        ["0.4", "0", "0", "0"]);
    addP("Base Inferior", comprimento + 5, largura + 20 + ajusteLarguraExt, 1,
        ["0.4", "0.4", "0", "0"]);
    addP("Trava Estrutural", comprimento - 25 - ajusteComp, 140, 1,
        ["0.4", "0", "0", "0"]);
    addP("Testeira", 120, comprimento + 6, 1, ["0", "0", "0.4", "0.4"]);
    addP("Fundo (3mm)", comprimento + 25, 850, 1, ["0", "0", "0", "0"],
        m: "MDF - 3 mm.Branco");

    bool usarPortinha = portinhaMenor && qtdPortas == 3;
    if (usarPortinha) {
      addP("Porta Cava (Menor)", 620, 248, 1, ["0.4", "0.4", "0.4", "0.4"]);
      double lp =
          (comprimento + 5 - 248 - (qtdPortas + 1) * 4) / (qtdPortas - 1);
      addP("Porta Cava (Principal)", 620, lp.ceilToDouble(), qtdPortas - 1,
          ["0.4", "0.4", "0.4", "0.4"]);
    } else {
      double lp = (qtdPortas == 1)
          ? comprimento - 1
          : (qtdPortas == 2)
              ? (comprimento - 4) / 2
              : (comprimento + 5 - (qtdPortas + 1) * 4) / qtdPortas;
      addP("Porta Cava", 620, lp.ceilToDouble(), qtdPortas,
          ["0.4", "0.4", "0.4", "0.4"]);
    }

    return pecas;
  }

  void exportarCSV() {
    List<Map<String, dynamic>> dados = gerarPecas();
    String csv = "";

    for (var p in dados) {
      csv +=
          "${p['nome']};${p['mdf']};${p['comp']};${p['larg']};${p['qtd']};${p['fc1']};${p['fc2']};${p['fl1']};${p['fl2']}\n";
    }

    // 1. Mostra no console (Útil para o DartPad caso o download falhe)
    print("--- CONTEÚDO DO CSV ---");
    print(csv);

    // 2. Lógica de Download para o Navegador (VS Code / GitHub Pages)
    try {
      final bytes = utf8.encode(csv);
      final uint8List = Uint8List.fromList(bytes);

      // Converte para o formato que o Navegador entende (Interop JS)
      final blobPart = uint8List.toJS;
      final blob = web_dom.Blob([blobPart].toJS);
      final url = web_dom.URL.createObjectURL(blob);

      final anchor =
          web_dom.document.createElement('a') as web_dom.HTMLAnchorElement;
      anchor.href = url;
      anchor.download =
          "Projeto_Aquario_${comprimento.toInt()}x${largura.toInt()}_MDF${espessuraMDF}.csv";
      anchor.click();

      web_dom.URL.revokeObjectURL(url);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Download do CSV iniciado!")),
      );
    } catch (e) {
      print("Erro ao tentar baixar o arquivo: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    var pecas = gerarPecas();
    bool portinhaHabilitada = qtdPortas == 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aquário Pro 2026"),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Baixar CSV',
            onPressed: exportarCSV,
          )
        ],
      ),
      body: Column(
        children: [
          _buildControlPanel(portinhaHabilitada),
          Expanded(
            child: ListView.builder(
              itemCount: pecas.length,
              itemBuilder: (context, i) {
                return ListTile(
                  leading:
                      CircleAvatar(child: Text(pecas[i]['qtd'].toString())),
                  title: Text(pecas[i]['nome'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      "${pecas[i]['comp']} x ${pecas[i]['larg']} mm | ${pecas[i]['mdf']}"),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlPanel(bool portinhaHabilitada) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                        labelText: "Comprimento (mm)",
                        border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() =>
                        comprimento = (double.tryParse(v) ?? 0).clamp(0, 1500)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                        labelText: "Largura (mm)",
                        border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() =>
                        largura = (double.tryParse(v) ?? 0).clamp(0, 600)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("MDF:"),
                DropdownButton<int>(
                  value: espessuraMDF,
                  items: [15, 18]
                      .map((e) =>
                          DropdownMenuItem(value: e, child: Text("${e}mm")))
                      .toList(),
                  onChanged: (v) => setState(() => espessuraMDF = v!),
                ),
                const Text("Portas:"),
                DropdownButton<int>(
                  value: qtdPortas,
                  items: [1, 2, 3]
                      .map((e) => DropdownMenuItem(value: e, child: Text("$e")))
                      .toList(),
                  onChanged: (v) {
                    setState(() {
                      qtdPortas = v!;
                      if (qtdPortas < 3) portinhaMenor = false;
                    });
                  },
                ),
                const Text("Tampa:"),
                Switch(
                    value: temTampa,
                    onChanged: (v) => setState(() => temTampa = v)),
                const Text("Prat:"),
                Switch(
                    value: temPrateleira,
                    onChanged: (v) => setState(() => temPrateleira = v)),
              ],
            ),
            CheckboxListTile(
              title: Text("Portinha Menor (248mm)?",
                  style: TextStyle(
                      color: portinhaHabilitada ? Colors.black : Colors.grey)),
              value: portinhaMenor && portinhaHabilitada,
              onChanged: portinhaHabilitada
                  ? (v) => setState(() => portinhaMenor = v!)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
