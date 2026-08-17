import 'package:flutter/material.dart';
import '../graficos/grafico_categoria.dart';
import '../graficos/grafico_itens.dart';
import '../graficos/grafico_prioridades.dart';

class TelaAnalise extends StatelessWidget {
  const TelaAnalise({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Análise')),
      body: ListView(
        children: const [
          SizedBox(height: 16),
          GraficoItens(),
          SizedBox(height: 64),
          GraficoCategoria(),
          SizedBox(height: 64),
          GraficoPrioridades(),
          SizedBox(height: 64),
        ],
      ),
    );
  }
}
