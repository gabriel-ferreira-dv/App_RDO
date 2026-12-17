import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/localizacao_service.dart';
import '../../../../core/utils/arquivos_da_foto.dart';
import '../../../registro/domain/repositories/registro_repository.dart';
import 'carimbo_service.dart';

// Os textos do carimbo, os mesmos em todas as fotos de uma vez na câmera.
class TextosDoCarimbo {
  final String trecho;
  final String kmtrecho;
  final String estacaInicial;
  final String estacaFinal;
  final String via;
  final String descricao;
  final String servNotavel;
  final String servNotavelDetalhes;

  const TextosDoCarimbo({
    required this.trecho,
    required this.kmtrecho,
    required this.estacaInicial,
    required this.estacaFinal,
    required this.via,
    required this.descricao,
    required this.servNotavel,
    required this.servNotavelDetalhes,
  });
}

// Uma foto que acabou de sair da câmera, com o que foi lido junto dela.
class FotoTirada {
  final String caminho;
  final PosicaoGps posicao;
  final Uint8List? minimapa;
  final List<int> dimensoes;
  // Hora do carimbo e do registro da foto (a mesma ao refazer o carimbo).
  final DateTime momento;

  const FotoTirada({
    required this.caminho,
    required this.posicao,
    required this.minimapa,
    required this.dimensoes,
    required this.momento,
  });
}

// Destino da foto já carimbada, no lugar do registro (ex.: paralisação).
typedef SalvarFoto = Future<void> Function(String caminho, PosicaoGps posicao);

// Carimba a foto e grava no registro [registroId] ou, sem ele, onde
// [aoSalvar] mandar.
class GravacaoDaFoto {
  GravacaoDaFoto({
    required RegistroRepository registros,
    required this.textos,
    this.registroId,
    this.aoSalvar,
  })  : _registros = registros,
        assert(registroId != null || aoSalvar != null);

  final RegistroRepository _registros;
  final TextosDoCarimbo textos;
  final int? registroId;
  final SalvarFoto? aoSalvar;

  // Devolve onde a foto carimbada ficou.
  Future<String> gravar(FotoTirada foto) async {
    // Foto de registro guarda a original e o minimapa: o carimbo pode ser
    // refeito se o registro for editado. A de paralisação é carimbada por
    // cima, como sempre foi.
    final salvar = aoSalvar;
    final minimapa = foto.minimapa;
    final arquivos = salvar == null
        ? await ArquivosDaFoto.para(p.basename(foto.caminho))
        : null;
    if (arquivos != null) {
      await File(foto.caminho).copy(arquivos.original);
      if (minimapa != null) {
        await File(arquivos.minimapa).writeAsBytes(minimapa);
      }
    }

    await processarFoto(
      arquivos?.original ?? foto.caminho,
      foto.posicao.latitude,
      foto.posicao.longitude,
      textos.trecho,
      textos.kmtrecho,
      textos.estacaInicial,
      textos.estacaFinal,
      textos.via,
      textos.descricao,
      textos.servNotavel,
      textos.servNotavelDetalhes,
      minimapBytes: minimapa,
      dimsConhecidas: foto.dimensoes,
      destino: arquivos?.carimbada,
      momento: foto.momento,
    );

    final String caminhoFinal;
    if (arquivos != null) {
      await File(foto.caminho).delete();
      caminhoFinal = arquivos.carimbada;
    } else {
      caminhoFinal = await _moverParaPastaPermanente(foto.caminho);
    }
    // Só grava no banco com o carimbo pronto: nada vê foto pela metade.
    if (salvar != null) {
      await salvar(caminhoFinal, foto.posicao);
    } else {
      await _registros.adicionarFoto(
        registroId: registroId!,
        caminhoArquivo: caminhoFinal,
        latitude: foto.posicao.latitude,
        longitude: foto.posicao.longitude,
        caminhoOriginal: arquivos!.original,
        caminhoMinimapa: minimapa == null ? '' : arquivos.minimapa,
        criadoEm: foto.momento,
      );
    }
    return caminhoFinal;
  }

  // Tira a foto do cache (que o Android limpa) antes de gravar o caminho.
  Future<String> _moverParaPastaPermanente(String caminhoTemporario) async {
    final docs = await getApplicationDocumentsDirectory();
    final pastaFotos = Directory(p.join(docs.path, 'fotos'));
    if (!await pastaFotos.exists()) {
      await pastaFotos.create(recursive: true);
    }
    final destino = p.join(pastaFotos.path, p.basename(caminhoTemporario));
    final arquivoFinal = await File(caminhoTemporario).copy(destino);
    await File(caminhoTemporario).delete();
    return arquivoFinal.path;
  }
}
