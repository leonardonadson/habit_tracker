# Ritmo na Google Play

## Ficha da loja

**Nome** · Ritmo

**Descrição curta** · Organize hábitos, acompanhe seu progresso e receba lembretes diários.

O Ritmo reúne sua rotina em uma lista que se renova a cada dia. Cadastre hábitos com nome, descrição e cor, veja o que está pendente e marque cada atividade conforme a conclui. O histórico fica no dispositivo para você acompanhar a rotina ao longo do tempo.

Use o relatório semanal para consultar suas conclusões e escolher o que deseja ajustar. Configure lembretes nos períodos da manhã, tarde e noite e selecione quais hábitos devem aparecer nos avisos. O aplicativo inclui uma conta de demonstração para quem quiser conhecer os recursos antes de cadastrar a própria rotina.

**Palavras-chave** · hábitos diários, rotina, rastreador de hábitos, metas pessoais, lembretes, relatório semanal, produtividade

## Mídia

| Arquivo | Conteúdo |
| --- | --- |
| [icone.png](icone.png) | Ícone da ficha em PNG, 512 × 512 px |
| [destaque.png](destaque.png) | Imagem de destaque, 1024 × 500 px |
| [01-entrada.png](capturas/01-entrada.png) | Acesso e conta de demonstração |
| [02-hoje.png](capturas/02-hoje.png) | Rotina do dia e progresso |
| [03-menu.png](capturas/03-menu.png) | Menu de configuração |
| [04-relatorios.png](capturas/04-relatorios.png) | Relatório semanal |
| [05-notificacoes.png](capturas/05-notificacoes.png) | Seleção de hábitos e horários dos lembretes |
| [demonstracao.mp4](demonstracao.mp4) | Vídeo de 20 segundos com a rotina, o relatório e os lembretes |

As capturas do laboratório foram feitas na versão Flutter Web em formato de telefone, com 1080 × 1920 px. O MP4 é o arquivo para revisão. A ficha da Google Play recebe o vídeo promocional por link do YouTube. [Requisitos de mídia da Google Play](https://support.google.com/googleplay/android-developer/answer/9866151)

## Preparação do aplicativo

O Android usa `com.leonardonadson.habit_tracker` e o iOS usa `com.leonardonadson.ritmo`. A versão inicial é `1.0.0+1`, definida em `pubspec.yaml`. Os dois projetos nativos incluem o ícone do Ritmo e uma tela de abertura na cor do aplicativo. A consulta de países usa HTTPS. Os lembretes usam a autorização de notificações do sistema.

No Android, a compilação de produção lê a chave de upload de `android/key.properties` quando esse arquivo está presente. Preencha `storeFile`, `storePassword`, `keyAlias` e `keyPassword` com os valores da chave da conta de publicação. Um caminho relativo em `storeFile` parte de `android/`.

```sh
flutter build appbundle --release
```

O artefato fica em `build/app/outputs/bundle/release/app.aab`. Para enviar à Google Play, gere o pacote com a chave de upload e configure a ficha e a trilha de testes na Play Console. [Compilação e assinatura Android no Flutter](https://docs.flutter.dev/deployment/android)

No macOS, abra `ios/Runner.xcworkspace` no Xcode, selecione a equipe de assinatura do Apple Developer e gere o arquivo para distribuição. A autorização de alertas e a tela de abertura podem ser verificadas com `flutter run` em um simulador iOS.

```sh
flutter build ipa --release
```

O envio para o TestFlight ou a App Store depende da conta no App Store Connect. [Compilação e assinatura iOS no Flutter](https://docs.flutter.dev/deployment/ios)
