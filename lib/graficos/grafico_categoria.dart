import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/transacao_dao.dart';

class GraficoCategoria extends StatefulWidget {
  const GraficoCategoria({super.key});

  @override
  State<GraficoCategoria> createState() => _GraficoCategoriaState();
}

class _GraficoCategoriaState extends State<GraficoCategoria> {
  final _dao = TransacaoDao();
  List<Map<String, Object?>> _totais = [];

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
    final lista = await _dao.totalPorCategoria();
    setState(() {
      _totais = List<Map<String, Object?>>.from(lista);
    });
  }

  String _formatarReais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  List<Map<String, Object?>> _prepararDados() {
    const maximo = 9;

    if (_totais.length <= maximo) {
      return _totais;
    }

    final principais = _totais.sublist(0, maximo);

    final resto = _totais.sublist(maximo);

    final totalResto = resto.fold<int>(
      0,
      (soma, item) => soma + (item['total'] as int),
    );

    return [
      ...principais,
      {'categoria': 'Outros', 'total': totalResto},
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
          final total = item['total'] as int;
          final porcentagem = totalGeral == 0
              ? 0.0
              : (total / totalGeral * 100);
          return PieChartSectionData(
            value: total.toDouble(),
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
        final nome = (item['categoria'] as String?) ?? 'Sem categoria';
        final total = item['total'] as int;
        final ehOutros = nome == 'Outros';
        return ListTile(
          leading: Container(
            width: 16,
            height: 16,
            color: _cores[i % _cores.length],
          ),
          title: Text(nome),
          trailing: Text('R\$ ${_formatarReais(total)}'),
          onTap: () {
            if (ehOutros) {
              _abrirDetalheOutros();
            } else {
              _abrirDetalheCategoria(item['id'] as int?, nome);
            }
          },
        );
      },
    );
  }

  void _abrirDetalheCategoria(int? categoriaId, String nomeCategoria) async {
    final gastos = await _dao.transacoesPorCategoria(categoriaId);
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  nomeCategoria,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: gastos.length,
                    itemBuilder: (context, i) {
                      final gasto = gastos[i];
                      final nome = gasto['nome'] as String;
                      final valor = gasto['valor'] as int;
                      final data = gasto['data'] as String;
                      return ListTile(
                        title: Text(nome),
                        subtitle: Text(data),
                        trailing: Text('R\$ ${_formatarReais(valor)}'),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _abrirDetalheOutros() async {
    final categorias = await _dao.categoriasOutros();
    if (!mounted) return;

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
                  'Outros',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: categorias.length,
                    itemBuilder: (context, i) {
                      final item = categorias[i];
                      final nome =
                          (item['categoria'] as String?) ?? 'Sem categorias';
                      final total = item['total'] as int;
                      return ListTile(
                        title: Text(nome),
                        trailing: Text('R\$ ${_formatarReais(total)}'),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _abrirDetalhe() {
    final dados = _prepararDados();
    final totalGeral = dados.fold<int>(
      0,
      (soma, item) => soma + (item['total'] as int),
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
                  'Categorias mais caras',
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
    if (_totais.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Nenhum gasto registrado ainda'),
      );
    }

    final dados = _prepararDados();
    final totalGeral = dados.fold<int>(
      0,
      (soma, item) => soma + (item['total'] as int),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Categorias mais caras',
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
