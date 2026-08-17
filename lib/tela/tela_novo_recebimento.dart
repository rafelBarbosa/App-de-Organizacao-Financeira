import 'package:flutter/material.dart';
import '../database/transacao_dao.dart';

class TelaNovoRecebimento extends StatefulWidget {
  final Map<String, Object?>? recebimento;

  const TelaNovoRecebimento({super.key, this.recebimento});

  @override
  State<TelaNovoRecebimento> createState() => _TelaNovoRecebimentoState();
}

class _TelaNovoRecebimentoState extends State<TelaNovoRecebimento> {

  final _dao = TransacaoDao();
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();
  DateTime _dataSelecionada = DateTime.now();
  
  @override
  void initState() {                          //atualiza a tela,
    super.initState();
    final recebimento = widget.recebimento;
    if(recebimento != null) {                      //controla se os controllers vão reiniciar ou usar algo antigo
      _nomeController.text = recebimento['nome'] as String;
      final valor = recebimento['valor'] as int;
      _valorController.text = (valor / 100).toStringAsFixed(2).replaceAll('.', ',');
      _dataSelecionada = DateTime.parse(recebimento['data'] as String);
    }
  }

  @override
    void dispose() {
      _nomeController.dispose();
      _valorController.dispose();
      super.dispose();
    }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context, 
      initialDate: _dataSelecionada,
      firstDate: DateTime(2000), 
      lastDate: DateTime(2100),
    );
    if(escolhida != null){
      setState(() {
        _dataSelecionada = escolhida;
      });
    }
  }

  Future<void> _salvar() async {
    final nome = _nomeController.text.trim();
    final textoValor = _valorController.text.trim().replaceAll(',', '.');
    final valorReais = double.tryParse(textoValor);

    if(nome.isEmpty || valorReais == null){
      return;
    }

    final valorCentavos = (valorReais * 100).round();
    final data = _dataSelecionada.toIso8601String().substring(0, 10);

    final recebimento = widget.recebimento;
      if(recebimento == null){
        await _dao.criarReceita(nome: nome, valor: valorCentavos, data: data);
      } else {
        await _dao.atualizarReceita(id: recebimento['id'] as int, nome: nome, valor: valorCentavos, data: data);
      }

    if(mounted){
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataFormatada =
        '${_dataSelecionada.day.toString().padLeft(2, '0')}/'
        '${_dataSelecionada.month.toString().padLeft(2, '0')}/'
        '${_dataSelecionada.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recebimento != null ? 'Editar Receita' : 'Novo Receita'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _valorController,
              decoration: const InputDecoration(labelText: 'Valor (R\$)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Data: $dataFormatada')),
                TextButton(onPressed: _escolherData, child: const Text('Escolher')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _salvar,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}





