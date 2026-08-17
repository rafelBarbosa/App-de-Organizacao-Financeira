import 'package:flutter/material.dart';
import '../database/categoria_dao.dart';

class TelaGerenciarCategorias extends StatefulWidget {
  const TelaGerenciarCategorias({super.key});

  @override
  State<TelaGerenciarCategorias> createState() => _TelaGerenciarCategoriasState();
}

class _TelaGerenciarCategoriasState extends State<TelaGerenciarCategorias> {
  final _dao = CategoriaDao();
  List<Map<String, Object?>> _categorias = [];
  final Set<int> _selecionadas = {};

  @override
  void initState(){
    super.initState();
    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    final lista = await _dao.listarCategorias();
    setState(() {
      _categorias = List<Map<String, Object?>>.from(lista);
    });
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

  Future<bool> _confirmarExclusao(String nome) async {
    final confirmou = await showDialog<bool>(
      context: context, 
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir categoria'),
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

  Future<void> _editarCategoria(Map<String,Object?> categoria) async {
    final id = categoria['id'] as int;
    final nomeAtual = categoria['nome'] as String;
    final prioridadeAtual = categoria['prioridade'] as int?;

    String nomeEditado = nomeAtual;
    int? prioridadeEditada = prioridadeAtual;

    final editou = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setEstadoDialogo) {
            return AlertDialog(
              title: const Text('Editar categoria'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Nome'),
                    initialValue: nomeEditado,
                    onChanged: (texto) => nomeEditado = texto,
                  ),
                  const SizedBox(height: 16),
                  DropdownButton<int?>(
                    value: prioridadeEditada,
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
                        prioridadeEditada = valor;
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
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
  
    if (editou == true) {
      final nome = nomeEditado.trim();
      if (nome.isNotEmpty) {
        await _dao.atualizarCategoria(
          id: id,
          nome: nome,
          prioridade: prioridadeEditada,
        );
        await _carregarCategorias();
      }
    }
  }

  Future<void> _fundirCategorias()  async{
    String nomeDigitado = '';
    int? prioridadeSelecionada;
    
    final confirmou = await showDialog<bool>(
      context:context,
      builder: (context) {
        return StatefulBuilder(
          builder:(context, setEstadoDialogo) {
            return AlertDialog(
              title: const Text('Fundir categorias'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${_selecionadas.length} categorias serao unidas em um só.'),
                  const SizedBox(height: 16),
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Nome da nova categoria'),
                    onChanged: (texto) => nomeDigitado = texto,
                  ),
                  const SizedBox(height: 16),
                  DropdownButton<int?>(
                    value: prioridadeSelecionada,
                    isExpanded: true,
                    hint: const Text('Prioridade (opcional)'),
                    items: const [
                      DropdownMenuItem<int?>(value: null, child: Text('Sem prioridade')),
                      DropdownMenuItem<int?>(value: 1, child: Text('[1]-Essencial')),
                      DropdownMenuItem<int?>(value: 2, child: Text('[2]-Importante')),
                      DropdownMenuItem<int?>(value: 3, child: Text('[3]-Interessante')),
                      DropdownMenuItem<int?>(value: 4, child: Text('[4]-Opcional')),
                      DropdownMenuItem<int?>(value: 5, child: Text('[5]-Dispensável')),
                    ],
                    onChanged:(valor) {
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
                  child: const Text('Fundir'),
                ),
              ],
            );
          }
        );
      }
    );

    if (confirmou == true) {
      final nomeCat = nomeDigitado.trim();
      if (nomeCat.isNotEmpty){
        await _dao.fundirCategorias(  
          ids: _selecionadas.toList(),
          novoNome: nomeCat,
          prioridade: prioridadeSelecionada,
        );
        setState(() {
          _selecionadas.clear();
        });
        await _carregarCategorias();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar categorias')),
      body: ListView.builder(
        itemCount: _categorias.length,
        itemBuilder: (context, i) {
          final categoria = _categorias[i];
          final id = categoria['id'] as int;
          final nome = categoria['nome'] as String;
          final prioridade = categoria['prioridade'] as int?;
          return Dismissible(
            key: ValueKey(id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (direction) => _confirmarExclusao(nome),
            onDismissed: (direction) async {
              setState(() {
                _categorias.removeWhere((c) => c['id'] == id);
              });
              await _dao.excluirCategoria(id);
            },
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: ListTile(
              leading: Checkbox(
                value: _selecionadas.contains(id),
                onChanged: (selecionado) {
                  setState(() {
                    if (selecionado == true) {
                      _selecionadas.add(id);
                    } else {
                      _selecionadas.remove(id);
                    }
                  });
                },
              ),
              title: Text(nome),
              subtitle: Text(_nomePrioridade(prioridade)),
              onTap: () => _editarCategoria(categoria),
            ),
          );
        }
      ),
      floatingActionButton: _selecionadas.length >= 2
        ? FloatingActionButton.extended(
            onPressed: _fundirCategorias,
            icon: const Icon(Icons.merge),
            label: Text('Fundir (${_selecionadas.length})'),
          )
        : null,
    );
  }
}
