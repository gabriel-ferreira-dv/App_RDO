import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/foundation.dart';

import '../../../../core/estado/descarte_seguro.dart';
import '../../../../core/extensions/data_hora_extensions.dart';
import '../../../../core/extensions/hora_do_dia_extensions.dart';
import '../../clima_service.dart';
import '../../equipe_simova_service.dart';
import '../../models/catalogos_do_rdo.dart';
import '../../models/relatorio_diario_info.dart';

typedef Posicao = ({double latitude, double longitude});

typedef SugerirClima = Future<Map<String, ClimaDoPeriodo>?> Function({
  required DateTime dia,
  required double latitude,
  required double longitude,
  bool incluirNoite,
});

typedef AvisoDaEquipe = ({String texto, Duration duracao});

// Formulário do RDO antes de gerar o PDF. Atividades e encarregado não são
// digitados: vêm dos registros e do usuário logado.
class RelatorioFormViewModel extends ChangeNotifier with DescarteSeguro {
  RelatorioFormViewModel({
    required this.encarregado,
    required this.dia,
    required int usuarioId,
    required bool Function() noturno,
    required Future<RelatorioDiarioInfo?> Function() infoSalva,
    required Future<void> Function(RelatorioDiarioInfo info) salvarInfo,
    required Future<Posicao?> Function(bool noturno) posicaoDasFotos,
    required Future<Posicao?> Function() posicaoDoGps,
    required SugerirClima sugerirClima,
    required Future<ResultadoEquipe> Function() equipeDoApontamento,
    required VoidCallback aoSalvar,
    required Future<Uint8List?> Function(RelatorioDiarioInfo info, bool noturno)
        gerarPdf,
  })  : _usuarioId = usuarioId,
        _noturno = noturno,
        _infoSalva = infoSalva,
        _salvarInfo = salvarInfo,
        _posicaoDasFotos = posicaoDasFotos,
        _posicaoDoGps = posicaoDoGps,
        _sugerirClima = sugerirClima,
        _buscarEquipe = equipeDoApontamento,
        _aoSalvar = aoSalvar,
        _gerarPdf = gerarPdf;

  final String encarregado;
  final DateTime dia;
  final int _usuarioId;
  final bool Function() _noturno;
  final Future<RelatorioDiarioInfo?> Function() _infoSalva;
  final Future<void> Function(RelatorioDiarioInfo info) _salvarInfo;
  final Future<Posicao?> Function(bool noturno) _posicaoDasFotos;
  final Future<Posicao?> Function() _posicaoDoGps;
  final SugerirClima _sugerirClima;
  final Future<ResultadoEquipe> Function() _buscarEquipe;
  final VoidCallback _aoSalvar;
  final Future<Uint8List?> Function(RelatorioDiarioInfo info, bool noturno)
      _gerarPdf;

  String _ddsTema = '';
  final _qtdEquipe = {for (final f in funcoesDaEquipe) f: ''};
  final _qtdMaquinas = {for (final m in tiposDeMaquinas) m: ''};
  TimeOfDay _horarioInicio = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _horarioFim = const TimeOfDay(hour: 17, minute: 0);
  // Condição do tempo escolhida por período, ou null.
  final Map<String, String?> _clima = {for (final p in periodosClima) p: null};
  // Última sugestão do tempo da região (com a chuva estimada), se houve.
  Map<String, ClimaDoPeriodo>? _sugestaoClima;
  bool _buscandoClima = false;
  // Equipe vinda do apontamento; null = ainda não buscada neste dia.
  List<FuncaoEquipe>? _equipeDoApontamento;
  // Origem da equipe escolhida pelo usuário: apontamento (padrão) ou digitada.
  bool _equipeManual = false;
  bool _buscandoEquipe = false;
  bool _carregando = true;
  bool _salvando = false;

  String get ddsTema => _ddsTema;
  TimeOfDay get horarioInicio => _horarioInicio;
  TimeOfDay get horarioFim => _horarioFim;
  Map<String, String?> get clima => Map.unmodifiable(_clima);
  Map<String, ClimaDoPeriodo>? get sugestaoClima => _sugestaoClima;
  bool get buscandoClima => _buscandoClima;
  List<FuncaoEquipe>? get equipeDoApontamento => _equipeDoApontamento;
  bool get equipeManual => _equipeManual;
  bool get buscandoEquipe => _buscandoEquipe;
  bool get carregando => _carregando;
  bool get salvando => _salvando;

  String quantidadeNaEquipe(String funcao) => _qtdEquipe[funcao] ?? '';
  String quantidadeDeMaquinas(String tipo) => _qtdMaquinas[tipo] ?? '';

  // Os campos de texto guardam o que foi digitado; só o PDF lê de volta.
  void mudarDdsTema(String texto) => _ddsTema = texto;
  void mudarQuantidadeNaEquipe(String funcao, String texto) =>
      _qtdEquipe[funcao] = texto;
  void mudarQuantidadeDeMaquinas(String tipo, String texto) =>
      _qtdMaquinas[tipo] = texto;

  void escolherHorario(TimeOfDay horario, {required bool inicio}) =>
      mudar(() => inicio ? _horarioInicio = horario : _horarioFim = horario);

  void escolherClima(String periodo, String? condicao) =>
      mudar(() => _clima[periodo] = condicao);

  void usarEquipeManual(bool manual) => mudar(() => _equipeManual = manual);

  // Pré-preenche com o que já foi salvo para o dia.
  Future<void> carregar() async {
    final info = await _infoSalva();
    if (descartado) return;
    if (info != null) _aplicar(info);
    mudar(() => _carregando = false);
    // Nada informado ainda: já traz a sugestão do tempo.
    if (_clima.values.every((c) => c == null)) {
      await sugerirClima(automatico: true);
    }
  }

  // Preenche o clima pelo tempo da região. Automático, só completa o vazio e
  // não avisa falha; pelo botão, substitui e devolve o aviso.
  Future<String?> sugerirClima({bool automatico = false}) async {
    final noturno = _noturno();
    mudar(() => _buscandoClima = true);
    try {
      // Onde a obra estava: as fotos do dia; sem elas, o GPS de agora.
      final posicao = await _posicaoDasFotos(noturno) ?? await _posicaoDoGps();
      if (posicao == null) {
        return automatico ? null : 'Sem localização para buscar o tempo';
      }
      final sugestao = await _sugerirClima(
        dia: dia,
        latitude: posicao.latitude,
        longitude: posicao.longitude,
        incluirNoite: noturno,
      );
      if (sugestao == null || sugestao.isEmpty) {
        return automatico
            ? null
            : 'Não deu para buscar o tempo. Confira a internet.';
      }
      mudar(() {
        _sugestaoClima = sugestao;
        for (final MapEntry(key: periodo, value: clima) in sugestao.entries) {
          if (!automatico || _clima[periodo] == null) {
            _clima[periodo] = clima.condicao;
          }
        }
      });
      return null;
    } finally {
      mudar(() => _buscandoClima = false);
    }
  }

  // null quando a equipe veio; senão, o aviso com a pista do que houve.
  Future<AvisoDaEquipe?> buscarEquipeDoApontamento() async {
    mudar(() => _buscandoEquipe = true);
    final resultado = await _buscarEquipe();
    mudar(() {
      _buscandoEquipe = false;
      if (resultado.equipe != null) _equipeDoApontamento = resultado.equipe;
    });
    return resultado.equipe == null ? _avisoSemEquipe(resultado) : null;
  }

  // Salva o que foi informado; o PDF sai destas informações.
  Future<RelatorioDiarioInfo> salvar() async {
    mudar(() => _salvando = true);
    try {
      final info = RelatorioDiarioInfo(
        usuarioId: _usuarioId,
        data: dia.dataIso,
        encarregado: encarregado,
        equipe: _equipeManual
            ? _montarLista(funcoesDaEquipe, _qtdEquipe)
            : (_equipeDoApontamento ?? []).map((f) => f.linha).join('\n'),
        ddsTema: _ddsTema.trim(),
        horarioInicio: _horarioInicio.horaCurta,
        horarioFim: _horarioFim.horaCurta,
        maquinasEquipamentos: _montarLista(tiposDeMaquinas, _qtdMaquinas),
        climaManha: _clima['Manhã'] ?? '',
        climaTarde: _clima['Tarde'] ?? '',
        climaNoite: _clima['Noite'] ?? '',
      );
      await _salvarInfo(info);
      // Leva o clima para o relatório do supervisor.
      _aoSalvar();
      return info;
    } finally {
      mudar(() => _salvando = false);
    }
  }

  // Não deveria ocorrer: RelatorioPage já garante que há fotos ou paralisação
  // no dia. PDF vazio como fallback defensivo.
  Future<Uint8List> pdf(RelatorioDiarioInfo info) async =>
      await _gerarPdf(info, _noturno()) ?? Uint8List(0);

  void _aplicar(RelatorioDiarioInfo info) {
    _ddsTema = info.ddsTema;
    // Reabre no modo salvo (função fora do catálogo = veio do apontamento).
    final salva = _lerEquipeSalva(info.equipe);
    final doApontamento = salva.any((f) => !funcoesDaEquipe.contains(f.funcao));
    if (doApontamento) {
      _equipeDoApontamento = salva;
    } else if (salva.isNotEmpty) {
      _equipeManual = true;
      _aplicarQuantidadesSalvas(info.equipe, _qtdEquipe);
    }
    _aplicarQuantidadesSalvas(info.maquinasEquipamentos, _qtdMaquinas);
    _horarioInicio = _lerHorario(info.horarioInicio) ?? _horarioInicio;
    _horarioFim = _lerHorario(info.horarioFim) ?? _horarioFim;
    _clima['Manhã'] = info.climaManha.isEmpty ? null : info.climaManha;
    _clima['Tarde'] = info.climaTarde.isEmpty ? null : info.climaTarde;
    _clima['Noite'] = info.climaNoite.isEmpty ? null : info.climaNoite;
  }

  // Dia sem apontamento ou matrícula que não bate: cada um com sua pista.
  AvisoDaEquipe _avisoSemEquipe(ResultadoEquipe resultado) {
    final dias = resultado.diasComApontamento;
    final encarregados = resultado.encarregadosDoDia;
    var mensagem = resultado.erro!;
    if (dias.isNotEmpty) {
      mensagem += '.\nVocê tem apontamento em: ${dias.take(5).join(', ')}'
          '${dias.length > 5 ? '…' : ''}';
    } else if (encarregados.isNotEmpty) {
      mensagem += '.\nEncarregados com apontamento neste dia: '
          '${encarregados.take(5).join(', ')}'
          '${encarregados.length > 5 ? '…' : ''}';
    }
    final semPista = dias.isEmpty && encarregados.isEmpty;
    return (texto: mensagem, duracao: Duration(seconds: semPista ? 4 : 10));
  }

  // Relê as linhas "44 - Motorista Veic. Pesados" salvas no dia.
  List<FuncaoEquipe> _lerEquipeSalva(String textoSalvo) => [
        for (final (quantidade, nome) in _linhas(textoSalvo))
          FuncaoEquipe(funcao: nome, quantidade: int.parse(quantidade)),
      ];

  // Linhas "2 - Carpinteiro" de volta para os campos de quantidade.
  void _aplicarQuantidadesSalvas(
      String textoSalvo, Map<String, String> quantidades) {
    for (final (quantidade, nome) in _linhas(textoSalvo)) {
      if (quantidades.containsKey(nome)) quantidades[nome] = quantidade;
    }
  }

  Iterable<(String, String)> _linhas(String textoSalvo) sync* {
    for (final linha in textoSalvo.split('\n')) {
      final match = RegExp(r'^(\d+)\s*-\s*(.+)$').firstMatch(linha.trim());
      if (match != null) yield (match.group(1)!, match.group(2)!.trim());
    }
  }

  // "2 - Carpinteiro\n1 - Servente..." só com quantidade > 0.
  String _montarLista(List<String> catalogo, Map<String, String> quantidades) {
    final linhas = <String>[];
    for (final nome in catalogo) {
      final qtd = int.tryParse(quantidades[nome]!.trim()) ?? 0;
      if (qtd > 0) linhas.add('$qtd - $nome');
    }
    return linhas.join('\n');
  }

  TimeOfDay? _lerHorario(String hhmm) {
    final partes = hhmm.split(':');
    if (partes.length != 2) return null;
    final h = int.tryParse(partes[0]);
    final m = int.tryParse(partes[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }
}
