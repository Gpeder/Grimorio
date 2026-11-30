class Rotas {
  // login, fora do shell
  static const entrar = '/entrar';
  static const entrarEmail = 'email'; // /entrar/email
  static const entrarEmailCompleto = '$entrar/$entrarEmail';
  static const cadastro = '/cadastro';
  static const confirmarEmail = 'confirmar'; // /cadastro/confirmar
  static const confirmarEmailCompleto = '$cadastro/$confirmarEmail';
  static const recuperarSenha = '/recuperar-senha';

  // logado, antes do shell: perfil carregando e nome do google/apple
  static const carregando = '/carregando';
  static const bemVindo = '/bem-vindo';

  // volta do navegador no login com apple no android (nao e rota do router)
  static const esquemaApp = 'grimorio';
  static const callbackAuth = '$esquemaApp://login-callback';

  // abertas sem login
  static const deAuth = {
    entrar,
    entrarEmailCompleto,
    cadastro,
    confirmarEmailCompleto,
    recuperarSenha,
  };

  // abas
  static const inicio = '/inicio';
  static const herois = '/herois';
  static const campanhas = '/campanhas';
  static const grimorio = '/grimorio';
  static const ajustes = '/ajustes';

  // herois
  static const novoHeroi = 'novo'; // /herois/novo
  static const novoHeroiCompleto = '$herois/$novoHeroi';
  static const ficha = ':heroiId'; // /herois/:heroiId

  // campanhas
  static const novaCampanhaQuery = 'nova'; // /campanhas?nova=1
  static const novaCampanhaCompleto = '$campanhas?$novaCampanhaQuery=1';
  static const campanha = ':campanhaId'; // /campanhas/:campanhaId
  static const previa = 'previa'; // /campanhas/:campanhaId/previa
  static const missao = 'missoes/:missaoId'; // .../missoes/:missaoId

  // grimorio
  static const listaCompendio = ':tipo'; // /grimorio/:tipo
  static const detalheCompendio = ':key'; // /grimorio/:tipo/:key

  // parametros
  static const heroiId = 'heroiId';
  static const campanhaId = 'campanhaId';
  static const missaoId = 'missaoId';
  static const tipo = 'tipo';
  static const key = 'key';

  // nomes
  static const nomeEntrar = 'entrar';
  static const nomeEntrarEmail = 'entrar-email';
  static const nomeCadastro = 'cadastro';
  static const nomeConfirmarEmail = 'confirmar-email';
  static const nomeRecuperarSenha = 'recuperar-senha';
  static const nomeCarregando = 'carregando';
  static const nomeBemVindo = 'bem-vindo';
  static const nomeInicio = 'inicio';
  static const nomeHerois = 'herois';
  static const nomeCampanhas = 'campanhas';
  static const nomeGrimorio = 'grimorio';
  static const nomeAjustes = 'ajustes';
  static const nomeNovoHeroi = 'novo-heroi';
  static const nomeFicha = 'ficha';
  static const nomeCampanha = 'campanha';
  static const nomePrevia = 'previa';
  static const nomeMissao = 'missao';
  static const nomeMissaoPrevia = 'missao-previa';
  static const nomeListaCompendio = 'lista-compendio';
  static const nomeDetalheCompendio = 'detalhe-compendio';
}

// tipos do compendio no path do grimorio
class TipoCompendio {
  static const magias = 'magias';
  static const bestiario = 'bestiario';
  static const itens = 'itens';

  // abas de itens, no detalhe dizem de onde buscar
  static const itensMagicos = 'itens-magicos';
  static const armas = 'armas';
  static const armaduras = 'armaduras';
  static const classes = 'classes';
  static const especies = 'especies';
  static const condicoes = 'condicoes';
}
