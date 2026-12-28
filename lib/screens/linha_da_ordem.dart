import 'package:flutter/material.dart';

import '../database/app_database.dart';
import '../regras/dinheiro.dart';

/// Uma OS em duas linhas, para caberem várias na tela do computador.
class LinhaDaOrdem extends StatelessWidget {
  final OrdemComCliente item;
  final bool aberta;
  final VoidCallback aoTocar;

  const LinhaDaOrdem({super.key, required this.item, this.aberta = false, required this.aoTocar});

  @override
  Widget build(BuildContext context) {
    final ordem = item.ordem;
    final valor = ordem.valorCentavos;
    final cor = switch (ordem.status) {
      'Pendente' => const Color(0xFFE67E22),
      'Em Manutenção' => const Color(0xFF2980B9),
      'Aguardando Retirada' => const Color(0xFF8E44AD),
      'Concluído' => const Color(0xFF27AE60),
      _ => Colors.grey,
    };
    const forte = TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50));
    final fraco = TextStyle(fontSize: 12, color: Colors.grey[700]);

    return Material(
      color: aberta ? const Color(0xFFE3F2FD) : Colors.white,
      child: InkWell(
        onTap: aoTocar,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: cor, width: 4),
              bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('#${ordem.id}  ${item.nomeAparelho}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: forte),
                  ),
                  const SizedBox(width: 8),
                  Text(ordem.status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: cor)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text('${item.cliente.nome} • ${ordem.dataCurta}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: fraco),
                  ),
                  const SizedBox(width: 8),
                  Text(valor == null ? 'A definir' : formatarReais(valor),
                      style: valor == null ? fraco : forte.copyWith(fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
