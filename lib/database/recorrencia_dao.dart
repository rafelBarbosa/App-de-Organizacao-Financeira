import 'app_database.dart';

class RecorrenciaDao {
  Future<int> criarRecorrencia({
    required String nome,
    required int valor,
    required String tipo,
    required String frequencia,
    required int intervalo,
    required String dataInicio,
    required bool valorEhTotal,
    int? totalOcorrencias,
    String? dataFim,
    int? categoriaId,
  }) async {
    final db = await AppDatabase.instance.database;
    return db.insert('recorrencias', {
      'nome': nome,
      'valor': valor,
      'tipo': tipo,
      'frequencia': frequencia,
      'intervalo': intervalo,
      'data_inicio': dataInicio,
      'data_fim': dataFim,
      'categoria_id': categoriaId,
      'valor_e_total': valorEhTotal ? 1 : 0,
      'total_ocorrencias': totalOcorrencias,
    });
  }

  Future<List<Map<String, Object?>>> listarRecorrencias() async {
    final db = await AppDatabase.instance.database;
    return db.query('recorrencias', orderBy: 'data_inicio');
  }

  Future<List<Map<String, Object?>>> listarRecorrenciasAtivas() async {
    final db = await AppDatabase.instance.database;
    return db.query(
      'recorrencias',
      where: 'ativo = ?',
      whereArgs: [1],
      orderBy: 'data_inicio',
    );
  }

  Future<int> atualizarRecorrencia({
    required int id,
    required String nome,
    required int valor,
    required String tipo,
    required String frequencia,
    required int intervalo,
    required bool valorEhTotal,
    int? totalOcorrencias,
    String? dataFim,
    int? categoriaId,
  }) async {
    final db = await AppDatabase.instance.database;
    return db.update(
      'recorrencias',
      {
        'nome': nome,
        'valor': valor,
        'tipo': tipo,
        'frequencia': frequencia,
        'intervalo': intervalo,
        'data_fim': dataFim,
        'categoria_id': categoriaId,
        'valor_e_total': valorEhTotal ? 1 : 0,
        'total_ocorrencias': totalOcorrencias,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> registrarGeracao({
    required int id,
    required String ultimaData,
    required int ocorrenciasGeradas,
  }) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'recorrencias',
      {'ultima_geracao': ultimaData, 'ocorrencias_geradas': ocorrenciasGeradas},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> excluirRecorrencia(int id) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'transacoes',
      {'recorrencia_id': null},
      where: 'recorrencia_id = ?',
      whereArgs: [id],
    );
    await db.delete('recorrencias', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> alternarAtividadeRecorrencia({
    required int id,
    required bool ativo,
  }) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'recorrencias',
      {'ativo': ativo ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, Object?>>> listarRecorrenciasInativas() async {
    final db = await AppDatabase.instance.database;
    return db.query(
      'recorrencias',
      where: 'ativo = ?',
      whereArgs: [0],
      orderBy: 'data_inicio',
    );
  }
}



//  CREATE TABLE recorrencias (
//        id INTEGER PRIMARY KEY AUTOINCREMENT,
//        nome TEXT NOT NULL,
//        valor INTEGER NOT NULL,
//        tipo TEXT NOT NULL DEFAULT 'despesa',    //despesa; receita
//        frequencia TEXT NOT NULL DEFAULT 'mensal', //diario; semanal; mensal; anual
//        dia_mes INTEGER,
//        data_inicio TEXT NOT NULL,         //parcelado
//        data_fim TEXT,                     //parcelado
//        ultima_geracao TEXT,              //interno
//        ativo INTEGER NOT NULL DEFAULT 1,   // historico
//        formapg_id INTEGER REFERENCES formapgs(id),   
//        categoria_id INTEGER REFERENCES categorias(id)  
//      )
//
//
//
//
//
//      netflix
//      cartão
//      escola
//      parcelado