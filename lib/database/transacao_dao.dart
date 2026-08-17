import 'app_database.dart';

class TransacaoDao {
  Future<int> criarGasto({
    required String nome,
    required int valor,
    required String data,
    int? categoriaId,
  }) async {
    final db = await AppDatabase.instance.database;

    return db.insert('transacoes', {
      'nome': nome,
      'valor': valor,
      'data': data,
      'tipo': 'despesa',
      'categoria_id': categoriaId,
    });
  }

  Future<int> criarReceita({
    required String nome,
    required int valor,
    required String data,
  }) async {
    final db = await AppDatabase.instance.database;

    return db.insert('transacoes', {
      'nome': nome,
      'valor': valor,
      'data': data,
      'tipo': 'receita',
    });
  }

  Future<List<Map<String, Object?>>> listarTransacoes() async {
    final db = await AppDatabase.instance.database;

    return db.query('transacoes', orderBy: 'data DESC');
  }

  Future<void> excluirGastos(int id) async {
    final db = await AppDatabase.instance.database;

    await db.delete('transacoes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> atualizarGasto({
    required int id,
    required String nome,
    required int valor,
    required String data,
    int? categoriaId,
  }) async {
    final db = await AppDatabase.instance.database;

    await db.update(
      'transacoes',
      {'nome': nome, 'valor': valor, 'data': data, 'categoria_id': categoriaId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> atualizarReceita({
    required int id,
    required String nome,
    required int valor,
    required String data,
  }) async {
    final db = await AppDatabase.instance.database;

    await db.update(
      'transacoes',
      {'nome': nome, 'valor': valor, 'data': data},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  ///retorna uma "tabela" com id e nome das categorias e o total dos valores agrupados por categorias em ordem decrescente. | somente do tipo despesa.
  ///
  ///usa um rawQuery na instacia do banco de dados.
  Future<List<Map<String, Object?>>> totalPorCategoria() async {
    final db = await AppDatabase.instance.database;

    return db.rawQuery('''
      SELECT 
        categorias.id AS id,
        categorias.nome AS categoria, 
        SUM(transacoes.valor) AS total
      FROM transacoes
      LEFT JOIN categorias ON transacoes.categoria_id = categorias.id
      WHERE transacoes.tipo = 'despesa'
      GROUP BY transacoes.categoria_id
      ORDER BY total DESC
    ''');
  }

  Future<List<Map<String, Object?>>> maioresGastos() async {
    final db = await AppDatabase.instance.database;
    return db.query(
      'transacoes',
      where: 'tipo = ?',
      whereArgs: ['despesa'],
      orderBy: 'valor DESC',
    );
  }

  Future<List<Map<String, Object?>>> totalPorPrioridade() async {
    final db = await AppDatabase.instance.database;
    return db.rawQuery('''
      SELECT categorias.prioridade AS prioridade,
      SUM(transacoes.valor) AS total
      FROM transacoes
      LEFT JOIN categorias ON transacoes.categoria_id = categorias.id
      WHERE transacoes.tipo = 'despesa'
      GROUP BY categorias.prioridade
      ORDER BY categorias.prioridade
    ''');
  }

  ///carrega as categorias dentro da parte outros do gráfico.
  ///
  ///usa a função totalPorCategoria
  ///
  ///retorna uma sublist de todos as categorias abaixo da variavel maximo
  Future<List<Map<String, Object?>>> categoriasOutros() async {
    final todas = await totalPorCategoria();
    const maximo = 9;
    if (todas.length <= maximo) {
      return [];
    }
    return todas.sublist(maximo);
  }

  ///
  ///
  ///
  ///
  Future<List<Map<String, Object?>>> transacoesPorCategoria(
    int? categoriaId,
  ) async {
    final db = await AppDatabase.instance.database;
    if (categoriaId == null) {
      return db.query(
        'transacoes',
        where: 'tipo = ? AND categoria_id IS NULL',
        whereArgs: ['despesa'],
        orderBy: 'valor DESC',
      );
    }
    return db.query(
      'transacoes',
      where: 'tipo = ? AND categoria_id = ?',
      whereArgs: ['despesa', categoriaId],
      orderBy: 'valor DESC',
    );
  }

  /// carrega as categorias dentro da prioridade selecionada. usado no subdetalhamento do gráfico prioridades

  /// retorna uma "tabela" com nome das categorias e o total dos valores agrupados por categorias em ordem decrescente. | somente do tipo despesa.
  Future<List<Map<String, Object?>>> categoriasPrioridade(
    int? prioridade,
  ) async {
    final db = await AppDatabase.instance.database;
    if (prioridade == null) {
      return db.rawQuery(
        // null case
        '''
        SELECT
          categorias.nome AS categoria,
          SUM(transacoes.valor) AS total
        FROM transacoes
        LEFT JOIN categorias ON transacoes.categoria_id = categorias.id
        WHERE transacoes.tipo = 'despesa' AND categorias.prioridade IS NULL
        GROUP BY transacoes.categoria_id
        ORDER BY total DESC
        ''',
      );
    }
    return db.rawQuery(
      // normal case
      '''
        SELECT
          categorias.nome AS categoria,
          SUM(transacoes.valor) AS total
        FROM transacoes
        LEFT JOIN categorias ON transacoes.categoria_id = categorias.id
        WHERE transacoes.tipo = 'despesa' AND categorias.prioridade = ?
        GROUP BY transacoes.categoria_id
        ORDER BY total DESC
        ''',
      [prioridade],
    );
  }

  Future<int> criarOcorrenciaRecorrente({
    required String nome,
    required int valor,
    required String data,
    required String tipo,
    required int recorrenciaId,
    int? categoriaId,
    int? parcelaAtual,
    int? parcelaTotal,
  }) async {
    final db = await AppDatabase.instance.database;
    return db.insert('transacoes', {
      'nome': nome,
      'valor': valor,
      'data': data,
      'tipo': tipo,
      'recorrente': 1,
      'pago': 0,
      'recorrencia_id': recorrenciaId,
      'categoria_id': categoriaId,
      'parcela_atual': parcelaAtual,
      'parcela_total': parcelaTotal,
    });
  }
}
