# Lista priorizada de histórias do Ritmo

A ordem principal é Alta, Média e Baixa. Dentro de cada prioridade, as histórias estão agrupadas por área.

Os critérios, as notas e a estimativa completa constam no [arquivo de histórias](habit_tracker_user_stories.md).

## Alta

### Acesso e cadastro

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-01 | **Cadastrar perfil temporário** — Preencher nome, usuário, idade, país e senha abre uma rotina vazia com a saudação da conta. | `enhancement`, `priority: high` | 3 |
| HAB-02 | **Entrar na conta de demonstração** — Entrar com usuário demo e senha demo123 abre a tela Hoje. | `enhancement`, `priority: high` | 3 |
| HAB-03 | **Receber aviso de acesso inválido** — Com um campo vazio, a tela de entrada pede identificação e senha. | `bug`, `priority: high` | 2 |

### Tela inicial

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-04 | **Ver saudação personalizada** — Hoje mostra o primeiro nome do perfil ativo. | `enhancement`, `priority: high` | 2 |
| HAB-05 | **Acompanhar o progresso de hoje** — Hoje mostra o total concluído, o total cadastrado e a lista Para fazer hoje. | `enhancement`, `priority: high` | 5 |
| HAB-06 | **Rever hábitos concluídos** — O hábito marcado aparece em Concluídos na data local de hoje. | `enhancement`, `priority: high` | 3 |

### Tela de detalhes

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-24 | **Consultar o detalhe de um hábito** — Tocar no nome abre o detalhe certo, com descrição, categoria e frequência. | `enhancement`, `priority: high` | 3 |
| HAB-25 | **Registrar uma conclusão no detalhe** — Concluir hoje marca o dia local. Desmarcar hoje remove esse registro. | `enhancement`, `priority: high` | 3 |

### Dados persistentes

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-27 | **Retomar a sessão de demonstração** — A sessão ativa de demonstração abre os dados existentes neste navegador. | `enhancement`, `priority: high` | 3 |

### Menu de configurações

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-07 | **Abrir o menu principal** — O botão Menu aparece nas telas internas. | `enhancement`, `priority: high` | 2 |
| HAB-08 | **Abrir o perfil pelo menu** — Gerenciar perfil abre os dados da conta ativa e dá acesso ao formulário de edição. | `enhancement`, `priority: high` | 1 |
| HAB-09 | **Abrir a gestão de hábitos pelo menu** — Configurar hábitos abre a mesma tela que o botão Novo hábito. | `enhancement`, `priority: high` | 1 |
| HAB-10 | **Encerrar a sessão** — Confirmar a saída no menu volta aa tela de entrada. | `enhancement`, `priority: high` | 3 |

### Perfil

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-11 | **Consultar dados do perfil** — O perfil mostra nome, usuário, idade e país da conta aberta. | `enhancement`, `priority: high` | 2 |

### Gestão de hábitos

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-15 | **Adicionar um hábito** — Novo hábito abre um formulário com nome, categoria, cor e descrição. | `enhancement`, `priority: high` | 5 |

## Média

### Tela inicial

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-34 | **Explorar o guia inicial e atalhos** — Uma rotina vazia mostra onde criar um hábito e como marcar a conclusão. | `enhancement`, `priority: medium` | 2 |

### Dados persistentes

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-28 | **Manter preferências no navegador** — Recarregar a demonstração preserva tema, horários e hábitos selecionados. | `enhancement`, `priority: medium` | 3 |
| HAB-29 | **Preservar registros de atividade** — Marcar um hábito grava a data local junto do hábito. | `enhancement`, `priority: medium` | 3 |

### Integração com API externa

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-30 | **Consultar países e capitais** — A consulta ao Banco Mundial exibe país, sigla e capital quando disponível. | `enhancement`, `priority: medium` | 3 |
| HAB-31 | **Continuar com falha de consulta** — Em caso de erro ou demora, a tela identifica a lista local e oferece nova tentativa. | `bug`, `priority: medium` | 2 |

### Tela de configurações

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-32 | **Mudar para tema escuro** — Tema escuro muda as cores na hora. | `enhancement`, `priority: medium` | 2 |
| HAB-33 | **Encontrar opções de conta e alertas** — Configurações leva à edição do perfil e às preferências de lembretes. | `enhancement`, `priority: medium` | 2 |

### Notificações e lembretes

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-21 | **Ativar ou pausar lembretes** — Desativar e salvar suspende o aviso. | `enhancement`, `priority: medium` | 3 |
| HAB-22 | **Selecionar hábitos para lembretes** — Cada hábito pode ser escolhido separadamente. | `enhancement`, `priority: medium` | 3 |
| HAB-23 | **Programar três horários globais** — A tela aceita até três horários em formato de 24 horas. Posso deixar um horário em branco. | `enhancement`, `priority: medium` | 3 |

### Perfil

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-12 | **Editar dados do perfil** — Os campos do perfil aceitam edição. | `enhancement`, `priority: medium` | 3 |
| HAB-13 | **Salvar alterações do perfil** — Salvar mostra uma confirmação. Ao reabrir o perfil, vejo os valores que informei. | `enhancement`, `priority: medium` | 3 |
| HAB-14 | **Atualizar o nome na saudação** — Ao trocar Ana Martins por Alice Souza e salvar, Hoje e Menu passam a mostrar o nome atualizado. | `enhancement`, `priority: medium` | 1 |

### Gestão de hábitos

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-16 | **Remover um hábito** — Remover pede confirmação antes de excluir o hábito e seu histórico. | `enhancement`, `priority: medium` | 3 |
| HAB-17 | **Escolher a cor do hábito** — O seletor permite escolher cor na criação ou na edição. | `enhancement`, `priority: medium` | 2 |
| HAB-35 | **Editar hábito preservando histórico** — Editar abre os valores atuais. Salvar muda o hábito e mantém suas conclusões. | `enhancement`, `priority: medium` | 3 |

### Relatórios e progresso

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-18 | **Consultar relatório semanal** — O relatório cobre segunda a domingo e mostra as conclusões do período. | `enhancement`, `priority: medium` | 5 |
| HAB-19 | **Visualizar conclusões por dia** — O gráfico tem sete barras identificadas pelo dia, com contagem visível incluindo zero. | `enhancement`, `priority: medium` | 3 |
| HAB-20 | **Comparar concluídos e pendentes** — Cada hábito aparece com seu total concluído e pendente na semana. | `enhancement`, `priority: medium` | 3 |

## Baixa

### Tela de detalhes

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-26 | **Compartilhar um hábito e explorar outros** — Compartilhar oferece título e descrição ao navegador ou à área de transferência. | `enhancement`, `priority: low` | 2 |

### Menu de configurações

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-37 | **Definir permissões administrativas** — O documento de papéis diferencia administração e preferências pessoais. | `question`, `priority: low` | 2 |

### Notificações e lembretes

| ID | História e objetivo | Etiquetas | Pontos |
| --- | --- | --- | ---: |
| HAB-36 | **Segmentar novidades da rotina** — A prévia do envio lista somente quem marcou Novidades. | `enhancement`, `priority: low` | 3 |

## Tarefas das histórias maiores

- **HAB-05** — Modelar conclusões por dia local, calcular totais e refletir mudanças na lista.
- **HAB-15** — Validar o formulário, salvar cor e data de início, ligar o botão de inclusão à tela de gestão.
- **HAB-18** — Calcular o início da semana, totalizar conclusões e pendências e conferir o estado vazio.
