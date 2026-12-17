import 'package:flutter/material.dart';

// Um passo do fluxo de uso do app.
class PassoDoTutorial {
  final IconData icone;
  final String titulo;
  final String resumo;
  final List<String> detalhes;

  const PassoDoTutorial({
    required this.icone,
    required this.titulo,
    required this.resumo,
    required this.detalhes,
  });
}

// Passos na ordem de uso, com os mesmos ícones das telas.
const passosDoTutorial = [
  PassoDoTutorial(
    icone: Icons.login,
    titulo: 'Entre no app',
    resumo: 'Login com e-mail e senha, uma vez só.',
    detalhes: [
      'A sessão fica salva: nas próximas vezes o app abre direto.',
      'Sem internet você continua entrando, desde que já tenha entrado '
          'uma vez neste aparelho.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.my_location,
    titulo: 'Preencha pela sua localização',
    resumo: 'Um toque traz trecho, KM e estaca.',
    detalhes: [
      'Toque no botão amarelo do meio da barra de baixo (Registrar) e '
          'depois em "Usar minha localização".',
      'O app acha a estaca do projeto mais perto de você e preenche '
          'trecho, KM e estaca sozinho.',
      'Confira a estaca final e o sentido da via — em pista dupla, a via '
          'define quais estacas aparecem.',
      'Serviço repetido? Use "Repetir um registro anterior" e só '
          'ajuste o que mudou.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.construction,
    titulo: 'Escolha a atividade e o serviço',
    resumo: 'Atividade, serviço notável e o passo executado.',
    detalhes: [
      'Os campos vêm em cascata: escolher a atividade filtra os serviços, '
          'e o serviço filtra os passos.',
      'Em dúvida sobre qual atividade é qual, toque em "O que é cada '
          'uma?" — abre o guia com a explicação de todas.',
      'Se mediu o serviço, informe a quantidade e a unidade (m³, m², m…). '
          'É o que soma a produção no relatório. lembrando essa e uma opção de preenchimento, caso não tenha medido, pode deixar em branco.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.photo_camera,
    titulo: 'Fotografe a frente de serviço',
    resumo: 'A foto já sai carimbada e georreferenciada.',
    detalhes: [
      'Gire o celular na horizontal antes de fotografar.',
      'A foto sai com data, hora, trecho, KM, estaca, coordenadas e um '
          'minimapa da sua posição — tudo gravado na imagem.',
      'Pode tirar várias fotos do mesmo registro.',
      'Se abrir a imagem na galeria do app que fica no quanto infeiror esquerdo',
      ' da camera, dá para ver a foto com o carimbo e o minimapa, além de poder '
          'compartilhar por WhatsApp ou e-mail.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.pause_circle_outline,
    titulo: 'Registre as paralisações',
    resumo: 'Parou por chuva ou falta de material? Dois toques.',
    detalhes: [
      'Em Mais → Paradas, toque em "Registrar paralisação", escolha o motivo e '
          'salve. O horário de início já vem preenchido.',
      'Enquanto o serviço estiver parado, o "Mais" fica com um ponto vermelho. '
          'Quando voltar, toque em "Retomar serviço": o app fecha o horário '
          'sozinho.',
      'Tire uma foto: ela sai carimbada com data, hora e local — é a prova '
          'de que a parada não foi culpa da obra.',
      'Esqueceu na hora? Em Paradas, volte para o dia com as setas e '
          'lance com o horário certo. O formulário do relatório também mostra '
          'as paradas do dia, para conferir antes de gerar.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.picture_as_pdf,
    titulo: 'Gere o RDO do dia',
    resumo: 'O relatório sai pronto, com as fotos.',
    detalhes: [
      'No Início, toque em "RDO de hoje" (ou em Mais → Relatório do dia), '
          'escolha o dia e toque em gerar.',
      'O clima de cada período vem sugerido pelo tempo da região. Confira, '
          'ajuste se precisar e marque "Impraticável" quando não deu para '
          'trabalhar — é o que justifica paralisação por chuva.',
      'As paralisações do dia entram no relatório com horário, motivo e '
          'fotos. Em dia só de chuva, o RDO sai mesmo sem foto de serviço.',
      'A equipe pode vir do apontamento do simova (já contada por função) ou ser '
          'preenchida à mão quando estiver sem internet.',
      'No fim, dá para imprimir ou compartilhar por WhatsApp e e-mail.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.cloud_done,
    titulo: 'Upload automático',
    resumo: 'Upload automático na nuvem assim que houver rede.',
    detalhes: [
      'Registros e fotos sobem sozinhos assim que houver rede.',
      'Sem sinal na frente de serviço, o app guarda tudo e envia depois.',
      'Trocou de celular? Ao entrar com a mesma conta, seu histórico '
          'recente volta sozinho.',
    ],
  ),
];

// Passos só de supervisor (escondidos para os demais).
const passosDoSupervisor = [
  PassoDoTutorial(
    icone: Icons.group_add,
    titulo: 'Monte a sua equipe',
    resumo: 'Primeira coisa a fazer — sem isso a tela da equipe fica vazia.',
    detalhes: [
      'Em Mais → Equipe, toque em "Equipe" e marque os encarregados que você '
          'supervisiona. A lista vem do apontamento.',
      'A equipe fica salva no servidor: se você trocar de celular, ela '
          'continua lá.',
      'Pode mudar quando quiser — entrou gente nova na frente, é só marcar.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.groups,
    titulo: 'Acompanhe o dia da equipe',
    resumo: 'O que cada encarregado produziu, sem pedir a ninguém.',
    detalhes: [
      'Escolha o dia e veja, por encarregado, o efetivo apontado e as '
          'atividades que ele registrou no app.',
      'Encarregado que não apontou nada aparece na lista mesmo assim — '
          '"não registrou" também é informação.',
      'Puxe a tela para baixo para atualizar.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.picture_as_pdf,
    titulo: 'Gere o relatório da equipe',
    resumo: 'Todos os encarregados num PDF só.',
    detalhes: [
      'Sai em modo resumo: efetivo, atividades e medição de cada um.',
      'A chave "Incluir fotos" traz também as imagens — o PDF fica bem '
          'maior e demora mais, porque baixa todas as fotos do dia.',
      'Dá para imprimir ou compartilhar como qualquer outro relatório.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.map_outlined,
    titulo: 'Veja o avanço no mapa',
    resumo: 'Onde cada serviço já foi feito, e quanto.',
    detalhes: [
      'Em Mais → Equipe, toque em "Mapa de avanço da equipe".',
      'Cada serviço ganha uma cor, pintada sobre as estacas registradas. A '
          'linha mais forte é dos últimos 7 dias.',
      'Filtre por período, serviço ou encarregado. Toque numa linha para ver '
          'quem registrou, quando e quanto mediu.',
      'Embaixo fica o acumulado por serviço e KM: quantidade medida, '
          'extensão e número de registros. Toque num KM para ir até ele.',
    ],
  ),
  PassoDoTutorial(
    icone: Icons.assignment_ind_outlined,
    titulo: 'Registre em nome de um encarregado',
    resumo: 'Para quando ele não pôde apontar.',
    detalhes: [
      'No começo do registro aparece o campo "Registrar em nome de". O padrão é '
          '"Meu próprio".',
      'Serve para celular quebrado, afastamento ou uma vistoria sua.',
      'O registro entra no nome do encarregado — vale na medição e no RDO '
          'dele —, mas fica marcado como lançado por você.',
      'Atenção: a foto sai com a SUA localização, não com a da frente dele. '
          'Só registre o que você viu.',
    ],
  ),
];

// O que o perfil de supervisor permite e o que não permite.
const limitesDoSupervisor = [
  (true, 'Ver os registros e as fotos de quem está na sua equipe'),
  (true, 'Gerar o consolidado do dia de todos de uma vez'),
  (true, 'Lançar um apontamento em nome de alguém da equipe'),
  (
    false,
    'Ver quem não está na sua equipe — o servidor bloqueia, '
        'não é só a tela que esconde'
  ),
  (false, 'Editar ou apagar registro de outra pessoa'),
  (false, 'Lançar sem deixar rastro — todo registro seu guarda seu nome'),
];

// Uma tela simplificada, para a demonstração.
class DemoDeTela {
  final String titulo;
  final String legenda;
  final List<LinhaDemo> linhas;

  const DemoDeTela({
    required this.titulo,
    required this.legenda,
    required this.linhas,
  });
}

class LinhaDemo {
  final String rotulo;
  final String valor;
  final bool destaque;

  const LinhaDemo(this.rotulo, this.valor, {this.destaque = false});
}

// Esquemas das telas (campos e ordem), não cópias fiéis.
const demosDeTela = [
  DemoDeTela(
    titulo: 'Registro · etapa 1',
    legenda: 'Onde o serviço foi executado',
    linhas: [
      LinhaDemo('Trecho', 'C1', destaque: true),
      LinhaDemo('KM', '225'),
      LinhaDemo('Via', 'Via 02 Norte'),
      LinhaDemo('Estacas', 'EST. 1115 – EST. 1120'),
    ],
  ),
  DemoDeTela(
    titulo: 'Registro · etapa 2',
    legenda: 'O que foi executado',
    linhas: [
      LinhaDemo('Atividade', 'TERRAPLENAGEM', destaque: true),
      LinhaDemo('Serviço', 'Compactação de aterro'),
      LinhaDemo('Passo', 'Compactação (rolo)'),
      LinhaDemo('Medição', '120,5 m³'),
    ],
  ),
  DemoDeTela(
    titulo: 'Foto carimbada',
    legenda: 'Cada foto vira prova de execução',
    linhas: [
      LinhaDemo('Carimbo', 'C1 · KM 225 · EST. 1115'),
      LinhaDemo('Data e hora', '31/07/2026 13:15'),
      LinhaDemo('Coordenadas', 'Lat -19.8935  Lon -40.4122'),
      LinhaDemo('Minimapa', 'sua posição sobre o projeto', destaque: true),
    ],
  ),
  DemoDeTela(
    titulo: 'RDO do dia',
    legenda: 'Gerado em segundos',
    linhas: [
      LinhaDemo('Clima', 'Manhã: Bom · Tarde: Chuvoso'),
      LinhaDemo('Equipe', '12 do apontamento', destaque: true),
      LinhaDemo('Atividades', 'lista do dia, com medição'),
      LinhaDemo('Fotos', 'numeradas e legendadas'),
    ],
  ),
];
