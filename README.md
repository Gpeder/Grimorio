# Grimório RPG

App Flutter para acompanhar campanhas de RPG de mesa (D&D 5e): personagens, nível, vida, espaços de magia, XP, inventário e compêndio.

- Regras e compêndio vêm da **[API Open5e v2](https://api.open5e.com/v2/)** (SRD 5.1).
- **Sem rolagem de dados.** O dado físico continua na mesa: o app mostra o bônus e o jogador digita o resultado.
- Visual escuro, vinho e dourado, com itens em pixel art.

## Stack

| Uso | Pacote |
| --- | --- |
| Estado | `flutter_riverpod` |
| Navegação | `go_router` |
| HTTP | `dio` |
| Banco local | `drift`, `drift_flutter` |
| Fontes | `google_fonts` (Cinzel e Inter) |
| Ícones | `pixelarticons` |
| Barra inferior | `flutter_floating_bottom_bar` |

## Estrutura

```
images/          # pixel art (.webp)
lib/
├── app/         # shell e tema (cores, espaçamento, tipografia, imagens)
├── home/        # tela inicial
├── characters/  # personagens
├── campaign/    # campanhas
├── grimoire/    # compêndio
├── models/      # models e mocks
└── widgets/     # componentes reutilizáveis
test/            # testes de unidade e de widget
```

As regras de código e de produto para agentes de IA estão no [CLAUDE.md](CLAUDE.md).

## Como rodar

```sh
flutter pub get
cp env.example.json env.json   # preencher com a URL e a chave pública do Supabase
flutter run --dart-define-from-file=env.json
```

No VS Code o `.vscode/launch.json` já passa o `env.json`.

## Gerar APK

```sh
flutter build apk --release --dart-define-from-file=env.json
```

O arquivo sai em `build/app/outputs/flutter-apk/app-release.apk`.

- Sem `--dart-define-from-file`, o APK sai sem as chaves (sem Supabase e sem Google).
- O release está assinado com a chave de debug, então o SHA-1 de debug cadastrado no Google Cloud vale.
- Enquanto a tela de consentimento estiver em teste, o Google só deixa entrar os e-mails em "Usuários de teste".

## Testes

```sh
dart format lib test
flutter analyze
flutter test
```

## Créditos

Este trabalho inclui material do System Reference Document 5.1 ("SRD 5.1"), da Wizards of the Coast LLC, disponível em <https://dnd.wizards.com/resources/systems-reference-document>. O SRD 5.1 é licenciado sob a [Creative Commons Attribution 4.0 International License](https://creativecommons.org/licenses/by/4.0/legalcode). Os dados são obtidos pela API [Open5e](https://open5e.com/).

## Supabase

Login com e-mail e senha no Supabase Auth. Confirmação de e-mail e recuperação de senha por código de 6 números digitado no app (sem link).

Antes de rodar, no painel do Supabase:

1. **Authentication → Sign In / Providers → Email:** ligado, "Confirm email" ligado, "Email OTP length" = 6.
2. **Authentication → Policies (senha):** mínimo 8, exigir letras e dígitos.
3. **Authentication → Emails → Templates:** em "Confirm signup" e "Reset password", trocar o link por `{{ .Token }}`. Texto em PT-BR, curto. Exemplo do corpo:
   ```html
   <h2>Grimório RPG</h2>
   <p>Seu código: <strong>{{ .Token }}</strong></p>
   <p>Ele vence em 1 hora. Se não foi você, ignore este e-mail.</p>
   ```
4. **SMTP:** o e-mail padrão do Supabase manda pouquíssimos e-mails por hora. Para testar serve. Antes de publicar, configurar SMTP próprio (ex.: Resend).
5. **Project Settings → API:** copiar a URL e a chave pública (anon/publishable) para o `env.json`. **Nunca** a `service_role`.

### Login social

Google e Apple entram pelo `signInWithIdToken` do Supabase. No Android a Apple abre o navegador e volta por `grimorio://login-callback`. Conta sem nome passa pela tela "Como quer ser chamado?".

Apple desligada por padrão (`APPLE_LIGADO=false`). Para ligar: passos 5 a 10 + `"APPLE_LIGADO": "true"` no `env.json`.

**Google Cloud (APIs e serviços → Credenciais):**

1. Tela de consentimento OAuth: nome "Grimório RPG", escopos `email`, `profile`, `openid`.
2. Cliente OAuth **Web**: o ID vai no `env.json` (`GOOGLE_WEB_CLIENT_ID`) e no Supabase.
3. Cliente OAuth **iOS** com o bundle ID `io.github.gpeder.grimorio`: o ID vai no `env.json` (`GOOGLE_IOS_CLIENT_ID`). O "iOS URL scheme" (`com.googleusercontent.apps.xxxx`) substitui o `com.googleusercontent.apps.TROCAR-PELO-IOS-CLIENT-ID` em `ios/Runner/Info.plist`.
4. Cliente OAuth **Android** com o package `io.github.gpeder.grimorio` e o SHA-1. Um cliente para cada SHA-1: debug (`cd android && ./gradlew signingReport`), upload e o da **Play App Signing** (Play Console → Integridade do app). Sem o da Play, o login funciona no debug e quebra na loja.

**Apple Developer:**

5. Identifiers → App ID do app → ligar **Sign in with Apple**. No Xcode, Runner → Signing & Capabilities → **+ Sign in with Apple** (o `Runner.entitlements` já existe).
6. Keys → nova chave com Sign in with Apple → baixar o `.p8` (só baixa uma vez; guardar fora do git). Anotar Key ID e Team ID.
7. Identifiers → **Services ID** (ex.: `io.github.gpeder.grimorio.web`) com Sign in with Apple ligado, domínio `<ref>.supabase.co` e retorno `https://<ref>.supabase.co/auth/v1/callback`. Só é usado no Android.

**Supabase (Authentication → Sign In / Providers):**

8. **Google:** ligado. Client IDs: o **Web** primeiro, depois iOS e Android, separados por vírgula. Client Secret do cliente Web. Ligar **"Skip nonce check"** (o `google_sign_in` no iOS não manda nonce).
9. **Apple:** ligado. Client IDs: o bundle ID do app e o Services ID. Secret Key gerada com o `.p8` (o painel tem o gerador).
   > **A secret da Apple vence em 6 meses.** Gerada em: `____-__-__` · gerar de novo até: `____-__-__`. Vencida, a Apple no Android para de entrar.
10. **Authentication → URL Configuration → Redirect URLs:** adicionar `grimorio://login-callback`.
11. **"Allow manual linking"** desligado. O Supabase já junta contas com o **mesmo e-mail confirmado** (e-mail + Google = uma conta só).

Banco (precisa do [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started) e do Docker):

```sh
supabase db reset     # aplica supabase/migrations/
supabase test db      # roda supabase/tests/
supabase db push      # manda as migrations para o projeto
```
