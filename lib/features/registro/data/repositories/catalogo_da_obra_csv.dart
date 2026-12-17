import '../../domain/repositories/catalogo_da_obra.dart';
import '../datasources/csv_dados_datasource.dart';

// As listas do registro lidas das planilhas do projeto (as que vêm no APK ou
// as baixadas em Atualizações).
class CatalogoDaObraCsv implements CatalogoDaObra {
  const CatalogoDaObraCsv(this._planilhas);

  final PlanilhasDaObra _planilhas;

  @override
  Future<List<String>> trechos() =>
      _planilhas.valoresDistintos(caminhoCSVdados, colTrecho, const {});

  // Coluna do KM no KMxEst.csv, filtrada pelo trecho.
  @override
  Future<List<String>> kms(String trecho) async {
    final dados = await _planilhas.ler(caminhoCSVkm);
    return dados
        .where((linha) => linha.length > 3 && linha[0].toString() == trecho)
        .map((linha) => linha[3].toString())
        .toSet()
        .toList();
  }

  // Atividades disponíveis no trecho.
  @override
  Future<List<String>> atividades(String trecho) => _planilhas
      .valoresDistintos(caminhoCSVdados, colAtividade, {colTrecho: trecho});

  // Serviços notáveis da atividade dentro do trecho.
  @override
  Future<List<String>> servicos(String trecho, String atividade) =>
      _planilhas.valoresDistintos(caminhoCSVdados, colServicoNotavel, {
        colTrecho: trecho,
        colAtividade: atividade,
      });

  // Passos do serviço, filtrados também pela atividade (o serviço se repete).
  @override
  Future<List<String>> passos(
          String trecho, String atividade, String servico) =>
      _planilhas.valoresDistintos(caminhoCSVdados, colPasso, {
        colTrecho: trecho,
        colAtividade: atividade,
        colServicoNotavel: servico,
      });
}
