import 'package:flutter/material.dart';
import '../database/transacao_dao.dart';
import '../database/categoria_dao.dart';

class TelaNovoGastos extends StatefulWidget{

  final Map<String, Object?>? gasto;

  const TelaNovoGastos({super.key, this.gasto});

  @override
  State<TelaNovoGastos> createState() => _TelaNovoGastosState();
}

class _TelaNovoGastosState extends State<TelaNovoGastos> {
  final _dao = TransacaoDao();
  final _categoriaDao = CategoriaDao();
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();
  DateTime _dataSelecionada = DateTime.now();

  List<Map<String, Object?>> _categorias = [];
  int? _categoriaId;

  @override
  void initState() {                          //atualiza a tela,
    super.initState();
    final gasto = widget.gasto;
    if(gasto != null) {                      //controla se os controllers vão reiniciar ou usar algo antigo
      _nomeController.text = gasto['nome'] as String;
      final valor = gasto['valor'] as int;
      _valorController.text = (valor / 100).toStringAsFixed(2).replaceAll('.', ',');
      _dataSelecionada = DateTime.parse(gasto['data'] as String);
      _categoriaId = gasto['categoria_id'] as int?;
    }
    _carregarCategorias();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _carregarCategorias() async {
    final lista = await _categoriaDao.listarCategorias();
    setState(() {
          _categorias = List<Map<String, Object?>>.from(lista);
    });
  }
  
  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context, 
      initialDate: _dataSelecionada,
      firstDate: DateTime(2000), 
      lastDate: DateTime(2100),
    );
    if(escolhida != null){
      setState((){
        _dataSelecionada = escolhida;
      });
    }
  }

  Future<void> _criarCategoria() async {

    String nomeDigitado = '';
    int? prioridadeSelecionada;

    final criou = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setEstadoDialogo) {
            return AlertDialog(
              title: const Text('Nova categoria'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Nome'),
                    autofocus: true,
                    onChanged: (texto) => nomeDigitado = texto,
                  ),
                  const SizedBox(height: 16),
                  DropdownButton<int?>(
                    value: prioridadeSelecionada,
                    isExpanded: true,
                    hint: const Text('Prioridade (opcional)'),
                    items: [
                      DropdownMenuItem<int?>(value: null, child: const Text('Sem prioridade')),
                      DropdownMenuItem<int?>(value: 1, child: const Text('[1]-Essencial')),
                      DropdownMenuItem<int?>(value: 2, child: const Text('[2]-Importante')),
                      DropdownMenuItem<int?>(value: 3, child: const Text('[3]-Interessante')),
                      DropdownMenuItem<int?>(value: 4, child: const Text('[4]-Opcional')),
                      DropdownMenuItem<int?>(value: 5, child: const Text('[5]-Dispensável')),
                    ],
                    onChanged: (valor) {
                      setEstadoDialogo(() {
                        prioridadeSelecionada = valor;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Criar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (criou == true) {
      final nome = nomeDigitado.trim();
      if (nome.isNotEmpty) {
        final novoId = await _categoriaDao.criarCategoria(nome: nome, prioridade: prioridadeSelecionada);
        await _carregarCategorias();
        setState(() {
          _categoriaId = novoId;
        });
      }
    }
  }

  Future<void> _salvar() async {

      final nome = _nomeController.text.trim();
      final textoValor = _valorController.text.trim().replaceAll(',', '.');   //criação das variaveis de controle
      final valorReais = double.tryParse(textoValor);

      if (nome.isEmpty || valorReais == null){
        return;
      }

      final valorCentavos = (valorReais * 100).round();
      final data = _dataSelecionada.toIso8601String().substring(0, 10);

      final gasto = widget.gasto;
      if(gasto == null){
        await _dao.criarGasto(nome: nome, valor: valorCentavos, data: data, categoriaId: _categoriaId);
      } else {
        await _dao.atualizarGasto(id: gasto['id'] as int, nome: nome, valor: valorCentavos, data: data, categoriaId: _categoriaId);
      }

      if(mounted){       // se tá vivo fechar pop-up de calendário
        Navigator.pop(context);
      }
  }

  @override
  Widget build(BuildContext context) {
    final dataFormatada =
        '${_dataSelecionada.day.toString().padLeft(2, '0')}/'
        '${_dataSelecionada.month.toString().padLeft(2, '0')}/'
        '${_dataSelecionada.year}';

    int? categoriaSelecionada;
    if (_categorias.any((c) => (c['id'] as int) == _categoriaId)) {
      categoriaSelecionada = _categoriaId;
    } else {
      categoriaSelecionada = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.gasto != null ? 'Editar gasto' : 'Novo gasto'),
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
            DropdownButtonFormField<int?>(
              initialValue: categoriaSelecionada,
              decoration: const InputDecoration(labelText: 'Categoria (opcional)'),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('(Sem categoria)'),
                ),
                ..._categorias.map((categoria) {
                  final id = categoria['id'] as int;
                  final nome = categoria['nome'] as String;
                  return DropdownMenuItem<int?>(
                    value: id,
                    child: Text(nome),
                  );
                }),
              ],
              onChanged: (valor) {
                setState(() {
                  _categoriaId = valor;
                });
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _criarCategoria,
                icon: const Icon(Icons.add),
                label: const Text('Nova categoria'),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}