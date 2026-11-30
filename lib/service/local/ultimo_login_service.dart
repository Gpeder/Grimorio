import 'package:grimorio/model/json.dart';
import 'package:grimorio/model/metodo_login.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ultimo metodo de login, guardado no aparelho; os testes usam um falso
abstract class UltimoLoginService {
  Future<MetodoLogin?> ler();
  Future<void> salvar(MetodoLogin metodo);
}

class PrefsUltimoLoginService implements UltimoLoginService {
  static const _chave = 'ultimo_login';

  @override
  Future<MetodoLogin?> ler() async {
    final prefs = SharedPreferencesAsync();
    return lerEnumOuNulo(MetodoLogin.values, await prefs.getString(_chave));
  }

  @override
  Future<void> salvar(MetodoLogin metodo) =>
      SharedPreferencesAsync().setString(_chave, metodo.name);
}
