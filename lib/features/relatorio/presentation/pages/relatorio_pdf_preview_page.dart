import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../../core/extensions/data_hora_extensions.dart';

// Pré-visualização do relatório em PDF, com botões nativos de imprimir,
// compartilhar e salvar fornecidos pelo próprio PdfPreview.
class RelatorioPdfPreviewPage extends StatelessWidget {
  final DateTime dia;
  final Future<Uint8List> Function() gerar;

  const RelatorioPdfPreviewPage({
    super.key,
    required this.dia,
    required this.gerar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Relatório — ${dia.dataCurta}')),
      body: PdfPreview(
        build: (format) => gerar(),
        allowSharing: true,
        allowPrinting: true,
        canChangePageFormat: false,
        pdfFileName: 'relatorio_${dia.dataCompacta}.pdf',
      ),
    );
  }
}
