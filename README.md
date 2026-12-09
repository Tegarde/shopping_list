# Shopping List

Aplicação Flutter para gerir o inventário de casa e as listas de compras, organizadas por corredores de supermercado. Os dados ficam sincronizados por conta através do Firebase.

**Versão web:** https://shopping-list-d0447.web.app

## Funcionalidades

- **Inventário:** produtos com quantidade atual, stock mínimo e objetivo em casa, agrupados por categorias.
- **Lista de compras sugerida:** calcula o que falta para atingir o objetivo, descontando o stock disponível.
- **Corredores personalizados:** cada loja pode ter o seu layout, com corredores e categorias ordenados como no supermercado.
- **Ações rápidas:** comprar, consumir 1, editar ou remover, com opção de «Desfazer» nas alterações de stock.
- **Pesquisa:** procura direta no inventário.
- **Categorias personalizadas:** criadas pelo utilizador, com nome e ícone.
- **Autenticação:** cada conta tem o seu inventário e as suas listas.
- **Assistente de voz (Android):** atualiza itens por voz. Na versão web está desativado, ver [Voz e chaves](#voz-e-chaves).

## Tecnologias

- Flutter e Dart (SDK `^3.9.0`)
- Firebase: Authentication, Cloud Firestore e Hosting
- Riverpod para o estado da aplicação
- Groq (API de LLM) para interpretar comandos de voz
- `speech_to_text` e `flutter_tts` para voz

## Estrutura

```text
lib/
  models/        modelos de produtos, categorias, layouts e alterações de stock
  providers/     estado com Riverpod (inventário, categorias, layouts, pesquisa, voz)
  services/      Groq, assistente de voz, ferramentas de voz e conversa
  screens/       ecrãs principais (autenticação, início, novo layout)
  widgets/       cartões, formulários, listas e botões
  utils/         funções auxiliares, por exemplo quantidades
test/            testes de widgets, de interação e de voz
test/firestore/  testes das regras de segurança do Firestore
```

## Executar localmente

Requisitos: Flutter estável compatível com o SDK acima, um projeto Firebase próprio e Node.js (apenas para os testes das regras).

```sh
flutter pub get --enforce-lockfile
flutter run
```

A aplicação precisa de `lib/firebase_options.dart` e de `android/app/google-services.json` do teu projeto Firebase. Podes gerá-los com `flutterfire configure`.

Para usar a voz no Android, compila com a chave da Groq:

```sh
flutter run --dart-define=GROQ_API_KEY=a_tua_chave
```

## Testes

```sh
flutter analyze
flutter test
```

Testes das regras de segurança do Firestore, com o emulador:

```sh
npm ci --prefix test/firestore
firebase emulators:exec --only firestore --project demo-shopping-list-security --non-interactive 'npm --prefix test/firestore test'
```

As regras verificam que cada utilizador acede apenas ao seu perfil e inventário, que categorias e layouts são partilhados entre contas autenticadas, e que visitantes e contas sem sessão não acedem a dados.

## Build e publicação

- **Web:** `flutter build web --release --no-tree-shake-icons`
- **Android:** `flutter build apk --release --no-tree-shake-icons`

O catálogo de ícones cria `IconData` dinamicamente, por isso o build precisa de `--no-tree-shake-icons`.

O workflow `.github/workflows/main.yml` executa a análise, os testes, o build web e o build Android. Em pushes para `main`, publica o site no Firebase Hosting e as regras do Firestore, e gera o APK com a respetiva tag.

## Voz e chaves

A chave `GROQ_API_KEY` só é usada no build Android. Não deve ser passada ao build web: `--dart-define` compila o valor no JavaScript público, por isso deixa de estar protegida. Por isso, na web o botão de voz fica desativado. Para oferecer voz e IA na web, seria preciso um backend que mantenha a chave do lado do servidor.

A configuração Firebase em `firebase_options.dart` é pública por desenho e não substitui a autenticação. O controlo de acesso é feito pelas regras do Firestore e pela autenticação.

## Estado

Versão atual: 1.2.1 (ver [RELEASE_NOTES.md](RELEASE_NOTES.md)).

Projeto pessoal, desenvolvido por Bruno Oliveira.
