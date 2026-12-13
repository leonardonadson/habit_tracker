# Histórias de usuário do Ritmo

Ritmo · Flutter

## Cenários de uso

Ana está montando uma rotina com três hábitos. Bruno já tem uma rotina e quer entender em que dias costuma deixar algum compromisso pendente. São perfis de referência para os testes.

## Escopo e prioridade

HAB-01 a HAB-23 seguem os exercícios 2 a 8 da opção Flutter. O primeiro ciclo começa pelo acesso, navegação e registro diário. O perfil criado na demonstração dura até a saída. A conta demo permite testar o retorno aos dados salvos. HAB-36 e HAB-37 ficam para uma versão com administração de usuários.

Alta indica o fluxo principal, média cobre a próxima etapa e baixa fica para depois. Os pontos estimam o esforço.

## Acesso e cadastro

### HAB-01 · Cadastrar perfil temporário

Como Ana, quero abrir uma rotina só minha para começar com os hábitos que fazem sentido pra mim.

**Aceite**

- Preencher nome, usuário, idade, país e senha abre uma rotina vazia com a saudação da conta.
- Se eu deixar um campo vazio ou informar idade fora de 1 a 120, o cadastro fica na tela com um aviso.

Alta · 3 pts · `enhancement` · `priority: high`

### HAB-02 · Entrar na conta de demonstração

Quero abrir uma rotina preenchida para testar o app antes de montar a minha.

**Aceite**

- Entrar com usuário demo e senha demo123 abre a tela Hoje.
- Criar uma conta abre o cadastro a partir da tela de entrada.

Alta · 3 pts · `enhancement` · `priority: high`

O acesso depois de sair usa as credenciais padrão, conforme a opção Flutter.

### HAB-03 · Receber aviso de acesso inválido

Quando eu errar a senha ou deixar um campo vazio, quero saber como tentar de novo.

**Aceite**

- Com um campo vazio, a tela de entrada pede identificação e senha.
- Uma combinação incorreta mostra um aviso no formulário. Em seguida, ainda posso entrar com a combinação certa.

Alta · 2 pts · `bug` · `priority: high`

## Tela inicial

### HAB-04 · Ver saudação personalizada

Como Ana, quero ver meu nome ao abrir o Ritmo para confirmar que estou no meu perfil.

**Aceite**

- Hoje mostra o primeiro nome do perfil ativo.
- Depois de trocar Ana por Alice no perfil, Hoje passa a mostrar “Olá, Alice!”.

Alta · 2 pts · `enhancement` · `priority: high`

### HAB-05 · Acompanhar o progresso de hoje

De manhã, quero saber o que ainda tenho pra fazer sem precisar abrir cada hábito.

**Aceite**

- Hoje mostra o total concluído, o total cadastrado e a lista Para fazer hoje.
- Marcar “Ler 10 páginas” tira o item dos pendentes e aumenta o total em um.
- Ao virar o dia, a conclusão fica no histórico da data anterior.

Alta · 5 pts · `enhancement` · `priority: high`

### HAB-06 · Rever hábitos concluídos

Depois de terminar um hábito, quero conferir se ele ficou registrado no dia certo.

**Aceite**

- O hábito marcado aparece em Concluídos na data local de hoje.
- Desmarcar devolve o item a Para fazer hoje.
- Com a lista vazia, vejo que ainda não concluí nenhum hábito.

Alta · 3 pts · `enhancement` · `priority: high`

### HAB-34 · Explorar o guia inicial e atalhos

Na primeira vez, quero saber como registrar o primeiro hábito sem ler um tutorial longo.

**Aceite**

- Uma rotina vazia mostra onde criar um hábito e como marcar a conclusão.
- Entendi dispensa o aviso. Ver relatório continua acessível.

Média · 2 pts · `enhancement` · `priority: medium`

## Tela de detalhes

### HAB-24 · Consultar o detalhe de um hábito

Antes de marcar um hábito, quero conferir qual era a meta que defini.

**Aceite**

- Tocar no nome abre o detalhe certo, com descrição, categoria e frequência.
- O detalhe indica o estado de hoje e permite abrir a edição.

Alta · 3 pts · `enhancement` · `priority: high`

### HAB-25 · Registrar uma conclusão no detalhe

Se eu concluir um hábito pelo detalhe, quero que o registro apareça em Hoje e no relatório.

**Aceite**

- Concluir hoje marca o dia local. Desmarcar hoje remove esse registro.
- A lista e os totais da semana refletem a mudança.

Alta · 3 pts · `enhancement` · `priority: high`

### HAB-26 · Compartilhar um hábito e explorar outros

Quero mandar a descrição de um hábito para alguém que pediu minha rotina.

**Aceite**

- Compartilhar oferece título e descrição ao navegador ou à área de transferência.
- Continuo no mesmo hábito e posso abrir outro item da lista.

Baixa · 2 pts · `enhancement` · `priority: low`

## Dados persistentes

### HAB-27 · Retomar a sessão de demonstração

Quero retomar a rotina de demonstração depois de fechar e reabrir o navegador.

**Aceite**

- A sessão ativa de demonstração abre os dados existentes neste navegador.
- Depois de sair, abrir uma tela interna pede identificação.

Alta · 3 pts · `enhancement` · `priority: high`

Descrever a diferença entre cadastro temporário e conta de demonstração.

### HAB-28 · Manter preferências no navegador

Se eu preferir modo escuro e lembretes à noite, quero encontrar essas escolhas no próximo acesso.

**Aceite**

- Recarregar a demonstração preserva tema, horários e hábitos selecionados.
- Dados locais resume o tema e se os alertas estão ativos.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-29 · Preservar registros de atividade

Quero que os registros de hoje continuem disponíveis quando eu abrir o relatório amanhã.

**Aceite**

- Marcar um hábito grava a data local junto do hábito.
- Recarregar mantém o registro. O relatório inclui a data na semana correta.

Média · 3 pts · `enhancement` · `priority: medium`

## Integração com API externa

### HAB-30 · Consultar países e capitais

Ao preencher meu país, quero consultar uma lista em vez de adivinhar como o nome foi escrito.

**Aceite**

- A consulta ao Banco Mundial exibe país, sigla e capital quando disponível.
- Escolher Brasil preenche País e preserva as outras edições feitas no perfil.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-31 · Continuar com falha de consulta

Se a consulta ao país falhar, quero terminar de editar meu perfil mesmo assim.

**Aceite**

- Em caso de erro ou demora, a tela identifica a lista local e oferece nova tentativa.
- Ainda posso preencher o país manualmente.

Média · 2 pts · `bug` · `priority: medium`

## Menu de configurações

### HAB-07 · Abrir o menu principal

Quero abrir o menu de onde estiver para achar meu perfil, os lembretes e a saída.

**Aceite**

- O botão Menu aparece nas telas internas.
- O menu dá acesso a hábitos, relatório, perfil, notificações, configurações, dados locais e saída.

Alta · 2 pts · `enhancement` · `priority: high`

### HAB-08 · Abrir o perfil pelo menu

Quando eu precisar trocar meus dados, quero chegar ao perfil pelo menu.

**Aceite**

- Gerenciar perfil abre os dados da conta ativa e dá acesso ao formulário de edição.

Alta · 1 pts · `enhancement` · `priority: high`

### HAB-09 · Abrir a gestão de hábitos pelo menu

Quero achar minha lista de hábitos pelo menu para mexer na rotina sem voltar para Hoje.

**Aceite**

- Configurar hábitos abre a mesma tela que o botão Novo hábito.
- A tela mostra o formulário e os hábitos já cadastrados.

Alta · 1 pts · `enhancement` · `priority: high`

### HAB-10 · Encerrar a sessão

Ao terminar no computador compartilhado, quero sair da conta para encerrar meu acesso.

**Aceite**

- Confirmar a saída no menu volta aa tela de entrada.
- Tentar voltar a uma tela interna após sair pede acesso novamente.

Alta · 3 pts · `enhancement` · `priority: high`

### HAB-37 · Definir permissões administrativas

Como responsável pelo produto, quero saber quem pode alterar regras gerais sem mexer nas escolhas de cada conta.

**Aceite**

- O documento de papéis diferencia administração e preferências pessoais.
- O acesso às ações administrativas depende do papel definido.

Baixa · 2 pts · `question` · `priority: low`

Planejado para uma versão com autenticação de serviço.

## Tela de configurações

### HAB-32 · Mudar para tema escuro

À noite, quero escurecer a tela sem sair do que estou fazendo.

**Aceite**

- Tema escuro muda as cores na hora.
- Ao reabrir na mesma conta, o tema escolhido continua ativo.

Média · 2 pts · `enhancement` · `priority: medium`

### HAB-33 · Encontrar opções de conta e alertas

Quero achar os ajustes de conta e de lembretes no mesmo lugar.

**Aceite**

- Configurações leva à edição do perfil e às preferências de lembretes.
- Posso ajustar novidades e promoções sem mudar os horários.

Média · 2 pts · `enhancement` · `priority: medium`

## Notificações e lembretes

### HAB-21 · Ativar ou pausar lembretes

Em dias corridos, quero pausar os lembretes e recuperar os mesmos horários depois.

**Aceite**

- Desativar e salvar suspende o aviso.
- Ao reativar, os horários e hábitos selecionados continuam preenchidos.

Média · 3 pts · `enhancement` · `priority: medium`

O protótipo apresenta avisos com a página aberta.

### HAB-22 · Selecionar hábitos para lembretes

Quero um lembrete pra caminhar sem receber aviso de todo hábito que cadastrei.

**Aceite**

- Cada hábito pode ser escolhido separadamente.
- No horário, o aviso da página aberta cita só hábitos selecionados que ainda estão pendentes.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-23 · Programar três horários globais

Quero lembrar de alguns hábitos de manhã, depois do almoço e à noite.

**Aceite**

- A tela aceita até três horários em formato de 24 horas. Posso deixar um horário em branco.
- Em horário ativo, o protótipo aberto exibe um aviso para os hábitos pendentes selecionados.

Média · 3 pts · `enhancement` · `priority: medium`

Horários iguais produzem um só aviso no minuto.

### HAB-36 · Segmentar novidades da rotina

Antes de avisar sobre uma novidade, quero confirmar quem aceitou receber esse tipo de mensagem.

**Aceite**

- A prévia do envio lista somente quem marcou Novidades.
- Lembretes, novidades e promoções são escolhas independentes.

Baixa · 3 pts · `enhancement` · `priority: low`

Planejado para uma versão com serviço de envios e perfis administrativos.

## Perfil

### HAB-11 · Consultar dados do perfil

Quero conferir os dados que usei no cadastro antes de mudar qualquer coisa.

**Aceite**

- O perfil mostra nome, usuário, idade e país da conta aberta.

Alta · 2 pts · `enhancement` · `priority: high`

### HAB-12 · Editar dados do perfil

Quero corrigir meu país e meu nome sem fazer outro cadastro.

**Aceite**

- Os campos do perfil aceitam edição.
- Se eu deixar o nome em branco ou informar idade inválida, o formulário mostra o aviso e mantém o que digitei.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-13 · Salvar alterações do perfil

Quero encontrar meu perfil atualizado quando voltar à tela depois de salvar.

**Aceite**

- Salvar mostra uma confirmação. Ao reabrir o perfil, vejo os valores que informei.
- O perfil da demonstração também é recuperado depois de reabrir o navegador.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-14 · Atualizar o nome na saudação

Se eu mudar meu nome, quero vê-lo atualizado na saudação para saber que salvou.

**Aceite**

- Ao trocar Ana Martins por Alice Souza e salvar, Hoje e Menu passam a mostrar o nome atualizado.

Média · 1 pts · `enhancement` · `priority: medium`

## Gestão de hábitos

### HAB-15 · Adicionar um hábito

Quero incluir “Alongar de manhã” para lembrar desse compromisso na minha rotina.

**Aceite**

- Novo hábito abre um formulário com nome, categoria, cor e descrição.
- Ao salvar, o hábito entra em Para fazer hoje. Sem nome, o formulário continua aberto.

Alta · 5 pts · `enhancement` · `priority: high`

### HAB-16 · Remover um hábito

Quero remover da lista um hábito que deixei de praticar.

**Aceite**

- Remover pede confirmação antes de excluir o hábito e seu histórico.
- Cancelar mantém o hábito. Confirmar também tira o item da lista de lembretes.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-17 · Escolher a cor do hábito

Quero dar cores diferentes a “Ler 10 páginas” e “Caminhar 20 min” para distingui-los de relance.

**Aceite**

- O seletor permite escolher cor na criação ou na edição.
- A cor salva aparece junto do nome e da categoria.

Média · 2 pts · `enhancement` · `priority: medium`

### HAB-35 · Editar hábito preservando histórico

Quero renomear “Caminhar 20 min” quando minha meta aumentar, mantendo o que já registrei.

**Aceite**

- Editar abre os valores atuais. Salvar muda o hábito e mantém suas conclusões.
- Cancelar preserva os dados anteriores.

Média · 3 pts · `enhancement` · `priority: medium`

## Relatórios e progresso

### HAB-18 · Consultar relatório semanal

No domingo, quero rever como foi a semana para decidir se preciso ajustar minha rotina.

**Aceite**

- O relatório cobre segunda a domingo e mostra as conclusões do período.
- Pendências contam só até hoje e a partir da criação de cada hábito.

Média · 5 pts · `enhancement` · `priority: medium`

### HAB-19 · Visualizar conclusões por dia

Quero comparar os dias da semana para perceber em quais costumo registrar mais hábitos.

**Aceite**

- O gráfico tem sete barras identificadas pelo dia, com contagem visível incluindo zero.
- Registrar uma conclusão hoje altera a barra correspondente.

Média · 3 pts · `enhancement` · `priority: medium`

### HAB-20 · Comparar concluídos e pendentes

Quero saber o que ficou pendente em cada hábito, além do que já concluí.

**Aceite**

- Cada hábito aparece com seu total concluído e pendente na semana.
- Se eu ainda não tiver hábitos, o relatório mostra o estado vazio.

Média · 3 pts · `enhancement` · `priority: medium`
