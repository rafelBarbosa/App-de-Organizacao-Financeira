import 'package:flutter/material.dart';

class BotaoMenu extends StatelessWidget {
  final IconData icone;
  final String texto;
  final VoidCallback onTap;

  const BotaoMenu({
    super.key,
    required this.icone,
    required this.texto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(texto),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
