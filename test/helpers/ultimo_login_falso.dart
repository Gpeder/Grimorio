import 'package:grimorio/model/metodo_login.dart';
import 'package:grimorio/service/local/ultimo_login_service.dart';

// ultimo login em memoria, sem shared_preferences
class UltimoLoginFalso implements UltimoLoginService {
  UltimoLoginFalso([this.salvo]);

  MetodoLogin? salvo;

  @override
  Future<MetodoLogin?> ler() async => salvo;

  @override
  Future<void> salvar(MetodoLogin metodo) async => salvo = metodo;
}
