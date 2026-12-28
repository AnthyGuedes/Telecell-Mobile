import 'package:flutter/material.dart';

import '../dados/loja.dart';
import 'cadastro_os_page.dart';
import 'dashboard_page.dart';
import 'detalhes_os_page.dart';
import 'inteligencia_estoque_page.dart';
import 'lista_ordens_page.dart';
import 'moldura.dart';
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
    '/detalhes-os' when id != null => _Ordem(id),
    '/inteligencia-estoque' => const InteligenciaEstoquePage(),
    '/perfis' when Loja().perfil?.dono ?? false => const PerfisPage(),
    _ => null,
  };
  if (tela == null) return null;
  return _Tela(settings: pedido, builder: (_) => Moldura(endereco: pedido.name!, child: tela));
}

/// No computador, a OS abre ao lado da lista; nos outros, em tela própria. Vale
/// o tamanho da hora em que abriu, para não perder o que foi digitado depois.
class _Ordem extends StatefulWidget {
  final int id;

  const _Ordem(this.id);

  @override
  State<_Ordem> createState() => _OrdemState();
}

class _OrdemState extends State<_Ordem> {
  late final bool _comLista = ehComputador(context);

  @override
  Widget build(BuildContext context) =>
      _comLista ? ListaOrdensPage(aberta: widget.id) : DetalhesOsPage(ordemId: widget.id);
}

/// No computador a tela troca sem animação, para o menu não se mexer.
class _Tela extends MaterialPageRoute<void> {
  _Tela({required super.builder, super.settings});

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) =>
      ehComputador(context) ? child : super.buildTransitions(context, animation, secondaryAnimation, child);
}
