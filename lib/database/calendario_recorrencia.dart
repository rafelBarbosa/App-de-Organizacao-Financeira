class CalendarioRecorrencia {
  static DateTime diaSeguro(int ano, int mes, int dia) {
    final ultimoDia = DateTime(ano, mes + 1, 0).day;
    return DateTime(ano, mes, dia < ultimoDia ? dia : ultimoDia);
  }

  static DateTime ocorrencia(
    DateTime inicio,
    String frequencia,
    int intervalo,
    int n,
  ) {
    final passos = intervalo * n;
    switch (frequencia) {
      case 'diaria':
        return DateTime(inicio.year, inicio.month, inicio.day + passos);
      case 'semanal':
        return DateTime(inicio.year, inicio.month, inicio.day + passos * 7);
      case 'anual':
        return diaSeguro(inicio.year + passos, inicio.month, inicio.day);
      default:
        final totalMeses = inicio.month - 1 + passos;
        return diaSeguro(
          inicio.year + totalMeses ~/ 12,
          totalMeses % 12 + 1,
          inicio.day,
        );
    }
  }
}
