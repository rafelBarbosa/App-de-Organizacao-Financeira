import 'package:flutter/material.dart';
import 'botao_menu.dart';
import 'tela_categorias.dart';
import 'tela_gerenciar_recorrencias.dart';

class TelaGerenciamento extends StatelessWidget {
  const TelaGerenciamento({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciamento')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BotaoMenu(
            icone: Icons.label,
            texto: 'Categorias',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TelaGerenciarCategorias(),
                ),
              );
            },
          ),
          BotaoMenu(
            icone: Icons.repeat,
            texto: 'Recorrências',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const TelaGerenciarRecorrencias(),
                ),
              );
            },
          ),
          BotaoMenu(
            icone: Icons.credit_card,
            texto: 'Cartões',
            onTap: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Em breve')));
            },
          ),
        ],
      ),
    );
  }
}
