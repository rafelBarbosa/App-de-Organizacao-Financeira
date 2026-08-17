import 'recorrencia_dao.dart';
import 'transacao_dao.dart';
import 'calendario_recorrencia.dart';

class GeradorRecorrencias {
  final _recorrenciaDao = RecorrenciaDao();
  final _transacaoDao = TransacaoDao();

  Future<void> gerarPendentes() async {
    final regras = await _recorrenciaDao.listarRecorrenciasAtivas();
    for (final regra in regras) {
      await _gerarDaRegra(regra);
    }
  }

  Future<void> _gerarDaRegra(Map<String, Object?> regra) async {
    final id = regra['id'] as int;
    final inicio = DateTime.parse(regra['data_inicio'] as String);
    final frequencia = regra['frequencia'] as String;
    final intervaloBruto = regra['intervalo'] as int;
    final intervalo = intervaloBruto < 1 ? 1 : intervaloBruto;
    final totalOcorrencias = regra['total_ocorrencias'] as int?;
    final textoFim = regra['data_fim'] as String?;
    final fim = textoFim == null ? null : DateTime.parse(textoFim);

    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);

    var n = regra['ocorrencias_geradas'] as int;
    var criadas = 0;
    DateTime? ultima;

    while (criadas < 500) {
      if (totalOcorrencias != null && n >= totalOcorrencias) break;

      final data = CalendarioRecorrencia.ocorrencia(
        inicio,
        frequencia,
        intervalo,
        n,
      );
      if (data.isAfter(hoje)) break;
      if (fim != null && data.isAfter(fim)) break;

      await _transacaoDao.criarOcorrenciaRecorrente(
        nome: regra['nome'] as String,
        valor: _valorDaOcorrencia(regra, n),
        data: data.toIso8601String().substring(0, 10),
        tipo: regra['tipo'] as String,
        recorrenciaId: id,
        categoriaId: regra['categoria_id'] as int?,
        parcelaAtual: totalOcorrencias == null ? null : n + 1,
        parcelaTotal: totalOcorrencias,
      );

      ultima = data;
      n++;
      criadas++;
    }

    if (ultima != null) {
      await _recorrenciaDao.registrarGeracao(
        id: id,
        ocorrenciasGeradas: n,
        ultimaData: ultima.toIso8601String().substring(0, 10),
      );
    }
  }

  int _valorDaOcorrencia(Map<String, Object?> regra, int n) {
    final valor = regra['valor'] as int;
    final ehTotal = regra['valor_e_total'] == 1;
    final total = regra['total_ocorrencias'] as int?;

    if (!ehTotal || total == null || total <= 0) {
      return valor;
    }

    final base = valor ~/ total;
    final resto = valor % total;
    return n == total - 1 ? base + resto : base;
  }
}
