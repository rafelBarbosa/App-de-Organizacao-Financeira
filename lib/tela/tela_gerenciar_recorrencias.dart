import 'package:flutter/material.dart';
import '../database/recorrencia_dao.dart';
import '../database/calendario_recorrencia.dart';
import 'tela_nova_recorrencia.dart';
import 'tela_historico_recorrencias.dart';

class TelaGerenciarRecorrencias extends StatefulWidget {
  const TelaGerenciarRecorrencias({super.key});

  @override
  State<TelaGerenciarRecorrencias> createState() =>
      _TelaGerenciarRecorrenciasState();
}

class _TelaGerenciarRecorrenciasState extends State<TelaGerenciarRecorrencias> {
  final _dao = RecorrenciaDao();
  List<Map<String, Object?>> _recorrencias = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await _dao.listarRecorrenciasAtivas();
    setState(() {
      _recorrencias = List<Map<String, Object?>>.from(lista);
    });
  }

  String _reais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  String _data(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String _descrever(Map<String, Object?> r) {
    final frequencia = r['frequencia'] as String;
    final intervalo = r['intervalo'] as int;
    final total = r['total_ocorrencias'] as int?;
    final geradas = r['ocorrencias_geradas'] as int;
    final fim = r['data_fim'] as String?;

    String base;
    if (intervalo == 1) {
      switch (frequencia) {
        case 'diaria':
          base = 'Todo dia';
          break;
        case 'semanal':
          base = 'Toda semana';
          break;
        case 'anual':
          base = 'Todo ano';
          break;
        default:
          base = 'Todo mês';
      }
    } else {
      switch (frequencia) {
        case 'diaria':
          base = 'A cada $intervalo dias';
          break;
        case 'semanal':
          base = 'A cada $intervalo semanas';
          break;
        case 'anual':
          base = 'A cada $intervalo anos';
          break;
        default:
          base = 'A cada $intervalo meses';
      }
    }

    if (total != null) return '$base · $geradas/$total';
    if (fim != null) return '$base · até ${_data(DateTime.parse(fim))}';
    return base;
  }

  String _proxima(Map<String, Object?> r) {
    final total = r['total_ocorrencias'] as int?;
    final geradas = r['ocorrencias_geradas'] as int;

    if (total != null && geradas >= total) return 'Concluída';
    if (r['ativo'] != 1) return 'Pausada';

    final data = CalendarioRecorrencia.ocorrencia(
      DateTime.parse(r['data_inicio'] as String),
      r['frequencia'] as String,
      r['intervalo'] as int,
      geradas,
    );

    final fim = r['data_fim'] as String?;
    if (fim != null && data.isAfter(DateTime.parse(fim))) return 'Concluída';

    return 'Próxima: ${_data(data)}';
  }

  Future<void> _abrirFormulario({Map<String, Object?>? recorrencia}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TelaNovaRecorrencia(recorrencia: recorrencia),
      ),
    );
    _carregar();
  }

  Future<void> _excluir(int id, String nome) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir recorrência'),
          content: Text(
            'Remover "$nome"? Os lançamentos já gerados continuam no extrato.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    if (confirmou == true) {
      await _dao.excluirRecorrencia(id);
      _carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recorrências'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Histórico',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TelaHistoricoRecorrencias(),
                ),
              );
              _carregar();
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nova recorrência',
            onPressed: () => _abrirFormulario(),
          ),
        ],
      ),
      body: _recorrencias.isEmpty
          ? const Center(child: Text('Nenhuma recorrência cadastrada.'))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _recorrencias.length,
              itemBuilder: (context, i) {
                final r = _recorrencias[i];
                final id = r['id'] as int;
                final nome = r['nome'] as String;
                final valor = r['valor'] as int;
                final ativo = r['ativo'] == 1;
                final ehReceita = r['tipo'] == 'receita';

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                nome,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${ehReceita ? '+' : '-'} R\$ ${_reais(valor)}',
                              style: TextStyle(
                                color: ehReceita ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _descrever(r),
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                        Text(
                          _proxima(r),
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Switch(
                              value: ativo,
                              onChanged: (ligado) async {
                                await _dao.alternarAtividadeRecorrencia(
                                  id: id,
                                  ativo: ligado,
                                );
                                _carregar();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              tooltip: 'Editar',
                              onPressed: () => _abrirFormulario(recorrencia: r),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Excluir',
                              onPressed: () => _excluir(id, nome),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
