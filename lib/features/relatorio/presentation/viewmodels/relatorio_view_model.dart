import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../turno_noturno.dart';

typedef ConferirDia = Future<bool> Function(DateTime dia, bool noturno);

// Escolha do dia do RDO. Antes de abrir o formulário, confere se o dia tem o
// que relatar.
class RelatorioViewModel extends ChangeNotifier with DescarteSeguro {
  RelatorioViewModel({
    required bool Function() noturno,
    required ConferirDia temFotos,
    required ConferirDia temParadas,
  })  : _noturno = noturno,
        _temFotos = temFotos,
        _temParadas = temParadas,
        // No turno da noite, o relatório gerado de madrugada já abre no dia
        // em que o turno começou.
        _dia = diaDoTurno(DateTime.now(), noturno: noturno());

  final bool Function() _noturno;
  final ConferirDia _temFotos;
  final ConferirDia _temParadas;

  DateTime _dia;
  bool _verificando = false;

  DateTime get dia => _dia;
  bool get verificando => _verificando;
  bool get noturno => _noturno();

  void escolherDia(DateTime dia) => mudar(() => _dia = dia);

  // false quando o dia não tem foto nem paralisação.
  Future<bool> conferirDia() async {
    mudar(() => _verificando = true);
    try {
      final noturno = this.noturno;
      if (await _temFotos(_dia, noturno)) return true;
      // Dia só de chuva: sem foto de serviço, mas com paralisação.
      return await _temParadas(_dia, noturno);
    } finally {
      mudar(() => _verificando = false);
    }
  }
}
