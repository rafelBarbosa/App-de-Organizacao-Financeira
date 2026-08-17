import 'package:flutter/material.dart';
import '../database/recorrencia_dao.dart';
import 'tela_nova_recorrencia.dart';

class TelaHistoricoRecorrencias extends StatefulWidget {
  const TelaHistoricoRecorrencias({super.key});

  @override
  State<TelaHistoricoRecorrencias> createState() =>
      _TelaHistoricoRecorrenciasState();
}

class _TelaHistoricoRecorrenciasState extends State<TelaHistoricoRecorrencias> {
  final _dao = RecorrenciaDao();
  List<Map<String, Object?>> _inativas = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final lista = await _dao.listarRecorrenciasInativas();
    setState(() {
      _inativas = List<Map<String, Object?>>.from(lista);
    });
  }

  String _reais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  Future<void> _excluir(int id, String nome) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir recorrência'),
          content: Text(
            'Remover "$nome" de vez? Os lançamentos já gerados continuam no extrato.',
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
      appBar: AppBar(title: const Text('Recorrências pausadas')),
      body: _inativas.isEmpty
          ? const Center(child: Text('Nenhuma recorrência pausada.'))
          : ListView.builder(
              itemCount: _inativas.length,
              itemBuilder: (context, i) {
                final r = _inativas[i];
                final id = r['id'] as int;
                final nome = r['nome'] as String;
                final valor = r['valor'] as int;
                final ehReceita = r['tipo'] == 'receita';
                final geradas = r['ocorrencias_geradas'] as int;

                return ListTile(
                  title: Text(nome),
                  subtitle: Text(
                    '${ehReceita ? '+' : '-'} R\$ ${_reais(valor)} · '
                    '$geradas lançamento${geradas == 1 ? '' : 's'} gerado${geradas == 1 ? '' : 's'}',
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            TelaNovaRecorrencia(recorrencia: r),
                      ),
                    );
                    _carregar();
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: false,
                        onChanged: (ligado) async {
                          await _dao.alternarAtividadeRecorrencia(
                            id: id,
                            ativo: ligado,
                          );
                          _carregar();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Excluir',
                        onPressed: () => _excluir(id, nome),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
