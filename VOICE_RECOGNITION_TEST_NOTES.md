# Teste temporario: reconhecimento de voz

## Problema identificado

A regressao apareceu nas alteracoes recentes do servico de voz:

- `onDevice: true` passou a exigir reconhecimento local, que pode nao estar disponivel no dispositivo.
- O callback chamava `stop()` para cada resultado, interrompendo o ciclo normal de reconhecimento.
- O stop manual podia devolver o texto antes de o pacote enviar o resultado final.
- As opcoes antigas do `speech_to_text` estavam deprecated na versao 7.3.0.

## Alteracoes aplicadas

Em `lib/services/voice_assistant_service.dart`:

- Usa `SpeechListenOptions` da API atual.
- Usa `onDevice: false` para permitir reconhecimento atraves do servico disponivel no dispositivo/rede.
- Mantem `listenFor` em 30 segundos.
- Mantem `pauseFor` em 2 segundos, para terminar apos uma pausa no discurso.
- Remove o `stop()` do callback de resultados.
- Aguarda o resultado final durante o stop manual, ate 3 segundos.
- Evita processar duas vezes o mesmo resultado quando o stop e manual.
- Usa `debugPrint` para erros de reconhecimento.

## Testes recomendados no dispositivo

1. Tocar no botao do microfone.
2. Dizer uma frase curta em portugues e ficar em silencio.
3. Confirmar que termina sozinho apos aproximadamente 2 segundos.
4. Confirmar que o texto reconhecido e processado pelo assistente.
5. Repetir e parar manualmente enquanto se fala.
6. Confirmar que o texto parcial/final nao e perdido e nao e processado duas vezes.
7. Testar sem ligacao de rede, se aplicavel, para verificar o comportamento de erro.

## Validacao local

- `flutter analyze lib/services/voice_assistant_service.dart lib/widgets/voice_fab.dart`: passou sem issues.
- `flutter test`: o teste smoke existente falha por falta de `Firebase.initializeApp()` antes de construir o app; nao esta relacionado com esta alteracao.

Este ficheiro e temporario e pode ser removido depois dos testes.
