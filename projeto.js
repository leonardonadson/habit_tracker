const projeto = {
  id: "habitos",
  nome: "Ritmo",
  logo: "✓",
  trilha: "Opção A · Flutter",
  arquivos: [
    ["Histórias de usuário", "habit_tracker_user_stories.md"],
    ["Lista de prioridades", "product_backlog.md"],
    ["Quadro de triagem", "quadro.md"],
    ["Guia da entrega", "README.md"]
  ],
  nomes: {
    login: "Entrada", cadastro: "Cadastro", inicio: "Tela inicial", detalhe: "Detalhe do hábito",
    dados: "Dados locais", api: "Consulta de países", menu: "Menu", ajustes: "Configurações",
    alertas: "Notificações", perfil: "Meu perfil", configurar: "Configurar hábitos",
    relatorios: "Relatório semanal", sair: "Confirmação de saída"
  },
  grupos: [
    ["Acesso, hábitos e persistência", ["login", "cadastro", "inicio", "detalhe", "dados"]],
    ["Integração, menu e preferências", ["api", "menu", "ajustes", "alertas"]],
    ["Gestão, análise e saída", ["perfil", "configurar", "relatorios", "sair"]]
  ],
  fluxos: [
    "Entrada e cadastro levam à tela inicial. A conta de demonstração abre uma rotina preenchida.",
    "Abra um hábito na tela inicial para registrar hoje. Use Novo hábito para configurar outro.",
    "Pelo menu, acesse a lista de hábitos, o relatório semanal, o perfil, as configurações ou as notificações.",
    "No perfil, abra a consulta de países para usar um resultado no formulário.",
    "Saia pelo menu para voltar à tela de entrada. O histórico local da demonstração reaparece no próximo acesso."
  ]
};
