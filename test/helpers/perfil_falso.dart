import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:grimorio/model/usuario.dart';
import 'package:grimorio/service/supabase/perfil_service.dart';

import '../fixtures/usuario_mock.dart';

// tabela perfis em memoria, responde na hora
class PerfilServiceFalso implements PerfilService {
  PerfilServiceFalso({List<Usuario>? perfis, bool semNome = false})
    : perfis = {
        for (final p in perfis ?? [usuarioMock])
          p.id: semNome ? p.copyWith(nome: '') : p,
      };

  // conta do google/apple sem nome (nome null no banco)
  factory PerfilServiceFalso.semNome() => PerfilServiceFalso(semNome: true);

  final Map<String, Usuario> perfis;

  // cada atualizar recebido, para conferir que so vai o que mudou
  final atualizacoes = <Map<String, dynamic>>[];
  int buscas = 0;

  // a proxima chamada falha com esse erro
  Object? proximoErro;

  // segura o buscar ate liberar, para ver o /carregando
  Completer<void>? segurar;

  @override
  Future<Usuario> buscar(String id) {
    buscas++;
    final espera = segurar;
    if (espera != null) {
      return espera.future.then((_) => _buscar(id));
    }
    return SynchronousFuture(_buscar(id));
  }

  Usuario _buscar(String id) {
    _falhar();
    return perfis[id] ?? Usuario(id: id, nome: 'Aventureiro', email: '');
  }

  void liberar() {
    segurar?.complete();
    segurar = null;
  }

  @override
  Future<void> atualizar(String id, Map<String, dynamic> campos) {
    _falhar();
    atualizacoes.add(campos);
    final atual = perfis[id];
    if (atual != null) {
      perfis[id] = Usuario.fromJson({...atual.toJson(), ...campos});
    }
    return SynchronousFuture(null);
  }

  // nomes dos perfis guardados e dos outros usuarios do mock
  @override
  Future<Map<String, String>> nomes(Iterable<String> ids) => SynchronousFuture({
    for (final id in ids) id: ?(perfis[id]?.nome ?? nomesUsuariosMock[id]),
  });

  void _falhar() {
    final erro = proximoErro;
    if (erro == null) return;
    proximoErro = null;
    throw erro;
  }
}
