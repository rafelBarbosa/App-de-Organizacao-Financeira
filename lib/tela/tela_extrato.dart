import 'package:flutter/material.dart';
import '../database/transacao_dao.dart';
import 'tela_novo_gasto.dart';
import 'tela_novo_recebimento.dart';

class TelaExtrato extends StatefulWidget{     //Carrega a tela de extrato/principal
  const TelaExtrato({super.key});

  @override
  State<TelaExtrato> createState() => _TelaExtratoState();
}

class _TelaExtratoState extends State<TelaExtrato> {      //Classe responsavel por atualização da tela e ---------
  final _dao = TransacaoDao();
  List<Map<String, Object?>> _transacoes = [];

  @override
  void initState(){
    super.initState();
    _carregarTransacoes();
  }  
  
  Future<void> _carregarTransacoes() async {    // Função: puxa os dados da tabela transação no BD e atualiza a lista transacoes
    final lista = await _dao.listarTransacoes();
    setState(() {
      _transacoes = List<Map<String, Object?>>.from(lista);
    });
  }

  String _formatarReais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  Future<void> _abrirEdicao(Map<String, Object?> transacao) async { 
    final tipo = transacao['tipo'] as String;
    if (tipo == 'receita') {
      await Navigator.push(
       context,
        MaterialPageRoute(builder: (context) => TelaNovoRecebimento(recebimento: transacao)),
      );
    } else {
      await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TelaNovoGastos(gasto: transacao)),
      );
    }
    _carregarTransacoes();
  }

  Future<bool> _confirmarExclusao(String nome) async {

    final confirmou = await showDialog<bool>(
      context: context, 
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir gasto'),
          content: Text('Remover "$nome"?'),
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
      }
    );
    return confirmou ?? false;
  }

  @override
  Widget build(BuildContext context) {

    int entrouCentavos = 0;
    int saiuCentavos = 0;
    
    for (final transacao in _transacoes) {
      final tipo = transacao['tipo'] as String;
      final valor = transacao['valor'] as int;
      if (tipo == 'receita') {
        entrouCentavos += valor;
      } else {
        saiuCentavos += valor;
      }
    }
    final saldoCentavos = entrouCentavos - saiuCentavos;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Extrato'),
      ),
        body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.teal.shade50,
            child: Column(
              children: [
                Text(
                  'Saldo: R\$ ${_formatarReais(saldoCentavos)}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('Entrou: R\$ ${_formatarReais(entrouCentavos)}',
                      style: const TextStyle(color: Colors.green,),
                    ),
                    Text('Saiu: R\$ ${_formatarReais(saiuCentavos)}',
                      style: const TextStyle(color: Colors.red,),
                    ),
                  ]
                )
              ]
            )
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _transacoes.length,
              itemBuilder: (context, i) {
                final transacao = _transacoes[i];
                final id = transacao['id'] as int;
                final nome = transacao['nome'] as String;
                final valor = transacao['valor'] as int;
                final data = transacao['data'] as String;
                final tipo = transacao['tipo'] as String;
                final receita = tipo == 'receita';
                final cor = receita ? Colors.green : Colors.red;
                final sinal = receita ? '+' : '-';
                return Dismissible(
                  key: ValueKey(id),
                  direction: DismissDirection.endToStart,
                  confirmDismiss: (direction) => _confirmarExclusao(nome),
                  onDismissed: (direction) async {
                    setState(() {
                      _transacoes.removeWhere((t) => t['id'] == id);
                    });
                    await _dao.excluirGastos(id);
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ), 
                  child: ListTile(
                    title: Text(nome),
                    subtitle: Text(data),
                    trailing: Text(
                      '$sinal R\$ ${_formatarReais(valor)}',
                      style: TextStyle(color: cor, fontWeight: FontWeight.bold),
                    ),
                    onTap: () => _abrirEdicao(transacao),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

