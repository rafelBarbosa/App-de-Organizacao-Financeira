import 'package:flutter/material.dart';
import '../database/recorrencia_dao.dart';
import '../database/categoria_dao.dart';

class TelaNovaRecorrencia extends StatefulWidget {
  final Map<String, Object?>? recorrencia;

  const TelaNovaRecorrencia({super.key, this.recorrencia});

  @override
  State<TelaNovaRecorrencia> createState() => _TelaNovaRecorrenciaState();
}

class _TelaNovaRecorrenciaState extends State<TelaNovaRecorrencia> {
  final _dao = RecorrenciaDao();
  final _categoriaDao = CategoriaDao();
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();
  final _intervaloController = TextEditingController(text: '1');
  final _vezesController = TextEditingController(text: '12');

  String _tipo = 'despesa';
  String _frequencia = 'mensal';
  String _limite = 'sem_fim';
  bool _valorEhTotal = false;
  DateTime _dataInicio = DateTime.now();
  DateTime? _dataFim;
  int? _categoriaId;
  List<Map<String, Object?>> _categorias = [];

  @override
  void initState() {
    super.initState();
    final r = widget.recorrencia;
    if (r != null) {
      _nomeController.text = r['nome'] as String;
      final valor = r['valor'] as int;
      _valorController.text = (valor / 100)
          .toStringAsFixed(2)
          .replaceAll('.', ',');
      _tipo = r['tipo'] as String;
      _frequencia = r['frequencia'] as String;
      _intervaloController.text = (r['intervalo'] as int).toString();
      _dataInicio = DateTime.parse(r['data_inicio'] as String);
      _valorEhTotal = r['valor_e_total'] == 1;
      _categoriaId = r['categoria_id'] as int?;

      final total = r['total_ocorrencias'] as int?;
      final fim = r['data_fim'] as String?;
      if (total != null) {
        _limite = 'vezes';
        _vezesController.text = total.toString();
      } else if (fim != null) {
        _limite = 'data';
        _dataFim = DateTime.parse(fim);
      }
    }
    _carregarCategorias();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _valorController.dispose();
    _intervaloController.dispose();
    _vezesController.dispose();
    super.dispose();
  }

  Future<void> _carregarCategorias() async {
    final lista = await _categoriaDao.listarCategorias();
    setState(() {
      _categorias = List<Map<String, Object?>>.from(lista);
    });
  }

  String _reais(int centavos) {
    return (centavos / 100).toStringAsFixed(2).replaceAll('.', ',');
  }

  String _formatar(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/'
        '${data.month.toString().padLeft(2, '0')}/'
        '${data.year}';
  }

  String _rotuloIntervalo() {
    switch (_frequencia) {
      case 'diaria':
        return 'A cada quantos dias?';
      case 'semanal':
        return 'A cada quantas semanas?';
      case 'anual':
        return 'A cada quantos anos?';
      default:
        return 'A cada quantos meses?';
    }
  }

  String? _previaDivisao() {
    if (_limite != 'vezes' || !_valorEhTotal) return null;
    final texto = _valorController.text.trim().replaceAll(',', '.');
    final reais = double.tryParse(texto);
    final vezes = int.tryParse(_vezesController.text.trim()) ?? 0;
    if (reais == null || vezes < 1) return null;

    final total = (reais * 100).round();
    final base = total ~/ vezes;
    final resto = total % vezes;
    if (resto == 0) {
      return '${vezes}x de R\$ ${_reais(base)}';
    }
    return '${vezes - 1}x de R\$ ${_reais(base)} + 1x de R\$ ${_reais(base + resto)}';
  }

  Future<void> _escolherDataInicio() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataInicio,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) {
      setState(() {
        _dataInicio = escolhida;
      });
    }
  }

  Future<void> _escolherDataFim() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _dataFim ?? _dataInicio,
      firstDate: _dataInicio,
      lastDate: DateTime(2100),
    );
    if (escolhida != null) {
      setState(() {
        _dataFim = escolhida;
      });
    }
  }

  void _avisar(String mensagem) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Future<void> _salvar() async {
    final nome = _nomeController.text.trim();
    final textoValor = _valorController.text.trim().replaceAll(',', '.');
    final valorReais = double.tryParse(textoValor);

    if (nome.isEmpty || valorReais == null) {
      _avisar('Preencha o nome e o valor.');
      return;
    }
    if (_limite == 'data' && _dataFim == null) {
      _avisar('Escolha a data de término.');
      return;
    }

    final valorCentavos = (valorReais * 100).round();
    final intervaloBruto = int.tryParse(_intervaloController.text.trim()) ?? 1;
    final intervalo = intervaloBruto < 1 ? 1 : intervaloBruto;

    int? totalOcorrencias;
    String? fim;
    if (_limite == 'vezes') {
      final vezes = int.tryParse(_vezesController.text.trim()) ?? 1;
      totalOcorrencias = vezes < 1 ? 1 : vezes;
    } else if (_limite == 'data') {
      fim = _dataFim!.toIso8601String().substring(0, 10);
    }

    final ehTotal = _limite == 'vezes' && _valorEhTotal;
    final categoria = _tipo == 'despesa' ? _categoriaId : null;

    final r = widget.recorrencia;
    if (r == null) {
      await _dao.criarRecorrencia(
        nome: nome,
        valor: valorCentavos,
        valorEhTotal: ehTotal,
        tipo: _tipo,
        frequencia: _frequencia,
        intervalo: intervalo,
        dataInicio: _dataInicio.toIso8601String().substring(0, 10),
        totalOcorrencias: totalOcorrencias,
        dataFim: fim,
        categoriaId: categoria,
      );
    } else {
      await _dao.atualizarRecorrencia(
        id: r['id'] as int,
        nome: nome,
        valor: valorCentavos,
        valorEhTotal: ehTotal,
        tipo: _tipo,
        frequencia: _frequencia,
        intervalo: intervalo,
        totalOcorrencias: totalOcorrencias,
        dataFim: fim,
        categoriaId: categoria,
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ehEdicao = widget.recorrencia != null;
    final categoriaSelecionada =
        _categorias.any((c) => (c['id'] as int) == _categoriaId)
        ? _categoriaId
        : null;
    final previa = _previaDivisao();

    return Scaffold(
      appBar: AppBar(
        title: Text(ehEdicao ? 'Editar recorrência' : 'Nova recorrência'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_tipo == 'despesa' ? 'Gasto' : 'Recebimento'),
              value: _tipo == 'receita',
              onChanged: (ligado) {
                setState(() {
                  _tipo = ligado ? 'receita' : 'despesa';
                });
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _valorController,
              decoration: const InputDecoration(labelText: 'Valor (R\$)'),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _frequencia,
              decoration: const InputDecoration(labelText: 'Frequência'),
              items: const [
                DropdownMenuItem(value: 'diaria', child: Text('Diária')),
                DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                DropdownMenuItem(value: 'mensal', child: Text('Mensal')),
                DropdownMenuItem(value: 'anual', child: Text('Anual')),
              ],
              onChanged: (valor) {
                if (valor != null) {
                  setState(() {
                    _frequencia = valor;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _intervaloController,
              decoration: InputDecoration(labelText: _rotuloIntervalo()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Primeira ocorrência: ${_formatar(_dataInicio)}'),
                ),
                if (!ehEdicao)
                  TextButton(
                    onPressed: _escolherDataInicio,
                    child: const Text('Escolher'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _limite,
              decoration: const InputDecoration(labelText: 'Até quando?'),
              items: const [
                DropdownMenuItem(value: 'sem_fim', child: Text('Não termina')),
                DropdownMenuItem(
                  value: 'vezes',
                  child: Text('Repete um número de vezes'),
                ),
                DropdownMenuItem(
                  value: 'data',
                  child: Text('Termina numa data'),
                ),
              ],
              onChanged: (valor) {
                if (valor != null) {
                  setState(() {
                    _limite = valor;
                    if (valor != 'vezes') _valorEhTotal = false;
                  });
                }
              },
            ),
            if (_limite == 'vezes') ...[
              const SizedBox(height: 16),
              TextField(
                controller: _vezesController,
                decoration: const InputDecoration(labelText: 'Quantas vezes?'),
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _valorEhTotal
                      ? 'O valor digitado é o total'
                      : 'O valor digitado é de cada parcela',
                ),
                value: _valorEhTotal,
                onChanged: (ligado) {
                  setState(() {
                    _valorEhTotal = ligado;
                  });
                },
              ),
              if (previa != null)
                Text(
                  previa,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
            ],
            if (_limite == 'data') ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dataFim == null
                          ? 'Nenhuma data escolhida'
                          : 'Termina em: ${_formatar(_dataFim!)}',
                    ),
                  ),
                  TextButton(
                    onPressed: _escolherDataFim,
                    child: const Text('Escolher'),
                  ),
                ],
              ),
            ],
            if (_tipo == 'despesa') ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                initialValue: categoriaSelecionada,
                decoration: const InputDecoration(
                  labelText: 'Categoria (opcional)',
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('(Sem categoria)'),
                  ),
                  ..._categorias.map((categoria) {
                    return DropdownMenuItem<int?>(
                      value: categoria['id'] as int,
                      child: Text(categoria['nome'] as String),
                    );
                  }),
                ],
                onChanged: (valor) {
                  setState(() {
                    _categoriaId = valor;
                  });
                },
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
