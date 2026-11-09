# Shopping List — versão web e publicação pelo GitHub

## Antes do primeiro push

A publicação deve ser feita **apenas pelo GitHub Actions**, não por um deploy local. Testar a app no PC e obter aprovação antes de fazer push.

```sh
flutter pub get --enforce-lockfile
flutter analyze
flutter test
python3 -m unittest discover -s tool -p 'test_web_*.py' -v
flutter build web --release --no-tree-shake-icons
```

O catálogo de ícones cria `IconData` dinamicamente, por isso o build precisa de `--no-tree-shake-icons`.

Para testar no PC sem depender da ligação de debugging do Chrome:

```sh
flutter run -d web-server --release --web-hostname localhost --web-port 53821
```

Abrir `http://localhost:53821` no navegador. Utiliza o Firebase real da app; alterações feitas após iniciar sessão afetam os dados dessa conta. As regras novas só entram em produção quando o workflow as publicar.

No Windows deste PC, se o Flutter não conseguir executar o Git empacotado, acrescentar o Git instalado ao PATH antes do comando:

```sh
export PATH='/c/Program Files/Git/cmd:/c/Program Files/Git/bin:'"$PATH"
```

## Workflow

`.github/workflows/main.yml` mantém a criação e publicação do APK. A verificação também compila a versão web sem chaves privadas e guarda o resultado como artefacto `web-release`.

O job `verify_rules` testa, no emulador Firestore com projeto `demo-shopping-list-security`, que:
- cada utilizador pode ler e alterar apenas o seu perfil e inventário;
- outras contas e visitantes não acedem a esses dados;
- categorias e lojas (`layouts`) continuam partilhadas entre contas autenticadas;
- caminhos não reconhecidos e visitantes não recebem acesso.

```sh
npm ci --prefix test/firestore
firebase emulators:exec --only firestore --project demo-shopping-list-security --non-interactive 'npm --prefix test/firestore test'
```

O job `deploy_web` só publica pushes em `main`, depois de `verify` e `verify_rules` passarem. Execuções manuais não publicam a versão web. Descarrega o artefacto verificado e publica as regras e o Hosting no projeto `shopping-list-d0447`. Não publica código de branches nem de pull requests.

## Autenticação do GitHub no Google

O workflow usa OIDC/Workload Identity Federation, sem chaves JSON de conta de serviço no repositório:

- Projeto Google: `shopping-list-d0447` / `247762207718`.
- Provider esperado: `projects/247762207718/locations/global/workloadIdentityPools/shopping-list-github/providers/github`.
- Conta de serviço esperada: `github-web-deployer@shopping-list-d0447.iam.gserviceaccount.com`.
- A relação de confiança deve restringir o ID do repositório `1122827400`, o ID do proprietário `132493514` e a referência `refs/heads/main`.
- O provider, a conta e as permissões foram criados e confirmados por nova consulta à API Google. A configuração não tem ações pendentes. Isto valida a preparação da relação de confiança; a autenticação OIDC real e o deploy só ficam verificados quando o workflow correr no GitHub após o push aprovado.

O primeiro deploy só pode ser confirmado após o workflow correr com sucesso e o site ser consultado novamente.

## Voz e chaves

O secret GitHub `GROQ_API_KEY` continua a ser utilizado pelo build Android existente. **Não o passar ao build web**: `--dart-define` compila o valor no JavaScript público e não protege a chave.

O botão de voz na web fica desativado e não inicializa o serviço. Para oferecer voz/IA na web é necessário um backend autenticado com a chave do lado do servidor.

A configuração pública Firebase em `firebase_options.dart` é necessária ao cliente web e não equivale a uma credencial administrativa. O controlo de acesso é feito pelas regras Firebase e pela autenticação.

## Endereço após publicação

`https://shopping-list-d0447.web.app`
