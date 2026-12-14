# Ritmo · Rastreador de hábitos

Entrega dos laboratórios de histórias de usuário, esboços, cadastro, login, tela inicial, detalhes, persistência, integração de API, configurações e notificações da opção A (Flutter). Ritmo é um rastreador de hábitos diários.

## Executar o aplicativo Flutter

Com Flutter 3.50 ou mais recente, execute na raiz do repositório.

```sh
flutter pub get
flutter run -d chrome
```

Entre com **testuser** e **password123**, as credenciais do laboratório, ou com **demo** e **demo123**. Também é possível cadastrar um perfil fictício, escolher hábitos iniciais e entrar depois com o usuário e a senha que você cadastrou.

Na tela **Hoje**, toque no título de um hábito para ver a descrição, a frequência e a situação do dia. Use **Voltar para Hoje** para retornar à lista ou registre a conclusão pelo próprio detalhe. Na lista, também é possível marcar a caixa ou deslizar um hábito pendente para a direita.

Use **Novo hábito** ou **Configurar hábitos** no menu lateral para abrir o formulário. Informe o nome, escolha uma cor e, se quiser, adicione uma descrição. A lista de hábitos cadastrados permite excluir itens pendentes ou concluídos.

[Repositório para envio](https://github.com/leonardonadson/habit_tracker) · [Captura da tela inicial](evidencias/home-screen-evidence.png)

[Validação do cadastro e perfil temporário](evidencias/signup_screen_evidence.png) · [Validação do login de demonstração](evidencias/login_screen_evidence.png)

[Navegação de Hoje para detalhes](evidencias/evidence-detail-navigation.jpg) · [Tela de detalhes](evidencias/evidence-detail-screen.png) · [Configuração de hábitos](evidencias/evidence-habit-configuration.png)

## Verificar a persistência

O aplicativo Flutter usa `SharedPreferences` para guardar o perfil, a sessão e a rotina de cada conta no dispositivo. A rotina inclui títulos, descrições, cores e conclusões por data local. Ao sair, a sessão é encerrada e a rotina fica disponível para o próximo login.

Adicione um hábito com uma cor, marque-o como concluído e recarregue a página. Confira a cor e a conclusão em **Hoje**. No Chrome, abra **Application → Local storage** e procure pelas chaves `ritmo.account`, `ritmo.routine` e `ritmo.session`.

[Código da persistência](lib/ritmo_storage.dart) · [Armazenamento local](evidencias/evidence-persistence.png) · [Tela integrada à persistência](evidencias/evidence-integrateScreen-persistence.png)

## Consultar países no cadastro

Em **Criar uma conta**, abra a seta ao lado de **País**. O aplicativo consulta a API v2 do Banco Mundial e exibe nomes, siglas e capitais quando disponíveis. A busca aceita país, sigla ou capital. Tocar em um resultado preenche o campo **País** e preserva os demais campos do cadastro.

Se o serviço estiver indisponível, o seletor identifica a lista local e permite tentar novamente. O campo **País** também aceita digitação manual. O Banco Mundial é uma das APIs sugeridas no laboratório de entrega e já serve à consulta no protótipo. [Documentação do Banco Mundial](https://datahelpdesk.worldbank.org/knowledgebase/articles/898590-country-api-queries)

[Código da consulta GET](lib/country_list.dart) · [Captura do código](evidencias/evidence-fetch-apiData.png) · [Dados exibidos no cadastro](evidencias/evidence-api-ux.png)

## Usar o menu de configurações

Abra o ícone de menu em **Hoje** para ver a saudação da conta e acessar **Configurar hábitos**, **Informações pessoais**, **Relatórios**, **Notificações** e **Sair da conta**.

## Testar notificações

Em **Notificações**, ative os lembretes, selecione os hábitos e escolha até um horário por período do dia. Toque em **Salvar lembretes** e autorize as notificações quando o sistema pedir. Use **Enviar notificação de teste** para conferir a entrega. Desative os lembretes e salve para cancelar os horários cadastrados.

No Android, o sistema agenda os avisos locais e pode ajustar a entrega para economizar bateria. No Chrome para desktop, autorize as notificações do site e mantenha a aba aberta para receber os avisos agendados.

Capturas do laboratório no Chrome. [Configuração dos lembretes](evidencias/evidence-notifications-settings.png) · [Envio da notificação de teste](evidencias/evidence-notifications-test.png)

Escolha **Sair da conta** e confirme para voltar à tela de entrada. Ao entrar novamente, a rotina e as preferências da conta continuam disponíveis.

[Código do menu](lib/settings_drawer.dart) · [Captura do menu](evidencias/evidence-menu.png)

## Editar o perfil e consultar relatórios

Em **Informações pessoais**, edite nome, usuário, idade e país. O seletor de países consulta o Banco Mundial e o controle de idade permite ajustar o valor sem digitar. Salve o perfil e volte a **Hoje** para conferir a saudação. Trocar o usuário de entrada mantém a rotina, as conclusões e as preferências da conta.

Em **Relatórios**, a tabela cruza os hábitos cadastrados com os registros reais de segunda a domingo. Deslize a tabela na horizontal em telas estreitas.

[Código da tela de perfil](lib/personal_info_screen.dart) · [Código do relatório](lib/reports_screen.dart) · [Captura da tela de configurações](evidencias/evidence-settings-screen.png)

## Abrir o protótipo web

As [histórias de usuário estão em Markdown](habit_tracker_user_stories.md). Abra a [prancha](index.html) no navegador e selecione **Abrir protótipo** para testar uma rotina preenchida ou **Testar tela de entrada** para iniciar pelo acesso.

Use **Entrar com conta de demonstração** ou informe usuário **demo** e senha **demo123**. Para testar uma rotina vazia, use **Criar uma conta** com dados fictícios. O cadastro é temporário e se encerra ao sair, conforme o laboratório Flutter. A conta de demonstração mantém os dados no navegador. Os avisos de horários são demonstrados com o protótipo aberto.

## Preparação para publicação

A ficha do Ritmo reúne as descrições da loja, o ícone, as capturas e o vídeo. O mesmo documento descreve como gerar os pacotes Android e iOS. [Ficha da loja e preparação dos pacotes](publicacao/README.md)

## Histórias e planejamento

| Arquivo | Conteúdo |
| --- | --- |
| [habit_tracker_user_stories.md](habit_tracker_user_stories.md) | Personas, histórias, critérios de aceitação, pontos e notas |
| [issue_template.md](issue_template.md) | Modelo editável de história |
| [product_backlog.md](product_backlog.md) | Histórias ordenadas por prioridade e agrupadas por funcionalidade |
| [quadro.md](quadro.md) | Triagem das 23 histórias dos exercícios 2 a 8, situação e etiquetas |
| [Tarefas no GitHub](https://github.com/leonardonadson/habit_tracker/issues) | Histórias dos exercícios 2 a 8 |

## Evidências para o questionário

| Pergunta | Arquivo |
| --- | --- |
| 1 · Notificações | [userstories-notifications-evidence.png](evidencias/userstories-notifications-evidence.png) |
| 2 · Tela de detalhes | [userStories-detailScreen-evidence.png](evidencias/userStories-detailScreen-evidence.png) |
| 3 · Tela inicial | [userStories-homeScreen-evidence.png](evidencias/userStories-homeScreen-evidence.png) |
| 4 e 12 · Repositório público | [leonardonadson/habit_tracker](https://github.com/leonardonadson/habit_tracker) |
| 5 · Esboços de tela | [figma-evidence.png](evidencias/figma-evidence.png) |
| 6 · Tela de configurações | [userstories-settingscreen-evidence.png](evidencias/userstories-settingscreen-evidence.png) |
| 7 · Menu de configurações | [userstories-menusettings-evidence.png](evidencias/userstories-menusettings-evidence.png) |
| 8 · Arquivo de histórias | [habit_tracker_user_stories.md](habit_tracker_user_stories.md) |
| 9 · API externa | [userStories-externalAPI-evidence.png](evidencias/userStories-externalAPI-evidence.png) |
| 10 · Acesso e cadastro | [userstories-login-registration-evidence.png](evidencias/userstories-login-registration-evidence.png) |
| 11 · Dados persistentes | [userStories-persistent-evidence.png](evidencias/userStories-persistent-evidence.png) |

As capturas das histórias foram tiradas do Markdown para anexar ao questionário. Os nomes na tabela seguem o questionário. [figma-evidence1.png](evidencias/figma-evidence1.png) e [figma-evidence2.png](evidencias/figma-evidence2.png) seguem o agrupamento de telas do PDF.

## Telas e fluxos

| Tela | O que verificar |
| --- | --- |
| Entrada e cadastro | Alternar formulários, testar credenciais inválidas e cadastrar um perfil temporário |
| Tela inicial | Conferir saudação, itens do dia, concluídos, guia e botão de adicionar |
| Detalhe do hábito | Consultar a meta, marcar ou desmarcar hoje, editar e compartilhar |
| Menu e confirmação de saída | Abrir as áreas de gestão e confirmar a saída |
| Meu perfil e configurações | Editar nome, usuário, idade e país, salvar e trocar o tema |
| Configurar hábitos | Adicionar, editar e remover um hábito e escolher cor |
| Relatório semanal | Conferir as barras de segunda a domingo e o resumo de concluídos e pendentes |
| Notificações | Ativar alertas, selecionar hábitos e ajustar horários de manhã, tarde e noite |
| Dados locais | Conferir o que fica salvo após recarregar |
| Consulta de países | Atualizar a lista de países e enviar a opção selecionada ao perfil |

## Referências

O nome **Ritmo** remete à repetição ao longo dos dias. A pesquisa na Play Store considerou dois exemplos de combinação entre rotinas, lembretes e progresso. [Loop Habit Tracker](https://play.google.com/store/apps/details?id=org.isoron.uhabits) · [HabitNow](https://play.google.com/store/apps/details?id=com.habitnow)

A consulta de países usa a API v2 do Banco Mundial. Em caso de falha, a tela identifica a amostra de reserva e mantém a edição manual do campo. [Documentação do Banco Mundial](https://datahelpdesk.worldbank.org/knowledgebase/articles/898590-country-api-queries)
