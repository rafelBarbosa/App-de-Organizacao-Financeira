import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/transacao_dao.dart';

class GraficoPrioridades extends StatefulWidget {
  const GraficoPrioridades({super.key});

  @override
  State<GraficoPrioridades> createState() => _GraficoPrioridadesState();
}

class _GraficoPrioridadesState extends State<GraficoPrioridades> {
  final _dao = TransacaoDao();
  List<Map<String, Object?>> _totais = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await _dao.totalPorPrioridade();
    setState(() {
      _totais = List<Map<String, Object?>>.from(lista);
    });
  }

  String _formatarReais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  String _nomePrioridade(int? p) {
    switch (p) {
      case 1:
        return 'Essencial';
      case 2:
        return 'Importante';
      case 3:
        return 'Interessante';
      case 4:
        return 'Opcional';
      case 5:
        return 'Dispensável';
      default:
        return 'Sem prioridade';
    }
  }

  Color _corPrioridade(int? p) {
    switch (p) {
      case 1:
        return Color.fromARGB(255, 1, 187, 194);
      case 2:
        return Colors.green;
      case 3:
        return Color.fromARGB(255, 255, 242, 55);
      case 4:
        return Colors.orange;
      case 5:
        return Color.fromARGB(255, 177, 27, 27);
      default:
        return Colors.blueGrey;
    }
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
          final prioridade = item['prioridade'] as int?;
          final total = item['total'] as int;
          final porcentagem = totalGeral == 0
              ? 0.0
              : (total / totalGeral * 100);
          return PieChartSectionData(
            value: total.toDouble(),
            title: '${porcentagem.toStringAsFixed(0)}%',
            color: _corPrioridade(prioridade),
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
        final prioridade = item['prioridade'] as int?;
        final total = item['total'] as int;
        return ListTile(
          leading: Container(
            width: 16,
            height: 16,
            color: _corPrioridade(prioridade),
          ),
          title: Text(_nomePrioridade(prioridade)),
          trailing: Text('R\$ ${_formatarReais(total)}'),
          onTap: () => _abrirDetalhePrioridade(prioridade),
        );
      },
    );
  }

  void _abrirDetalhe() {
    final totalGeral = _totais.fold<int>(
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
                  'Prioridades mais caras',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 240,
                  child: _construirPizza(_totais, totalGeral, 90),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: _construirLegenda(_totais),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _abrirDetalhePrioridade(int? prioridade) async {
    final categorias = await _dao.categoriasPrioridade(prioridade);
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
                  _nomePrioridade(prioridade),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: categorias.length,
                    itemBuilder: (context, i) {
                      final item = categorias[i];
                      final nome =
                          (item['categoria'] as String?) ?? 'Sem categoria';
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

  @override
  Widget build(BuildContext context) {
    if (_totais.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Nenhum gasto registrado ainda.'),
      );
    }

    final totalGeral = _totais.fold<int>(
      0,
      (soma, item) => soma + (item['total'] as int),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Prioridades mais caras',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: _abrirDetalhe,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            height: 200,
            child: _construirPizza(_totais, totalGeral, 70),
          ),
        ),
      ],
    );
  }
}
