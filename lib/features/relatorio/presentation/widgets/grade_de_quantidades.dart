import 'package:flutter/material.dart';

// Catálogo com título e a grade de quantidades embaixo.
class CatalogoDeQuantidades extends StatelessWidget {
  final String titulo;
  final List<String> catalogo;
  final String Function(String nome) quantidade;
  final void Function(String nome, String texto) aoMudar;

  const CatalogoDeQuantidades({
    super.key,
    required this.titulo,
    required this.catalogo,
    required this.quantidade,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        GradeDeQuantidades(
          catalogo: catalogo,
          quantidade: quantidade,
          aoMudar: aoMudar,
        ),
      ],
    );
  }
}

// Duas colunas: com 22 máquinas, uma só rolaria demais.
class GradeDeQuantidades extends StatelessWidget {
  final List<String> catalogo;
  final String Function(String nome) quantidade;
  final void Function(String nome, String texto) aoMudar;

  const GradeDeQuantidades({
    super.key,
    required this.catalogo,
    required this.quantidade,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    final metade = (catalogo.length / 2).ceil();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              for (final nome in catalogo.take(metade)) _linha(nome),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              for (final nome in catalogo.skip(metade)) _linha(nome),
            ],
          ),
        ),
      ],
    );
  }

  Widget _linha(String nome) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(nome,
                style: const TextStyle(fontSize: 11),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 36,
            child: TextFormField(
              initialValue: quantidade(nome),
              onChanged: (texto) => aoMudar(nome, texto),
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 4),
                border: OutlineInputBorder(),
                hintText: '0',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
