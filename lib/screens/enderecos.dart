import 'package:flutter/material.dart';

import '../dados/loja.dart';
import 'cadastro_os_page.dart';
import 'dashboard_page.dart';
import 'detalhes_os_page.dart';
import 'inteligencia_estoque_page.dart';
import 'lista_ordens_page.dart';
import 'perfis_page.dart';

/// O endereço de cada tela. O que ela precisa para abrir vai nele, e não na
/// memória: assim, atualizar a página volta para o mesmo lugar.
abstract final class Enderecos {
  static const painel = '/';
  static const ordens = '/lista-ordens';
  static const clientes = '/lista-ordens?aba=clientes';
  static const novaOs = '/cadastro-os';
  static const novoOrcamento = '/cadastro-os?tipo=orcamento';
  static const estoque = '/inteligencia-estoque';
  static const equipe = '/perfis';

  static String os(int id) => '/detalhes-os?id=$id';

  static String ordensCom(String status) =>
      Uri(path: ordens, queryParameters: {'status': status}).toString();
}

/// A tela de um endereço, ou `null` se ele não existe ou não é deste perfil.
Route<void>? abrirEndereco(RouteSettings pedido) {
  final endereco = Uri.tryParse(pedido.name ?? '');
  if (endereco == null) return null;
  final dados = endereco.queryParameters;
  final id = int.tryParse(dados['id'] ?? '');

  final Widget? tela = switch (endereco.path) {
    '/' => const DashboardPage(),
    '/lista-ordens' => ListaOrdensPage(clientes: dados['aba'] == 'clientes', status: dados['status']),
    '/cadastro-os' => CadastroOsPage(tipo: dados['tipo'] == 'orcamento' ? 'Orçamento' : 'OS'),
    '/detalhes-os' when id != null => DetalhesOsPage(ordemId: id),
    '/inteligencia-estoque' => const InteligenciaEstoquePage(),
    '/perfis' when Loja().perfil?.dono ?? false => const PerfisPage(),
    _ => null,
  };
  return tela == null ? null : MaterialPageRoute<void>(settings: pedido, builder: (_) => tela);
}
