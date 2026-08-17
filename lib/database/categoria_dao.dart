import 'app_database.dart';

class CategoriaDao {
  Future<int> criarCategoria({required String nome, int? prioridade}) async {
    final db = await AppDatabase.instance.database;
    return db.insert('categorias', {
      'nome': nome,
      'tipo': 'despesa',
      'prioridade': prioridade,
    });
  }

  Future<List<Map<String, Object?>>> listarCategorias() async {
    final db = await AppDatabase.instance.database;
    return db.query('categorias', orderBy: 'nome');
  }

  Future<void> atualizarCategoria({
    required int id,
    required String nome,
    int? prioridade,
  }) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'categorias',
      {'nome': nome, 'prioridade': prioridade},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> excluirCategoria(int id) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'transacoes',
      {'categoria_id': null},
      where: 'categoria_id = ?',
      whereArgs: [id],
    );
    await db.delete('categorias', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> fundirCategorias({
    required List<int> ids,
    required String novoNome,
    int? prioridade,
  }) async {
    final db = await AppDatabase.instance.database;

    await db.transaction((txn) async {
      final destinoId = ids.first;
      final outrosIds = ids.skip(1).toList();

      if (outrosIds.isNotEmpty) {
        final coringa = List.filled(outrosIds.length, '?').join(', ');

        await txn.update(
          'transacoes',
          {'categoria_id': destinoId},
          where: 'categoria_id IN ($coringa)',
          whereArgs: outrosIds,
        );

        await txn.delete(
          'categorias',
          where: 'id IN ($coringa)',
          whereArgs: outrosIds,
        );
      }

      await txn.update(
        'categorias',
        {'nome': novoNome, 'prioridade': prioridade},
        where: 'id = ?',
        whereArgs: [destinoId],
      );
    });
  }
}
