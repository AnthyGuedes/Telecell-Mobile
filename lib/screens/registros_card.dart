import 'package:flutter/material.dart';
import '../dados/loja.dart';

/// Quem fez cada coisa, do mais novo para o mais antigo.
class RegistrosCard extends StatelessWidget {
  final String titulo;
  final List<RegistroLido> registros;

  const RegistrosCard({super.key, required this.titulo, required this.registros});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.fact_check_outlined, color: Color(0xFF1565C0)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (registros.isEmpty) const Text('Nada por aqui.', style: TextStyle(fontSize: 13)),
            for (final r in registros)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.acao, style: const TextStyle(fontSize: 13, color: Color(0xFF2C3E50))),
                    Text(
                      '${r.quem} • ${diaEHora(r.quando)}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "28/12/2026 às 14:05"
String diaEHora(DateTime d) {
  String dois(int n) => n.toString().padLeft(2, '0');
  return '${dois(d.day)}/${dois(d.month)}/${d.year} às ${dois(d.hour)}:${dois(d.minute)}';
}
