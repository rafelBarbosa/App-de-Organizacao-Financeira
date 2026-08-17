import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/transacao_dao.dart';

class GraficoItens extends StatefulWidget {
  const GraficoItens({super.key});

  @override
  State<GraficoItens> createState() => _GraficoItensState();
}

class _GraficoItensState extends State<GraficoItens> {
  final _dao = TransacaoDao();
  List<Map<String, Object?>> _gastos = [];

  final List<Color> _cores = [
    Colors.teal,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.green,
    Color.fromARGB(255, 252, 115, 160),
    Colors.amber,
    Colors.indigo,
    Color.fromARGB(255, 128, 26, 26),
  ];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await _dao.maioresGastos();
    setState(() {
      _gastos = List<Map<String, Object?>>.from(lista);
    });
  }

  String _formatarReais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  List<Map<String, Object?>> _prepararDados() {
    const maximo = 9;

    if (_gastos.length <= maximo) {
      return _gastos;
    }

    final principais = _gastos.sublist(0, maximo);

    final resto = _gastos.sublist(maximo);

    final totalResto = resto.fold<int>(
      0,
      (soma, item) => soma + (item['valor'] as int),
    );

    return [
      ...principais,
      {'nome': 'Outros', 'valor': totalResto},
    ];
  }

  Widget _construirPizza(
    List<Map<String, Object?>> dados,
    int totalGeral,
    double raio,
  ) {
    return PieChart(
      PieChartData(
        startDegreeOffset: -90,
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: List.generate(dados.length, (i) {
          final item = dados[i];
          final valor = item['valor'] as int;
          final porcentagem = totalGeral == 0
              ? 0.0
              : (valor / totalGeral * 100);
          return PieChartSectionData(
            value: valor.toDouble(),
            title: '${porcentagem.toStringAsFixed(0)}%',
            color: _cores[i % _cores.length],
            radius: raio,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          );
        }),
      ),
    );
  }

  Widget _construirLegenda(List<Map<String, Object?>> dados) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dados.length,
      itemBuilder: (context, i) {
        final item = dados[i];
        final nome = item['nome'] as String;
        final valor = item['valor'] as int;
        return ListTile(
          leading: Container(
            width: 16,
            height: 16,
            color: _cores[i % _cores.length],
          ),
          title: Text(nome),
          trailing: Text('R\$ ${_formatarReais(valor)}'),
        );
      },
    );
  }

  void _abrirDetalhe() {
    final dados = _prepararDados();
    final totalGeral = dados.fold<int>(
      0,
      (soma, item) => soma + (item['valor'] as int),
    );

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Itens mais caros',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 240,
                  child: _construirPizza(dados, totalGeral, 90),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(child: _construirLegenda(dados)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_gastos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Nenhum gasto registrado ainda'),
      );
    }

    final dados = _prepararDados();

    final totalGeral = dados.fold<int>(
      0,
      (soma, item) => soma + (item['valor'] as int),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Itens mais caros',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _abrirDetalhe,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            height: 200,
            child: _construirPizza(dados, totalGeral, 70),
          ),
        ),
      ],
    );
  }
}
