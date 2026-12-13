"use strict";

const root = document.querySelector("#raiz");
const params = new URLSearchParams(location.search);
const wire = params.has("wire");
const habits = projeto.id === "habitos";
const proto = params.has("app") || wire;
const key = "laboratorio-" + projeto.id + "-";
const encode = encodeURIComponent;
const esc = (value = "") => String(value).replace(/[&<>"']/g, char =>
  ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[char]);
const dateKey = date => [date.getFullYear(), date.getMonth() + 1, date.getDate()]
  .map(part => String(part).padStart(2, "0")).join("-");
const now = wire ? new Date(2026, 11, 13, 12) : new Date();
const weekDays = ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"];
const demo = { id: "demo", name: habits ? "Ana Martins" : "Lia Costa", username: "demo", email: "demo@exemplo.com", age: 26, country: "Brasil" };
const reflectionsEndpoint = "https://dummyjson.com/quotes/random";
const countriesEndpoint = "https://api.worldbank.org/v2/country?format=json&per_page=400";
const localQuote = { quote: "Há tempo para recomeçar em cada respiração.", author: "Entreato" };
const localCountries = [
  { name: "Brasil", code: "BR", capital: "Brasília" },
  { name: "Portugal", code: "PT", capital: "Lisboa" },
  { name: "Argentina", code: "AR", capital: "Buenos Aires" },
  { name: "Chile", code: "CL", capital: "Santiago" }
];
const exercises = [
  { id: "respiracao", title: "Respiração consciente", tag: "Calma", minutes: 10, image: "nascente.jpg",
    description: "Volte a atenção ao ritmo natural da respiração. Uma prática para criar uma pausa entre as atividades do dia.",
    steps: ["Sente-se com as costas apoiadas e relaxe os ombros.", "Inspire pelo nariz em um ritmo confortável.", "Observe o ar saindo e retome a atenção quando a mente divagar."] },
  { id: "corpo", title: "Escaneamento corporal", tag: "Relaxamento", minutes: 15, image: "floresta.jpg",
    description: "Perceba as sensações do corpo, dos pés à cabeça, em uma pausa guiada pela atenção.",
    steps: ["Deite-se ou encontre uma posição confortável.", "Observe os pontos de contato dos pés e das pernas.", "Percorra o tronco, os ombros e o rosto lentamente."] },
  { id: "pausa", title: "Pausa ao entardecer", tag: "Atenção", minutes: 5, image: "serra.jpg",
    description: "Reserve alguns minutos para observar o ambiente e encerrar o dia com atenção.",
    steps: ["Escolha um lugar tranquilo.", "Escute os sons próximos por alguns instantes.", "Observe a respiração e volte devagar ao que estava fazendo."] }
];

function read(storage, name, fallback) {
  try { return JSON.parse(storage.getItem(key + name)) ?? fallback; }
  catch { return fallback; }
}
function store(storage, name, value) {
  if (value === null) storage.removeItem(key + name);
  else storage.setItem(key + name, JSON.stringify(value));
}
function monday(date) {
  const first = new Date(date);
  first.setDate(first.getDate() - (first.getDay() + 6) % 7);
  return first;
}
function offset(date, days) {
  const next = new Date(date);
  next.setDate(next.getDate() + days);
  return next;
}
function sampleState() {
  const routine = [
    { id: "agua", title: "Beber água", category: "Bem-estar", note: "Tomar um copo de água no começo do dia.", color: "#5e9281", done: [1, 2, 4, 5] },
    { id: "leitura", title: "Ler 10 páginas", category: "Aprendizado", note: "Separe um livro e leia em um lugar tranquilo.", color: "#c99753", done: [0, 1, 3, 4, 5] },
    { id: "caminhada", title: "Caminhar 20 min", category: "Movimento", note: "Faça uma caminhada leve no seu ritmo.", color: "#8675b0", done: [0, 3] }
  ];
  return {
    theme: "claro", guide: false, notices: true, updates: false, promotions: false,
    times: ["08:00", "13:00", "19:30"],
    routines: routine.map(({ done, ...item }, index) => ({ ...item, done: [
      ...done.map(day => dateKey(offset(now, -day - 1))), ...(index === 0 ? [dateKey(now)] : [])
    ] })),
    followed: ["agua", "leitura"], favorites: ["corpo", "pausa"],
    reminders: [{ id: "first", date: dateKey(offset(now, 2)), time: "19:30" }],
    log: [{ date: dateKey(offset(now, -1)), title: "Respiração consciente", minutes: 10 }],
    delivered: []
  };
}
function freshState(withSamples) {
  const sample = sampleState();
  return withSamples ? sample : { ...sample, routines: [], followed: [], favorites: [], reminders: [], log: [] };
}

let account = wire ? demo : read(sessionStorage, "visit", null) || read(localStorage, "session", null);
let state = freshState(wire || account?.id === "demo");
if (params.has("demo") && !wire) {
  if (!account) {
    account = read(localStorage, "profile-demo", demo);
    store(localStorage, "session", account);
  }
  const next = new URL(location.href);
  next.searchParams.delete("demo");
  history.replaceState(null, "", next);
}
if (account && !wire) state = read(dataStorage(account), "dados-" + account.id, freshState(account.id === "demo"));

document.body.dataset.projeto = projeto.id;
document.body.classList.toggle("wire", wire);
document.title = projeto.nome + " · " + (proto ? "Protótipo" : "Wireframes");

let message = null;
let tab = "sobre";
let reminderDate = wire ? dateKey(offset(now, 2)) : "";
let reminderTime = "20:44";
let monthCursor = new Date(now.getFullYear(), now.getMonth(), 1);
let api = { loading: false, error: false, live: false, countries: localCountries, quote: localQuote };
let countrySelected = "";
let practiceTimer = null;

function persist() {
  if (wire || !account) return;
  store(dataStorage(account), "dados-" + account.id, state);
}
function dataStorage(profile) {
  return profile.id.startsWith("visit-") ? sessionStorage : localStorage;
}
function route() {
  const [name, rawId] = location.hash.slice(1).split("/");
  const page = wire ? params.get("tela") : name || (account ? "inicio" : "login");
  const safePage = Object.hasOwn(projeto.nomes, page) ? page : "inicio";
  return {
    page: account || ["login", "cadastro", "api"].includes(safePage) ? safePage : "login",
    id: decodeId(rawId)
  };
}
function decodeId(rawId) {
  try { return decodeURIComponent(rawId || ""); }
  catch { return ""; }
}
function href(page, id = "") {
  if (wire) return "?wire=1&tela=" + encode(page);
  return "#" + page + (id ? "/" + encode(id) : "");
}
function go(page, id) {
  const target = href(page, id);
  if (wire) location.href = target;
  else if (location.hash === target) renderApp();
  else location.hash = target;
}
function button(text, action, cls = "", id = "") {
  return `<button class="button ${cls}" type="button" data-action="${action}" data-id="${esc(id)}">${text}</button>`;
}
function link(text, page, cls = "", id = "") {
  return `<a class="button ${cls}" href="${href(page, id)}">${text}</a>`;
}
function row(icon, text, page) {
  return `<a class="row action" href="${href(page)}"><span class="row-icon" aria-hidden="true">${icon}</span><span class="row-main"><strong>${text}</strong></span><span class="row-arrow" aria-hidden="true">›</span></a>`;
}
function field(label, name, type = "text", value = "", attrs = "") {
  return `<label class="field">${label}<input name="${name}" type="${type}" value="${esc(value)}" ${attrs}></label>`;
}
function title(head, copy) {
  return `<h1>${head}</h1>${copy ? `<p class="lede">${copy}</p>` : ""}`;
}
function feedback() {
  return `<p class="feedback${message?.error ? " error" : ""}" role="status">${esc(message?.text)}</p>`;
}
function logo() {
  return `<span class="logo" aria-hidden="true">${projeto.logo}</span>`;
}
function submit(text) {
  return `<button class="button block" type="submit">${text}</button>`;
}
function empty(text) {
  return `<p class="card small muted">${text}</p>`;
}
function displayDate(key) {
  return key ? new Intl.DateTimeFormat("pt-BR").format(new Date(key + "T12:00:00")) : "Nenhuma";
}
function appUrl(page, id = "") {
  return "?app=1#" + page + (id ? "/" + encode(id) : "");
}

function topbar(page) {
  const guest = ["login", "cadastro"].includes(page);
  const tabs = habits ? [["inicio", "Hoje"], ["configurar", "Hábitos"], ["relatorios", "Semana"]]
    : [["inicio", "Explorar"], ["favoritos", "Favoritos"], ["alertas", "Lembretes"]];
  return `<header class="topbar"><div class="topbar-inner">
    ${!guest && page !== "inicio" ? `<a class="icon-btn back" href="${href(account ? "inicio" : "login")}" aria-label="Voltar">←</a>` : ""}
    <a class="brand-link" href="${href(guest ? "login" : "inicio")}">${logo()}${projeto.nome}</a>
    ${account && !guest && !wire ? `<nav class="app-nav" aria-label="Navegação principal">${tabs.map(([route, label]) =>
      `<a href="${href(route)}"${page === route ? ' aria-current="page"' : ""}>${label}</a>`).join("")}</nav>` : ""}
    ${page === "detalhe" ? '<button class="icon-btn share" type="button" data-action="compartilhar" aria-label="Compartilhar">↗</button>' : ""}
    ${account && !guest ? `<a class="icon-btn menu-button" href="${href("menu")}" aria-label="Abrir configurações">${wire ? "⚙" : habits ? "Menu" : "Ajustes"}</a>` : ""}
  </div></header>`;
}

function authScreen(page) {
  const registration = page === "cadastro";
  const ident = habits ? field("Usuário", "username", "text", "", 'required maxlength="32" autocomplete="username" placeholder="Seu usuário"')
    : field("E-mail ou usuário", "login", "text", "", 'required maxlength="120" autocomplete="username" placeholder="Seu e-mail ou usuário"');
  const password = field("Senha", "password", "password", "", 'required maxlength="128" autocomplete="' + (registration ? "new-password" : "current-password") + '" placeholder="Sua senha"');
  return `${title(registration ? "Criar conta" : "Entrar no " + projeto.nome)}
    <form class="stack" data-form="${page}" novalidate>${feedback()}
      ${registration ? profileFields({ country: countrySelected }, true) : ident}
      ${password}
      ${submit(registration ? "Cadastrar" : "Entrar")}
    </form>
    <div class="auth-links">
      <a href="${href(registration ? "login" : "cadastro")}">${registration ? "Já tenho conta" : "Criar uma conta"}</a>
      ${registration ? "" : button("Entrar com conta de demonstração", "demo", "text-button")}
    </div>
    ${wire && !registration ? '<p class="feedback error" style="margin-top:8px">Identificação ou senha incorreta.</p>' : ""}`;
}

function profileFields(profile, registering = false) {
  return `${field("Nome", "name", "text", profile.name, 'required maxlength="70" autocomplete="name"')}
    ${field("Usuário", "username", "text", profile.username, 'required maxlength="32" autocomplete="username"')}
    ${!habits ? field("E-mail", "email", "email", profile.email, 'required maxlength="120" autocomplete="email"') : ""}
    <div class="two-cols">${field("Idade", "age", "number", profile.age, 'required min="1" max="120"')}
    ${field("País", "country", "text", countrySelected || profile.country, 'required maxlength="65" autocomplete="country-name"')}</div>
    ${!registering && habits ? button("Consultar países", "paises-do-perfil", "secondary") : ""}`;
}

function menuScreen() {
  const name = esc(account.name.split(" ")[0]);
  return `${title(habits ? "Menu" : "Ajustes", habits ? esc(account.name) : "Olá, " + name + ".")}
    <div class="line-list menu-list">
      ${habits ? row("✓", "Configurar hábitos", "configurar") : row("♡", "Meus favoritos", "favoritos")}
      ${row("↗", habits ? "Ver relatórios" : "Meu progresso", "relatorios")}
      ${habits ? row("◉", "Gerenciar perfil", "perfil") : ""}
      ${row("◷", habits ? "Notificações" : "Lembretes diários", "alertas")}
      ${row("⚙", "Configurações", "ajustes")}
      ${row("▤", "Dados locais", "dados")}
      ${habits ? link("Sair da conta", "sair", "danger") : button("Sair da conta", "sair", "danger")}
    </div>`;
}

function settingsScreen(page) {
  const profile = page === "perfil";
  return `${title(profile ? "Meu perfil" : "Configurações")}
    ${!profile ? `<div class="line-list">
      <label class="row"><span class="row-main"><strong>Tema escuro</strong></span><input type="checkbox" data-setting="theme" ${state.theme === "escuro" ? "checked" : ""}></label>
      ${row("◷", "Preferências de lembretes", "alertas")}
      ${habits ? row("◉", "Editar perfil", "perfil") : ""}
      ${!habits ? `<label class="row"><span class="row-main">Novidades do catálogo</span><input type="checkbox" data-setting="updates" ${state.updates ? "checked" : ""}></label>
      <label class="row"><span class="row-main">Promoções</span><input type="checkbox" data-setting="promotions" ${state.promotions ? "checked" : ""}></label>` : ""}
    </div>` : ""}
    ${profile || !habits ? `<h2>Dados da conta</h2><form class="stack" data-form="perfil" novalidate>
      ${feedback()}${profileFields(profileDraft || account)}
      ${!habits ? field("Nova senha (opcional)", "password", "password", "", 'maxlength="128" autocomplete="new-password"') : ""}
      ${submit("Salvar alterações")}
    </form>` : feedback()}`;
}

function habitRow(item, completed, tools = "") {
  return `<div class="row habit-row">${tools ? "" :
    `<button class="habit-check" type="button" data-action="concluir" data-id="${esc(item.id)}" aria-label="${completed ? "Desmarcar" : "Concluir"} ${esc(item.title)}" aria-pressed="${completed}">
      <span aria-hidden="true">${completed ? "✓" : ""}</span></button>`}
    <span class="row-main"><a href="${href("detalhe", item.id)}"><strong>${esc(item.title)}</strong></a>
      <small><span class="color-dot" style="--habit-color:${item.color}"></span> ${esc(item.category)}</small></span>
    ${tools}</div>`;
}
function habitHome() {
  const date = wire ? now : new Date();
  const today = dateKey(date);
  const completed = state.routines.filter(item => item.done.includes(today));
  const pending = state.routines.filter(item => !item.done.includes(today));
  const count = state.routines.length;
  const start = monday(date);
  const calendar = weekDays.map((label, index) => {
    const day = offset(start, index);
    const key = dateKey(day);
    const records = state.routines.filter(item => item.done.includes(key)).length;
    return `<li${key === today ? ' aria-current="date"' : ""}><span>${label}</span><time datetime="${key}">${day.getDate()}</time>
      <span class="day-count">${key <= today ? records : "–"}</span></li>`;
  }).join("");
  return `<header class="today-heading">
    <div><p class="today-date">${new Intl.DateTimeFormat("pt-BR", { weekday: "long", day: "numeric", month: "long" }).format(date)}</p>
    ${title("Olá, " + esc(account.name.split(" ")[0]) + "!")}</div>
    ${count ? `<a class="button new-habit" href="${href("configurar")}" aria-label="Adicionar hábito"><span aria-hidden="true">+</span> Novo hábito</a>` : ""}
    </header>${feedback()}
    <div class="today-layout">
      <div class="today-progress"><p><strong>${completed.length}/${count}</strong> concluídos hoje</p>
        <progress value="${completed.length}" max="${count || 1}" aria-label="Progresso de hoje"></progress></div>
      <section class="today-tasks" aria-label="Hábitos de hoje">
        <h2>Para fazer hoje <span>${pending.length}</span></h2><div class="line-list">${pending.map(item => habitRow(item, false)).join("") ||
          empty(count ? "Tudo feito por hoje." : "Nenhum hábito por aqui. Use Novo hábito para começar.")}</div>
        <h2>Concluídos <span>${completed.length}</span></h2><div class="line-list">${completed.map(item => habitRow(item, true)).join("") || empty("Nenhum hábito concluído hoje.")}</div>
      </section>
      <aside class="today-overview" aria-label="Resumo da semana">
        <div class="week-heading"><h2>Esta semana</h2><a href="${href("relatorios")}">Ver relatório</a></div>
        <ol class="week-strip">${calendar}</ol>
        <p class="day-caption">Conclusões por dia</p>
        ${!state.guide && !count ? `<div class="guide-note"><p>Crie um hábito. Depois, marque a caixa ao lado dele para registrar o dia.</p>
          ${button("Entendi", "guia", "text-button")}</div>` : ""}
      </aside>
    </div>${count ? "" : `<a class="button empty-fab" href="${href("configurar")}" aria-label="Adicionar hábito"><span aria-hidden="true">+</span> Novo hábito</a>`}`;
}
function configureScreen(id) {
  const item = state.routines.find(routine => routine.id === id);
  return `${title("Configurar hábitos")}
    ${feedback()}
    <form class="stack habit-form" data-form="habito" data-id="${esc(item?.id)}">
      <h3>${item ? "Editar hábito" : "Novo hábito"}</h3>
      ${field("Nome do hábito", "title", "text", item?.title, 'required maxlength="55" placeholder="Ex.: Alongar de manhã"')}
      <div class="two-cols">${field("Categoria", "category", "text", item?.category, 'maxlength="35" placeholder="Bem-estar"')}
      ${field("Cor", "color", "color", item?.color || "#5e9281")}</div>
      ${field("Descrição", "note", "text", item?.note, 'maxlength="150" placeholder="Como você vai praticar?"')}
      ${submit(item ? "Salvar hábito" : "Adicionar hábito")}
      ${item ? link("Cancelar edição", "configurar", "secondary") : ""}
    </form>
    <h2>Meus hábitos</h2><div class="line-list">${state.routines.map(item => habitRow(item, false,
      link("Editar", "configurar", "secondary", item.id) + button("Remover", "apagar-habito", "danger", item.id))).join("") || empty("Inclua seu primeiro hábito no formulário.")}</div>`;
}
function habitDetail(id) {
  const item = state.routines.find(routine => routine.id === id) || (!id ? state.routines[0] : null);
  if (!item) return title("Hábito indisponível") + link("Voltar aos hábitos", "inicio");
  const today = dateKey(new Date(wire ? now : Date.now()));
  const done = item.done.includes(today);
  return `${title(esc(item.title))}
    ${feedback()}
    <div class="habit-description"><p class="small"><span class="color-dot" style="--habit-color:${item.color}"></span> ${esc(item.category)} · Todos os dias</p>
      <p>${esc(item.note || "Meta diária.")}</p></div>
    <div class="summary"><strong>${done ? "Concluído" : "Pendente"}</strong><p class="small">${item.done.length} registros no histórico</p></div>
    <div class="stack">${button(done ? "Desmarcar hoje" : "Concluir hoje", "concluir", "block", item.id)}
      ${link("Editar hábito", "configurar", "secondary block", item.id)}</div>
    <h2>Outros hábitos</h2><div class="line-list">${state.routines.filter(other => other.id !== item.id).slice(0, 3).map(other => habitRow(other, other.done.includes(today))).join("") || empty("Nenhum outro hábito cadastrado.")}</div>`;
}
function habitNotifications() {
  const times = ["Manhã", "Tarde", "Noite"];
  return `${title("Notificações", "Escolha hábitos e até três horários globais por dia.")}
    <form class="stack" data-form="notificacoes">
      ${feedback()}
      <label class="row"><strong class="row-main">Ativar lembretes</strong><input name="enabled" type="checkbox" ${state.notices ? "checked" : ""}></label>
      <h2>Hábitos selecionados</h2>
      ${state.routines.map(item => `<label class="row"><span class="color-dot" style="--habit-color:${item.color}"></span>
        <span class="row-main">${esc(item.title)}</span><input name="follow" value="${esc(item.id)}" type="checkbox" ${state.followed.includes(item.id) ? "checked" : ""}></label>`).join("") || empty("Crie um hábito para configurar seus lembretes.")}
      <h2>Horários diários</h2><div class="time-slots">${times.map((label, index) => field(label, "time" + index, "time", state.times[index])).join("")}</div>
      <label class="row"><span class="row-main">Novidades</span><input name="updates" type="checkbox" ${state.updates ? "checked" : ""}></label>
      <label class="row"><span class="row-main">Promoções</span><input name="promotions" type="checkbox" ${state.promotions ? "checked" : ""}></label>
      ${submit("Salvar preferências")}
    </form>`;
}

function media(item, css = "") {
  return `<div class="media ${css}">${wire ? "Espaço para imagem" : `<img src="imagens/${item.image}" alt="">`}</div>`;
}
function exerciseCard(item) {
  return `<a class="exercise" href="${href("detalhe", item.id)}">${media(item)}<div>
    <h3>${item.title}</h3><p>${item.tag} · ${item.minutes} min</p></div></a>`;
}
function meditationHome() {
  const [popular, ...daily] = exercises;
  if (new Date(wire ? now : Date.now()).getDay() % 2) daily.reverse();
  return `<div class="meditation-heading">${title("Olá, " + esc(account.name.split(" ")[0]) + "!")}
    <a href="${href("api")}">Reflexão do dia ↗</a></div>${feedback()}
    <section class="feature" aria-labelledby="feature-title">
      ${media(popular)}
      <div class="feature-copy">
        <p class="feature-label">Meditações populares</p>
        <h2 id="feature-title">${popular.title}</h2>
        <p class="exercise-meta">${popular.tag} · ${popular.minutes} min</p>
        <p class="feature-description">${popular.description}</p>
        ${link("Ver meditação", "detalhe", "", popular.id)}
      </div>
    </section>
    <section class="catalog" aria-labelledby="daily-title"><h2 id="daily-title">Meditações do dia</h2>
    <div class="exercise-strip" aria-label="Recomendações do dia" tabindex="0">
      ${daily.map(exerciseCard).join("")}</div></section>
    ${!state.guide ? `<details class="practice-help"><summary>Como começar</summary>
      <p>Abra um exercício, leia a aba Instruções e toque em Praticar.</p>${button("Entendi", "guia", "text-button")}</details>` : ""}`;
}
function meditationDetail(id) {
  const item = exercises.find(exercise => exercise.id === id) || exercises[0];
  const favorite = state.favorites.includes(item.id);
  return `<div class="session-layout">${media(item, "detail-img")}<div class="session-content">${title(item.title)}
    <p class="exercise-meta">${item.tag} · ${item.minutes} min</p>
    <div class="tabs" aria-label="Seções da meditação">
      <button class="button ${tab === "sobre" ? "" : "secondary"}" type="button" data-action="aba" data-id="sobre" aria-pressed="${tab === "sobre"}">Sobre</button>
      <button class="button ${tab === "instrucoes" ? "" : "secondary"}" type="button" data-action="aba" data-id="instrucoes" aria-pressed="${tab === "instrucoes"}">Instruções</button></div>
    <div class="session-instructions">${tab === "sobre" ? `<p>${item.description}</p>` :
      `<h3>Como praticar</h3><ol>${item.steps.map(step => `<li>${step}</li>`).join("")}</ol>`}</div>
    ${feedback()}
    <div class="session-actions">
      ${button("Praticar", "praticar", "", item.id)}
      ${button(favorite ? "♥ Remover dos favoritos" : "♡ Adicionar aos favoritos", "favoritar", "secondary", item.id)}
    </div>
    </div></div>
    <div class="related-session"><h2>Outra prática</h2>
    <a href="${href("detalhe", exercises.find(other => other !== item).id)}">${exercises.find(other => other !== item).title} →</a></div>`;
}
function favoritesScreen() {
  const favorites = exercises.filter(item => state.favorites.includes(item.id));
  return `${title("Meus exercícios favoritos")}
    <div class="favorite-list">${favorites.map(exerciseCard).join("") || empty("Sua lista está vazia. Salve exercícios na tela de detalhes.")}</div>`;
}
function calendar() {
  const year = monthCursor.getFullYear();
  const month = monthCursor.getMonth();
  const start = (monthCursor.getDay() + 6) % 7;
  const count = new Date(year, month + 1, 0).getDate();
  return `<div class="calendar card"><div class="calendar-head">
    <button class="icon-btn" aria-label="Mês anterior" type="button" data-action="mes" data-id="-1">‹</button>
    <strong>${new Intl.DateTimeFormat("pt-BR", { month: "long", year: "numeric" }).format(monthCursor)}</strong>
    <button class="icon-btn" aria-label="Próximo mês" type="button" data-action="mes" data-id="1">›</button>
    </div><div class="days">${weekDays.map(day => `<small>${day}</small>`).join("")}${"<span></span>".repeat(start)}
    ${Array.from({ length: count }, (_, index) => {
      const date = dateKey(new Date(year, month, index + 1));
      return `<button type="button" data-action="dia" data-id="${date}" aria-label="${displayDate(date)}" aria-pressed="${date === reminderDate}">${index + 1}</button>`;
    }).join("")}</div></div>`;
}
function reminderScreen() {
  return `${title("Lembretes diários")}
    ${feedback()}
    <label class="row" style="margin-bottom:8px"><span class="row-main">Ativar lembretes</span><input type="checkbox" data-setting="notices" ${state.notices ? "checked" : ""}></label>
    <form class="stack" data-form="lembrete">${calendar()}
      ${field("Horário", "time", "time", reminderTime, 'required id="lembrete-hora"')}
      <p class="hint">Data selecionada · ${displayDate(reminderDate)}<br>Hora selecionada · <span id="hora-selecionada">${esc(reminderTime || "Nenhuma")}</span></p>
      ${submit("Adicionar lembrete")}
    </form>
    <h2>Todos os lembretes</h2><div class="stack">${state.reminders.map(item => `<div class="row"><span class="row-main">
      <strong>${displayDate(item.date)}</strong><small>${esc(item.time)}</small></span>
      ${button("Excluir", "apagar-lembrete", "danger", item.id)}</div>`).join("") || empty("Nenhum lembrete adicionado.")}</div>`;
}

function reportScreen() {
  const thisDay = wire ? now : new Date();
  const start = monday(thisDay);
  const days = weekDays.map((label, index) => ({ label, date: dateKey(offset(start, index)) }));
  const today = dateKey(thisDay);
  const counts = days.map(day => habits ? state.routines.filter(item => item.done.includes(day.date)).length
    : state.log.filter(log => log.date === day.date).length);
  const total = counts.reduce((sum, count) => sum + count, 0);
  const peak = Math.max(1, ...counts);
  const elapsed = days.filter(day => day.date <= today).length;
  const possible = state.routines.reduce((sum, item) => sum + days.filter(day => day.date <= today && (!item.created || day.date >= item.created)).length, 0);
  return `${title(habits ? "Relatório semanal" : "Meu progresso", displayDate(days[0].date) + " a " + displayDate(days[6].date))}
    <div class="summary"><strong>${total}</strong><p class="small">${habits ? "conclusões · " + Math.max(0, possible - total) + " pendências até hoje" : total === 1 ? "prática registrada nesta semana" : "práticas registradas nesta semana"}</p></div>
    <h2>${habits ? "Hábitos por dia" : "Práticas por dia"}</h2>
    <div class="card chart" aria-label="Totais diários">${days.map((day, index) => `<div class="bar">
      <span>${counts[index]}</span><i aria-hidden="true" style="--value:${counts[index] / peak}"></i><span>${day.label}</span></div>`).join("")}</div>
    <h2>${habits ? "Progresso por hábito" : "Atividade recente"}</h2><div class="stack">
    ${habits ? state.routines.map(item => { const possible = item.created ? days.filter(day => day.date <= today && day.date >= item.created).length : elapsed;
      const done = days.filter(day => item.done.includes(day.date)).length;
      return `<div class="row"><span class="color-dot" style="--habit-color:${item.color}"></span><span class="row-main"><strong>${esc(item.title)}</strong>
      <small>${done} concluídos · ${Math.max(0, possible - done)} pendentes</small></span></div>`; }).join("") || empty("Cadastre hábitos para ver seu progresso.") :
      state.log.slice(-5).reverse().map(item => `<div class="row"><span class="row-main"><strong>${esc(item.title)}</strong>
      <small>${displayDate(item.date)} · ${item.minutes} min</small></span></div>`).join("") || empty("Nenhuma prática registrada.")}</div>`;
}
function dataScreen() {
  const activities = state.log.length;
  const favorites = state.favorites.length;
  const scheduled = state.reminders.length;
  return `${title("Dados locais")}
    ${feedback()}
    <div class="stack">
      <div class="row"><span class="row-icon">◉</span><span class="row-main"><strong>Sessão</strong><small>${account.id.startsWith("visit-") ? "Cadastro temporário da demonstração" : "Salva neste navegador"}</small></span></div>
      <div class="row"><span class="row-icon">⚙</span><span class="row-main"><strong>Preferências</strong><small>Tema ${state.theme} · alertas ${state.notices ? "ativos" : "desativados"}</small></span></div>
      <div class="row"><span class="row-icon">▤</span><span class="row-main"><strong>Histórico</strong><small>${habits ? state.routines.reduce((sum, item) => sum + item.done.length, 0) + " no total" : activities + (activities === 1 ? " prática" : " práticas") + " · " + favorites + (favorites === 1 ? " favorito" : " favoritos")}</small></span></div>
      <div class="row"><span class="row-icon">◷</span><span class="row-main"><strong>Lembretes</strong><small>${habits ? state.followed.length + " na seleção" : scheduled + (scheduled === 1 ? " agendado" : " agendados")}</small></span></div>
      ${link("Voltar ao menu", "menu", "secondary block")}
    </div>`;
}
function apiScreen(id) {
  const status = wire ? "Prévia com dados de exemplo" : api.loading ? "Carregando dados…" :
    api.error ? "Serviço indisponível. Exibindo amostra local." : api.live ? "Dados recebidos da API" : "Dados de exemplo. Consulte a API para atualizar.";
  return `${title(habits ? "Consultar países" : "Reflexão do dia", habits ? "Dados de países e capitais via Banco Mundial." : "Uma citação externa para acompanhar a sua pausa.")}
    <div class="stack">
      <p class="hint" role="status">${status}</p>${feedback()}
      ${habits ? `<form class="stack" data-form="pais" data-id="${esc(id)}">
        <label class="field">País<select name="country" required>${api.countries.map(country =>
          `<option value="${esc(country.name)}">${esc(country.name)} · ${esc(country.code)}${country.capital ? " · " + esc(country.capital) : ""}</option>`).join("")}</select></label>
        ${submit("Usar no perfil")}</form>` : `<div class="card"><h2>“${esc(api.quote.quote)}”</h2><p class="small muted">${esc(api.quote.author)} · ${api.live ? "DummyJSON" : "Amostra local"}</p></div>`}
      ${button(habits ? "Atualizar lista de países" : "Buscar outra reflexão", "buscar-api", "secondary block")}
    </div>`;
}

function renderApp() {
  const { page, id } = route();
  if (!wire && !account && location.hash && !["login", "cadastro", "api"].includes(location.hash.slice(1).split("/")[0])) {
    history.replaceState(null, "", appUrl("login"));
  }
  if (wire) document.body.removeAttribute("data-tema");
  else document.body.dataset.tema = state.theme;

  const screens = {
    login: () => authScreen("login"),
    cadastro: () => authScreen("cadastro"),
    inicio: habits ? habitHome : meditationHome,
    detalhe: () => habits ? habitDetail(id) : meditationDetail(id),
    dados: dataScreen,
    api: () => apiScreen(id),
    menu: menuScreen,
    ajustes: () => settingsScreen("ajustes"),
    perfil: () => settingsScreen("perfil"),
    alertas: habits ? habitNotifications : reminderScreen,
    configurar: () => configureScreen(id),
    relatorios: reportScreen,
    favoritos: favoritesScreen,
    sair: () => `${title("Sair da conta?", "Você voltará à tela de login.")}<div class="stack">
      ${button("Confirmar saída", "sair", "danger block")}${link("Cancelar", "menu", "secondary block")}</div>`
  };
  if (wire) {
    root.innerHTML = `<main class="shell"><article class="phone">${topbar(page)}<div class="screen" data-screen="${page}">${screens[page]()}</div></article></main>`;
  } else {
    root.innerHTML = `<div class="product" data-page="${page}">${topbar(page)}
      <main class="screen product-screen" data-screen="${page}">${screens[page]()}</main>
      <footer class="product-footer"><a href="index.html">Voltar à entrega do projeto</a></footer></div>`;
  }
  document.title = projeto.nome + " · " + projeto.nomes[page];
}

function renderBoard() {
  const capture = params.has("captura");
  const groupIndex = Number(params.get("grupo") || 0) - 1;
  const groups = groupIndex >= 0 && projeto.grupos[groupIndex] ? [projeto.grupos[groupIndex]] : projeto.grupos;
  root.innerHTML = `<main class="board${capture ? " capture" : ""}">
    <header class="project-head"><div><p class="muted small">${projeto.trilha}</p>
      <h1>${projeto.nome} <span>· Esboços de tela</span></h1></div>
      ${capture ? "" : `<nav class="project-actions" aria-label="Opções da entrega">
        <a class="button" href="?app=1&demo=1#inicio">Abrir protótipo</a>
        <a class="button secondary" href="${projeto.arquivos[0][1]}">Histórias (.md)</a>
      </nav>`}</header>
    ${capture ? "" : `<nav class="document-links" aria-label="Arquivos do projeto">
      ${projeto.arquivos.slice(1).map(([label, file]) => `<a href="${file}">${label}</a>`).join("")}
      <a href="evidencias/figma-evidence.png">Prancha em PNG</a>
      <a href="?app=1#login">Testar tela de entrada</a>
    </nav>`}
    ${groups.map(([label, pages]) => `<section class="group"><h2>${label}</h2>
      <div class="frames" style="--frames:${pages.length}">
      ${pages.map(page => `<figure class="frame"><figcaption><span>${projeto.nomes[page]}</span>
        ${capture ? "" : `<a href="?wire=1&tela=${page}">Abrir tela</a>`}</figcaption>
        <div class="preview" style="--scale:.74"><iframe src="?wire=1&tela=${page}" title="${projeto.nomes[page]}"></iframe></div></figure>`).join("")}</div></section>`).join("")}
    ${capture ? "" : `<details class="flow"><summary>Fluxos de navegação</summary>
      <ol>${projeto.fluxos.map(item => `<li>${item}</li>`).join("")}</ol></details>`}</main>`;
  const resize = new ResizeObserver(entries => {
    for (const { target, contentRect } of entries) target.style.setProperty("--scale", Math.min(contentRect.width / 360, capture ? .81 : .92));
  });
  root.querySelectorAll(".preview").forEach(preview => resize.observe(preview));
}

function status(text, error = false, rerender = true) {
  message = { text, error };
  if (rerender) renderApp();
  else {
    const target = root.querySelector(".feedback");
    if (target) {
      target.textContent = text;
      target.classList.toggle("error", error);
    } else {
      const screen = root.querySelector(".screen");
      screen.querySelector("h1").insertAdjacentHTML("afterend", feedback());
    }
  }
}
function activate(profile) {
  account = profile;
  if (!wire) {
    if (profile.id.startsWith("visit-")) {
      store(localStorage, "session", null);
      store(sessionStorage, "visit", account);
    } else {
      store(sessionStorage, "visit", null);
      store(localStorage, "session", account);
    }
    state = read(dataStorage(account), "dados-" + account.id, freshState(account.id === "demo"));
  }
  go("inicio");
}
function signOut() {
  if (!wire) {
    if (account.id.startsWith("visit-")) store(sessionStorage, "dados-" + account.id, null);
    store(localStorage, "session", null);
    store(sessionStorage, "visit", null);
  }
  account = null;
  countrySelected = "";
  state = freshState(false);
  go("login");
}

async function passwordHash(password, salt) {
  const encoder = new TextEncoder();
  const material = await crypto.subtle.importKey("raw", encoder.encode(password), "PBKDF2", false, ["deriveBits"]);
  const bits = await crypto.subtle.deriveBits({
    name: "PBKDF2", salt: encoder.encode(salt), iterations: 600000, hash: "SHA-256"
  }, material, 256);
  return Array.from(new Uint8Array(bits), byte => byte.toString(16).padStart(2, "0")).join("");
}
const currentAccounts = () => read(localStorage, "accounts", []);
const normalize = value => value.trim().toLocaleLowerCase("pt-BR");
const uuid = () => crypto.randomUUID();

async function handleAuth(form, data, registering) {
  const value = name => String(data.get(name) || "").trim();
  const password = String(data.get("password") || "");
  if (!registering) {
    const identity = normalize(value(habits ? "username" : "login"));
    if (!identity || !password) return status("Preencha a identificação e a senha.", true, false);
    if ((identity === demo.username || (!habits && identity === demo.email)) && password === "demo123") {
      return activate(read(localStorage, "profile-demo", demo));
    }
    if (!habits) {
      const match = currentAccounts().find(item => [normalize(item.username), normalize(item.email)].includes(identity));
      if (match && match.hash === await passwordHash(password, match.salt)) {
        const { hash, salt, ...profile } = match;
        return activate(profile);
      }
    }
    return status("Identificação ou senha incorreta.", true, false);
  }
  if (!form.checkValidity() || !value("name") || !value("username") || !value("country") || password.length < 6) {
    return status("Preencha os campos, informe uma idade de 1 a 120 e use pelo menos 6 caracteres na senha.", true, false);
  }
  const profile = { id: uuid(), name: value("name"), username: value("username"), age: Number(value("age")),
    country: value("country"), ...(habits ? {} : { email: normalize(value("email")) }) };
  if (habits) return activate({ ...profile, id: "visit-" + profile.id });
  const accounts = currentAccounts();
  if (duplicateAccount(accounts, profile)) return status("Já existe uma conta com esse e-mail ou usuário.", true, false);
  const salt = uuid();
  const hash = await passwordHash(password, salt);
  const latest = currentAccounts();
  if (duplicateAccount(latest, profile)) return status("Já existe uma conta com esse e-mail ou usuário.", true, false);
  store(localStorage, "accounts", [...latest, { ...profile, salt, hash }]);
  activate(profile);
}
function duplicateAccount(accounts, profile) {
  const username = normalize(profile.username);
  const email = normalize(profile.email);
  return [demo, ...accounts].some(item => item.id !== profile.id && (normalize(item.username) === username || normalize(item.email) === email));
}
async function updateProfile(form, data) {
  const value = name => String(data.get(name) || "").trim();
  if (!form.checkValidity() || !value("name") || !value("username") || !value("country")) {
    return status("Revise os dados do perfil.", true, false);
  }
  const profile = { ...account, name: value("name"), username: value("username"), age: Number(value("age")),
    country: value("country"), ...(habits ? {} : { email: normalize(value("email")) }) };
  const password = String(data.get("password") || "");
  if (!habits && password && password.length < 6) return status("Use pelo menos 6 caracteres na senha.", true, false);
  if (!habits && profile.id === "demo" && password) return status("Use uma conta cadastrada para alterar a senha.", true, false);
  if (!habits && profile.id !== "demo") {
    let accounts = currentAccounts();
    if (duplicateAccount(accounts, profile)) return status("Já existe uma conta com esse e-mail ou usuário.", true, false);
    const stored = accounts.find(item => item.id === profile.id);
    if (!stored) return status("Entre novamente para atualizar a conta.", true, false);
    const salt = password ? uuid() : stored.salt;
    const hash = password ? await passwordHash(password, salt) : stored.hash;
    accounts = currentAccounts();
    if (duplicateAccount(accounts, profile)) return status("Já existe uma conta com esse e-mail ou usuário.", true, false);
    store(localStorage, "accounts", accounts.map(item => item.id === profile.id ? { ...profile, salt, hash } : item));
  }
  account = profile;
  countrySelected = "";
  if (!wire) {
    if (account.id === "demo") store(localStorage, "profile-demo", account);
    if (account.id.startsWith("visit-")) store(sessionStorage, "visit", account);
    else store(localStorage, "session", account);
  }
  status("Alterações salvas.");
}

async function fetchApi() {
  if (wire || api.loading) return;
  api.loading = true;
  api.error = false;
  renderApp();
  try {
    const response = await fetch(habits ? countriesEndpoint : reflectionsEndpoint, {
      signal: AbortSignal.timeout(8000)
    });
    if (!response.ok) throw new Error("HTTP " + response.status);
    const payload = await response.json();
    if (habits) {
      const display = new Intl.DisplayNames(["pt-BR"], { type: "region", fallback: "none" });
      const countries = payload[1].filter(item => item.region.value !== "Aggregates" && /^[A-Z]{2}$/.test(item.iso2Code))
        .map(item => ({ name: display.of(item.iso2Code) || item.name, code: item.iso2Code, capital: item.capitalCity }))
        .sort((one, two) => one.name.localeCompare(two.name, "pt-BR"));
      if (!countries.length) throw new Error("Lista vazia");
      api.countries = countries;
    } else {
      if (typeof payload.quote !== "string" || typeof payload.author !== "string") throw new Error("Resposta inválida");
      api.quote = payload;
    }
    api.live = true;
  } catch {
    api.error = true;
    api.live = false;
    api.countries = localCountries;
    api.quote = localQuote;
  } finally {
    api.loading = false;
    if (route().page === "api") renderApp();
  }
}
function preserveProfile() {
  const form = root.querySelector('[data-form="perfil"]');
  if (form) {
    const data = new FormData(form);
    profileDraft = Object.fromEntries(["name", "username", "age", "country"].map(name => [name, data.get(name)]));
  }
  go("api", "perfil");
}
let profileDraft = null;

async function handleForm(event) {
  const form = event.target;
  if (!form.matches("[data-form]")) return;
  event.preventDefault();
  if (wire) return;
  const data = new FormData(form);
  const kind = form.dataset.form;
  try {
    switch (kind) {
      case "login":
      case "cadastro":
        await handleAuth(form, data, kind === "cadastro");
        return;
      case "perfil":
        await updateProfile(form, data);
        if (!message?.error) profileDraft = null;
        return;
      case "habito": {
        const name = String(data.get("title")).trim();
        if (!name) return status("Informe o nome do hábito.", true, false);
        const details = { title: name, category: String(data.get("category")).trim() || "Bem-estar",
          note: String(data.get("note")).trim(), color: String(data.get("color")) };
        const item = state.routines.find(routine => routine.id === form.dataset.id);
        if (item) Object.assign(item, details);
        else state.routines.push({ id: uuid(), created: dateKey(new Date()), ...details, done: [] });
        persist();
        if (item) go("configurar");
        else status("Hábito adicionado.");
        return;
      }
      case "notificacoes":
        state.notices = data.has("enabled");
        state.updates = data.has("updates");
        state.promotions = data.has("promotions");
        state.followed = data.getAll("follow");
        state.times = [0, 1, 2].map(index => data.get("time" + index));
        persist();
        status("Preferências salvas.");
        return;
      case "lembrete": {
        const time = String(data.get("time"));
        if (!reminderDate || !time || new Date(reminderDate + "T" + time) <= new Date()) {
          return status("Selecione uma data e um horário futuros.", true, false);
        }
        if (state.reminders.some(item => item.date === reminderDate && item.time === time)) {
          return status("Já existe um lembrete nesse horário.", true, false);
        }
        state.reminders.push({ id: uuid(), date: reminderDate, time });
        state.reminders.sort((one, two) => (one.date + one.time).localeCompare(two.date + two.time));
        persist();
        status("Lembrete adicionado.");
        return;
      }
      case "pais":
        if (!account) return go("login");
        countrySelected = String(data.get("country"));
        go("perfil");
        return;
    }
  } catch {
    status("Não foi possível salvar. Confira se o navegador permite dados locais e tente novamente.", true, false);
  }
}

function confirmRemoval(id) {
  const item = state.routines.find(routine => routine.id === id);
  if (!item || !window.confirm("Remover “" + item.title + "” e seus registros?")) return;
  state.routines = state.routines.filter(routine => routine.id !== id);
  state.followed = state.followed.filter(followed => followed !== id);
  persist();
  if (route().id === id) go("configurar");
  else status("Hábito removido.");
}
function formatElapsed(seconds) {
  return [Math.floor(seconds / 60), seconds % 60].map(value => String(value).padStart(2, "0")).join(":");
}
function beginPractice(id) {
  const item = exercises.find(exercise => exercise.id === id);
  if (!item) return;
  const existing = root.querySelector("#pratica");
  if (existing) return existing.focus();
  const panel = document.createElement("section");
  panel.id = "pratica";
  panel.className = "summary";
  panel.tabIndex = -1;
  panel.innerHTML = `<h3>Prática em andamento</h3><strong id="tempo-pratica">${formatElapsed(item.minutes * 60)}</strong>${button("Concluir prática", "terminar-pratica", "secondary", id)}`;
  root.querySelector(".tabs").after(panel);
  panel.focus();
  const start = Date.now();
  practiceTimer = setInterval(() => {
    const timer = root.querySelector("#tempo-pratica");
    if (!timer) {
      clearInterval(practiceTimer);
      return;
    }
    const seconds = Math.max(0, item.minutes * 60 - Math.floor((Date.now() - start) / 1000));
    timer.textContent = formatElapsed(seconds);
    if (seconds === 0) finishPractice(item.id);
  }, 250);
}
function finishPractice(id) {
  const item = exercises.find(exercise => exercise.id === id);
  if (!item || !root.querySelector("#pratica")) return;
  clearInterval(practiceTimer);
  state.log.push({ date: dateKey(new Date()), title: item.title, minutes: item.minutes });
  persist();
  status("Prática registrada no seu progresso.");
}
async function share() {
  const { id } = route();
  const item = habits ? state.routines.find(routine => routine.id === id) || state.routines[0] :
    exercises.find(exercise => exercise.id === id) || exercises[0];
  if (!item) return;
  const data = { title: item.title, text: item.description || item.note || item.title };
  try {
    if (typeof navigator.share === "function") {
      await navigator.share(data);
      return status("Compartilhamento concluído.");
    }
    await navigator.clipboard.writeText(data.title + "\n" + data.text);
    status("Texto copiado para compartilhar.");
  } catch (error) {
    if (error.name !== "AbortError") window.prompt("Copie o texto para compartilhar", data.title + " · " + data.text);
  }
}
function handleAction(event) {
  const target = event.target.closest("[data-action]");
  if (!target || wire) return;
  const { action, id } = target.dataset;
  switch (action) {
    case "demo": return activate(read(localStorage, "profile-demo", demo));
    case "sair": return signOut();
    case "aba":
      tab = id;
      return renderApp();
    case "guia":
      state.guide = true;
      persist();
      return renderApp();
    case "concluir": {
      const item = state.routines.find(routine => routine.id === id);
      if (!item) return;
      const day = dateKey(new Date());
      const wasDone = item.done.includes(day);
      item.done = wasDone ? item.done.filter(date => date !== day) : [...item.done, day];
      persist();
      return status(wasDone ? "Conclusão desmarcada." : "Hábito concluído.");
    }
    case "apagar-habito": return confirmRemoval(id);
    case "favoritar": {
      const saved = state.favorites.includes(id);
      state.favorites = saved ? state.favorites.filter(item => item !== id) : [...state.favorites, id];
      persist();
      return status(saved ? "Removido dos favoritos." : "Adicionado aos favoritos.");
    }
    case "mes":
      monthCursor = new Date(monthCursor.getFullYear(), monthCursor.getMonth() + Number(id), 1);
      return renderApp();
    case "dia":
      reminderDate = id;
      return renderApp();
    case "apagar-lembrete":
      state.reminders = state.reminders.filter(item => item.id !== id);
      persist();
      return status("Lembrete excluído.");
    case "paises-do-perfil": return preserveProfile();
    case "buscar-api": return fetchApi();
    case "compartilhar": return share();
    case "praticar": return beginPractice(id);
    case "terminar-pratica": return finishPractice(id);
  }
}

function handleSetting(event) {
  const setting = event.target.dataset.setting;
  if (!setting || wire) return;
  state[setting] = setting === "theme" ? (event.target.checked ? "escuro" : "claro") : event.target.checked;
  persist();
  document.body.dataset.tema = state.theme;
}
function checkReminders() {
  if (!account || !state.notices) return;
  const date = new Date();
  const stamp = dateKey(date);
  const time = String(date.getHours()).padStart(2, "0") + ":" + String(date.getMinutes()).padStart(2, "0");
  const deliveredKey = stamp + "T" + time;
  if (state.delivered.includes(deliveredKey)) return;
  const pending = habits ? state.routines.filter(item => state.followed.includes(item.id) && !item.done.includes(stamp)) : [];
  const active = habits ? pending.length && state.times.includes(time) :
    state.reminders.some(reminder => reminder.date === stamp && reminder.time === time);
  if (!active) return;
  state.delivered = [...state.delivered.filter(item => item.startsWith(stamp)), deliveredKey];
  persist();
  status(habits ? "Lembrete de hoje · " + pending.map(item => item.title).join(", ") : "É hora da sua pausa para meditar.", false, false);
}

if (proto) {
  renderApp();
  if (!wire) {
    root.addEventListener("click", handleAction);
    root.addEventListener("submit", handleForm);
    root.addEventListener("change", handleSetting);
    root.addEventListener("input", event => {
      if (event.target.id !== "lembrete-hora") return;
      reminderTime = event.target.value;
      root.querySelector("#hora-selecionada").textContent = reminderTime || "Nenhuma";
    });
    window.addEventListener("hashchange", () => {
      message = null;
      tab = "sobre";
      renderApp();
      window.scrollTo(0, 0);
    });
    setInterval(checkReminders, 15000);
    checkReminders();
  } else root.addEventListener("submit", event => event.preventDefault());
} else renderBoard();
