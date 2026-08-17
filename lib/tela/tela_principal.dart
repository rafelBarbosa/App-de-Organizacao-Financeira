import 'package:flutter/material.dart';
import 'tela_novo_gasto.dart';
import 'tela_novo_recebimento.dart';
import 'tela_extrato.dart';
import 'tela_analise.dart';
import 'botao_menu.dart';
import 'tela_gerenciamento.dart';

class TelaPrincipal extends StatelessWidget {
  const TelaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Text(
                'Calculadora Financeira',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BotaoMenu(
                          icone: Icons.trending_up,
                          texto: 'Novo recebimento',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const TelaNovoRecebimento(),
                              ),
                            );
                          },
                        ),
                        BotaoMenu(
                          icone: Icons.trending_down,
                          texto: 'Novo gasto',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TelaNovoGastos(),
                              ),
                            );
                          },
                        ),
                        BotaoMenu(
                          icone: Icons.receipt_long,
                          texto: 'Extrato',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TelaExtrato(),
                              ),
                            );
                          },
                        ),
                        BotaoMenu(
                          icone: Icons.pie_chart_outline,
                          texto: 'Análise',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TelaAnalise(),
                              ),
                            );
                          },
                        ),
                        BotaoMenu(
                          icone: Icons.tune,
                          texto: 'Gerenciamento',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TelaGerenciamento(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
