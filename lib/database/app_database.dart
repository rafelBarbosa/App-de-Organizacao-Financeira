import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  AppDatabase._privado();
  static final AppDatabase instance = AppDatabase._privado();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _abrirBanco();
    return _db!;
  }

  Future<Database> _abrirBanco() async {
    final caminho = join(await getDatabasesPath(), 'financas.db');
    return openDatabase(
      caminho,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _criarTabelas,
    );
  }

  Future<void> _criarTabelas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE formapgs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        limite INTEGER,
        dia_fechamento INTEGER,
        dia_vencimento INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        tipo TEXT,
        prioridade INTEGER,
        cor TEXT DEFAULT '#888780',
        icone TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE recorrencias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        valor INTEGER NOT NULL,
        valor_e_total INTEGER NOT NULL DEFAULT 0,
        tipo TEXT NOT NULL DEFAULT 'despesa',
        frequencia TEXT NOT NULL DEFAULT 'mensal',
        intervalo INTEGER NOT NULL DEFAULT 1,
        dia_mes INTEGER,
        data_inicio TEXT NOT NULL,
        data_fim TEXT,
        total_ocorrencias INTEGER,
        ocorrencias_geradas INTEGER NOT NULL DEFAULT 0,
        ultima_geracao TEXT,
        ativo INTEGER NOT NULL DEFAULT 1,
        formapg_id INTEGER REFERENCES formapgs(id),
        categoria_id INTEGER REFERENCES categorias(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE transacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        valor INTEGER NOT NULL,
        data TEXT NOT NULL,
        vencimento TEXT,
        tipo TEXT NOT NULL,
        recorrente INTEGER NOT NULL DEFAULT 0,
        parcela_total INTEGER,
        parcela_atual INTEGER,
        pago INTEGER NOT NULL DEFAULT 1,
        valor_pago INTEGER,
        descricao TEXT,
        formapg_id INTEGER REFERENCES formapgs(id),
        categoria_id INTEGER REFERENCES categorias(id),
        recorrencia_id INTEGER REFERENCES recorrencias(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE configuracoes (
        chave TEXT PRIMARY KEY,
        valor TEXT
      )
    ''');
  }
}
