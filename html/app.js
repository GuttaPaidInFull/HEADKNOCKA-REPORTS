// HEADKNOCKA-REPORTS page 2.0.0
const $ = (q) => document.querySelector(q);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const post = (name, body) => fetch(`/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}) }).then((r) => r.json()).catch(() => null);
// Luau sends an empty list as {}: always arrays here.
const arr = (v) => (Array.isArray(v) ? v : v && typeof v === 'object' ? Object.values(v) : []);
const now = () => Date.now() / 1000;
const ago = (t) => { const s = Math.max(0, Math.floor(now() - t)); return s < 60 ? 'just now' : s < 3600 ? `${Math.floor(s / 60)}m ago` : s < 86400 ? `${Math.floor(s / 3600)}h ago` : `${Math.floor(s / 86400)}d ago`; };
const dur = (s) => (s == null ? '—' : s < 60 ? `${s}s` : s < 3600 ? `${Math.floor(s / 60)}m ${s % 60}s` : `${Math.floor(s / 3600)}h ${Math.floor((s % 3600) / 60)}m`);
const clock = (t) => { const d = new Date(t * 1000); let h = d.getHours(); const m = String(d.getMinutes()).padStart(2, '0'); const ap = h >= 12 ? 'PM' : 'AM'; h = h % 12 || 12; return `${h}:${m} ${ap}`; };
const when = (t) => { const d = new Date(t * 1000); return `${d.getMonth() + 1}/${d.getDate()} ${clock(t)}`; };

const I = {
  flag: '<path d="M4 22V4"/><path d="M4 4h13l-2 4 2 4H4"/>',
  list: '<path d="M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  chart: '<path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/>',
  chat: '<path d="M21 12a8 8 0 0 1-11.6 7.1L4 21l1.9-5.4A8 8 0 1 1 21 12z"/>',
  x: '<path d="M18 6 6 18M6 6l12 12"/>',
  hide: '<path d="M3 3l18 18M10.6 10.6a2 2 0 0 0 2.8 2.8M9.9 5.1A9.8 9.8 0 0 1 12 5c6 0 10 7 10 7a17 17 0 0 1-3.2 3.9M6.2 6.2C3.6 8 2 12 2 12s4 7 10 7a9.7 9.7 0 0 0 4.3-1"/>',
  back: '<path d="M15 18l-6-6 6-6"/>',
  send: '<path d="M22 2 11 13M22 2l-7 20-4-9-9-4 20-7z"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  bug: '<path d="M8 8a4 4 0 0 1 8 0v6a4 4 0 0 1-8 0zM4 13h4M16 13h4M5 7l3 2M19 7l-3 2M5 19l3-2M19 19l-3-2"/>',
  help: '<circle cx="12" cy="12" r="9"/><path d="M9.5 9a2.5 2.5 0 0 1 5 .5c0 2-2.5 2-2.5 4M12 17h.01"/>',
  pin: '<path d="M12 21s-7-6.1-7-12a7 7 0 0 1 14 0c0 5.9-7 12-7 12z"/><circle cx="12" cy="9" r="2.5"/>',
  cash: '<rect x="2" y="6" width="20" height="12" rx="2"/><circle cx="12" cy="12" r="3"/>',
  go: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  bring: '<path d="M19 12H5M11 6l-6 6 6 6"/>',
  undo: '<path d="M9 14 4 9l5-5"/><path d="M4 9h11a5 5 0 0 1 0 10h-3"/>',
  ice: '<path d="M12 2v20M4.9 4.9l14.2 14.2M2 12h20M4.9 19.1 19.1 4.9"/>',
  heart: '<path d="M20.8 8.6a5.5 5.5 0 0 0-9-1.4L12 7.5l-.8-.8a5.5 5.5 0 0 0-7.8 7.8L12 23l8.6-8.5a5.5 5.5 0 0 0 .2-5.9z"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  eye: '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
  shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>',
};
const ic = (n) => `<svg viewBox="0 0 24 24">${I[n] || ''}</svg>`;
const QICON = ['user', 'bug', 'help', 'pin', 'cash'];
const STATE = { new: 'New', progress: 'In progress', solved: 'Solved' };

const S = {
  open: false, hidden: false, view: 'player', page: 'home', back: 'home', home: {}, counts: { new: 0, progress: 0 },
  quick: null, title: '', text: '', target: '', err: '', busy: false,
  filter: 'active', q: '', list: [], hist: [], hq: '', stats: [], sc: [], scOff: false, scText: '', scUnread: 0,
  r: null, tab: 'chat', draft: '', reply: null, editTitle: false, titleDraft: '', person: null, addPick: '', unread: 0,
};

// ---------------------------------------------------------------- server
let rid = 0;
const pending = new Map();
function act(op, a) {
  rid += 1; const id = rid;
  return new Promise((done) => {
    pending.set(id, done);
    post('do', { op, a: a || {}, rid: id });
    setTimeout(() => { if (pending.has(id)) { pending.delete(id); done({ ok: false, why: 'No answer from the server.' }); } }, 8000);
  });
}
const staff = () => S.home && S.home.staff === true;

async function go(page, extra) {
  S.err = ''; S.person = null; S.editTitle = false;
  if (page !== 'report') S.back = page;
  S.page = page;
  if (page === 'home') { const r = await act('home'); if (r.ok) S.home = r.data || {}; if (S.home.counts) S.counts = S.home.counts; }
  else if (page === 'overview') await loadList();
  else if (page === 'history') { const r = await act('history', { q: S.hq }); S.hist = r.ok ? arr(r.data) : []; }
  else if (page === 'stats') { const r = await act('stats'); S.stats = r.ok ? arr(r.data) : []; }
  else if (page === 'chat') { const r = await act('staffChat'); S.scOff = !!(r.data && r.data.off); S.sc = r.ok ? arr(r.data && r.data.msgs) : []; S.scUnread = 0; }
  else if (page === 'report') {
    const r = await act('open', { id: extra, join: staff() });
    if (!r.ok) { toast({ title: 'Reports', text: r.why || 'Could not open it.', kind: 'warn' }); S.page = S.back; render(); return; }
    if (!S.r || S.r.id !== extra) { S.draft = ''; S.reply = null; S.tab = 'chat'; }
    S.r = r.data; S.unread = 0;
  }
  render();
  if (page === 'report' || page === 'chat') scrollDown();
}
async function loadList() {
  const r = await act('list', { filter: S.filter, q: S.q });
  if (r.ok && r.data) { S.list = arr(r.data.list); if (r.data.counts) S.counts = r.data.counts; }
}

// ---------------------------------------------------------------- pieces
const pill = (s) => `<span class="pill ${s}">${STATE[s] || s}</span>`;
function tagChip(id) {
  const t = arr(S.home.tags).find((x) => x.id === id);
  return t ? `<span class="tag" style="color:${esc(t.color)};border-color:${esc(t.color)}55;background:${esc(t.color)}18">${esc(t.label)}</span>` : '';
}
const dot = (on) => `<span class="dot ${on ? 'on' : ''}"></span>`;
const openCount = () => (S.counts.new || 0) + (S.counts.progress || 0);

function side() {
  const st = staff();
  const nav = (id, icon, label, n, soft) => `<button class="nav ${S.page === id || (S.page === 'report' && S.back === id) ? 'on' : ''}" data-go="${id}">${ic(icon)}${label}${n ? `<span class="n ${soft ? 'soft' : ''}">${n}</span>` : ''}</button>`;
  const mine = arr(S.home.mine).length;
  $('#side').innerHTML = `
    <div class="brand"><div class="mark">${ic('flag')}</div><div><b>Reports</b><small>${st ? 'Staff panel' : 'Talk to staff'}</small></div></div>
    ${st ? `<div class="navh">Staff</div>
      ${nav('overview', 'list', 'Overview', openCount())}
      ${nav('stats', 'chart', 'Statistics')}
      ${nav('chat', 'chat', 'Staff chat', S.scUnread, true)}` : ''}
    <div class="navh">${st ? 'Mine' : 'Menu'}</div>
    ${nav('home', 'flag', 'My reports', mine, true)}
    ${nav('history', 'clock', 'History')}
    <div class="sidefoot">
      ${st ? `<button class="duty" data-do="duty"><div><b>Report duty</b><small>${S.home.duty ? 'Getting new reports' : 'Not pinged'}</small></div><span class="switch ${S.home.duty ? 'on' : ''}"></span></button>`
        : `<div class="onl">${dot(S.home.staffOn > 0)} ${S.home.staffOn > 0 ? `${S.home.staffOn} staff on duty` : 'No staff on duty'}</div>`}
      <div class="footbtns">
        ${S.page === 'report' && S.r && S.r.state !== 'solved' ? `<button class="fb" data-do="hide">${ic('hide')}Hide <kbd>${esc((S.home.hideKey || 'J').toUpperCase())}</kbd></button>` : ''}
        <button class="fb" data-do="close">${ic('x')}Close <kbd>ESC</kbd></button>
      </div>
    </div>`;
}

function header(title, sub, right) {
  return `<div class="top"><div><h1>${title}</h1>${sub ? `<div class="sub">${sub}</div>` : ''}</div><div class="right">${right || ''}</div></div>`;
}

function rcard(r) {
  return `<button class="rcard" data-open="${r.id}">
    <div class="l1"><span class="id">#${r.id}</span><span class="t">${esc(r.title)}</span>${pill(r.state)}</div>
    <div class="l2"><span>${ago(r.at)}</span><span>${r.msgs} message${r.msgs === 1 ? '' : 's'}</span>${arr(r.staff).length ? `<span>${esc(arr(r.staff).join(', '))}</span>` : '<span>Waiting for staff</span>'}</div></button>`;
}

// ---------------------------------------------------------------- pages
function pHome() {
  const h = S.home; const quick = arr(h.quick); const lim = h.limits || {};
  const q = quick.find((x) => x.i === S.quick);
  const needsPlayer = q ? q.player : false;
  const mine = arr(h.mine);
  return header('Reports', `Hi ${esc(h.me || '')}. Tell staff what's going on.`) + `<div class="body"><div class="home">
    <div class="card stack">
      <div><span class="lbl">Quick report</span><div class="quick">${quick.map((x, n) => `<button class="qb ${S.quick === x.i ? 'on' : ''}" data-quick="${x.i}"><i>${ic(QICON[n % QICON.length])}</i>${esc(x.label)}</button>`).join('')}</div></div>
      ${!q ? `<div><span class="lbl">Or write a title</span><input id="f-title" class="field" maxlength="${lim.maxTitle || 80}" placeholder="What is it about?" value="${esc(S.title)}"></div>` : ''}
      ${needsPlayer ? `<div><span class="lbl">Which player?</span><select id="f-target" class="field"><option value="">Pick a player, or describe them below</option>${arr(h.players).map((p) => `<option value="${p.id}" ${String(S.target) === String(p.id) ? 'selected' : ''}>#${p.id} · ${esc(p.name)}</option>`).join('')}</select></div>` : ''}
      <div><span class="lbl">What happened? <span style="text-transform:none;letter-spacing:0;font-weight:600">(optional)</span></span><textarea id="f-text" class="field" maxlength="${lim.maxText || 600}" placeholder="Where, when and who. The more staff know, the faster they can help.">${esc(S.text)}</textarea></div>
      <div class="row"><button class="btn go" data-do="create" ${S.busy ? 'disabled' : ''}>${ic('send')}Send report</button>${q ? `<button class="btn" data-do="custom">Write my own title</button>` : ''}<span class="hint" style="margin-left:auto">Where you stand is sent with it.</span></div>
      ${S.err ? `<div class="err">${esc(S.err)}</div>` : ''}
    </div>
    <div class="stack">
      <div class="status">${dot(h.staffOn > 0)}<div><b>${h.staffOn > 0 ? `${h.staffOn} staff on duty` : 'No staff on duty'}</b><small>${h.staffOn > 0 ? 'They get your report straight away.' : 'Your report is kept until someone comes on.'}</small></div></div>
      <div><span class="lbl">Your open reports</span><div class="list">${mine.length ? mine.map(rcard).join('') : `<div class="empty">${ic('flag')}No open reports.</div>`}</div></div>
    </div></div></div>`;
}

function pOverview() {
  const f = (id, label, n) => `<button class="${S.filter === id ? 'on' : ''}" data-filter="${id}">${label}${n != null ? ` <span class="n">${n}</span>` : ''}</button>`;
  const list = arr(S.list);
  return header('Overview', `${S.counts.new || 0} new · ${S.counts.progress || 0} in progress`,
    `<div class="seg">${f('active', 'Active', openCount())}${f('unclaimed', 'Unclaimed', S.counts.new || 0)}${f('mine', 'Mine')}${f('solved', 'Solved')}${f('all', 'All')}</div>
     <div class="search">${ic('search')}<input id="f-q" class="field" placeholder="Search name, title, tag, #id" value="${esc(S.q)}"></div>`)
    + `<div class="body">${list.length ? `<table><thead><tr><th>ID</th><th>Title</th><th>Author</th><th>State</th><th>Staff</th><th>Opened</th><th>Last message</th></tr></thead><tbody>
      ${list.map((r) => `<tr class="click" data-open="${r.id}"><td class="id">#${r.id}</td><td class="title"><span class="tt">${esc(r.title)}</span>${tagChip(r.tag)}</td>
        <td><span class="who">${dot(r.by && r.by.online)}${esc(r.by ? r.by.name : '?')}${r.by && r.by.online ? ` <span class="mut">#${r.by.online}</span>` : ''}</span></td>
        <td>${pill(r.state)}</td><td class="mut">${esc(arr(r.staff).join(', ') || '—')}</td><td class="mut num">${ago(r.at)}</td><td class="mut num">${ago(r.lastAt)} · ${r.msgs}</td></tr>`).join('')}
      </tbody></table>` : `<div class="empty">${ic('check')}Nothing here. Good city.</div>`}</div>`;
}

function pHistory() {
  const list = arr(S.hist); const st = staff();
  return header('History', `Solved in the last ${S.home.historyDays || 14} days`, `<div class="search">${ic('search')}<input id="f-hq" class="field" placeholder="Search name, title, tag" value="${esc(S.hq)}"></div>`)
    + `<div class="body">${list.length ? `<table><thead><tr><th>ID</th><th>Title</th>${st ? '<th>Author</th>' : ''}<th>Solved by</th><th>Opened</th><th>Took</th></tr></thead><tbody>
      ${list.map((r) => `<tr class="click" data-open="${r.id}"><td class="id">#${r.id}</td><td class="title"><span class="tt">${esc(r.title)}</span>${tagChip(r.tag)}</td>${st ? `<td>${esc(r.by ? r.by.name : '?')}</td>` : ''}<td>${esc(r.solvedBy || '—')}</td><td class="mut">${when(r.at)}</td><td class="mut num">${dur(r.solvedAt ? r.solvedAt - r.at : null)}</td></tr>`).join('')}
      </tbody></table>` : `<div class="empty">${ic('clock')}No solved reports yet.</div>`}</div>`;
}

function pStats() {
  const rows = arr(S.stats); const max = Math.max(1, ...rows.filter((r) => r.name !== 'All staff').map((r) => r.solved));
  return header('Statistics', `The last ${S.home.historyDays || 14} days`) + `<div class="body">${rows.length ? `<table><thead><tr><th>Staff</th><th>Solved</th><th></th><th>In progress</th><th>Fastest</th><th>Average</th><th>Slowest</th></tr></thead><tbody>
    ${rows.map((r) => `<tr><td><b>${esc(r.name)}</b></td><td class="num"><b>${r.solved}</b></td><td>${r.name === 'All staff' ? '' : `<div class="bar"><i style="width:${(r.solved / max) * 100}%"></i></div>`}</td><td class="num">${r.progress}</td><td class="num mut">${dur(r.fastest)}</td><td class="num">${dur(r.average)}</td><td class="num mut">${dur(r.slowest)}</td></tr>`).join('')}
    </tbody></table>` : `<div class="empty">${ic('chart')}No data yet.</div>`}</div>`;
}

function pChat() {
  const msgs = arr(S.sc);
  return header('Staff chat', 'Only staff on duty see this. Kept for a day.') + `<div class="body flush"><div class="schat">
    <div class="chat" id="chat">${S.scOff ? `<div class="empty">${ic('shield')}Go on report duty to see staff chat.</div>` : msgs.length ? msgs.map((m) => `<div class="msg staff"><div class="meta"><b>${esc(m.name)}</b>${clock(m.at)}</div><div class="bubble">${esc(m.text)}</div></div>`).join('') : `<div class="empty">${ic('chat')}No messages today.</div>`}</div>
    ${S.scOff ? '' : `<div class="compose"><div class="row"><textarea id="f-sc" class="field" placeholder="Message staff… (Enter to send)">${esc(S.scText)}</textarea><button class="btn go icon" data-do="scsend">${ic('send')}</button></div></div>`}
  </div></div>`;
}

function msgHtml(m, r, st) {
  const mineMsg = (st && m.from === 'staff' && m.name === S.home.me) || (!st && m.from === 'player' && m.name === S.home.me);
  if (m.from === 'system') return `<div class="msg system"><div class="bubble">${esc(m.text)} · ${clock(m.at)}</div></div>`;
  return `<div class="msg ${m.from} ${mineMsg ? 'mine' : ''} ${m.hidden ? 'hid' : ''}">
    <div class="meta"><b>${esc(m.name)}</b>${m.from === 'staff' ? '<span class="tag" style="color:var(--cy);border-color:rgba(56,204,255,.35)">STAFF</span>' : ''}${clock(m.at)}${m.hidden ? ' · hidden from players' : ''}
      <span class="macts">${r.state !== 'solved' ? `<button data-reply="${m.id}">REPLY</button>` : ''}${st ? `<button data-hidemsg="${m.id}" data-h="${m.hidden ? 0 : 1}">${m.hidden ? 'SHOW' : 'HIDE'}</button>` : ''}</span></div>
    <div class="bubble">${m.reply ? `<div class="quote">${esc(m.reply.name)}: ${esc(m.reply.text)}</div>` : ''}${esc(m.text)}</div></div>`;
}

function personRow(p, kind, i, st) {
  const key = `${kind}:${i}`;
  const open = S.person === key && st && p.online;
  const label = { author: 'Author', target: 'Reported', member: 'Added', staff: 'Staff', area: 'Nearby' }[kind];
  return `<div class="pp ${open ? 'open' : ''}"><div class="ph" ${st && p.online ? `data-person="${key}"` : ''}>${dot(p.online)}<b>${esc(p.name)}</b><small>${st && p.online ? `#${p.online} · ` : ''}${label}</small>${st && kind === 'member' && S.r.state !== 'solved' ? `<button class="x" data-kick="${i + 1}" title="Remove from report">${ic('x')}</button>` : ''}</div>
    ${open ? `<div class="pacts">${[['goto', 'go', 'Go to'], ['bring', 'bring', 'Bring'], ['sendback', 'undo', 'Send back'], ['spectate', 'eye', 'Spectate'], ['freeze', 'ice', 'Freeze'], ['heal', 'heart', 'Heal'], ['revive', 'plus', 'Revive']].map(([a, icon, l]) => `<button data-pact="${a}" data-t="${p.online}">${ic(icon)}${l}</button>`).join('')}</div>` : ''}</div>`;
}

function pReport() {
  const r = S.r; if (!r) return '';
  const st = staff();
  const solved = r.state === 'solved';
  const chat = arr(r.chat);
  const title = S.editTitle
    ? `<input id="f-rt" class="field" maxlength="80" value="${esc(S.titleDraft)}"><button class="btn sm go" data-do="savetitle">Save</button><button class="btn sm" data-do="canceltitle">Cancel</button>`
    : `<span class="tt ${st ? 'edit' : ''}" ${st ? 'data-do="edittitle" title="Click to change the title"' : ''}>${esc(r.title)}</span>`;
  const head = `<div class="rhead"><button class="btn sm icon" data-go="${S.back}">${ic('back')}</button><span class="mut" style="font-weight:800">#${r.id}</span>${title}${tagChip(r.tag)}
    <div style="margin-left:auto;display:flex;gap:10px;align-items:center">${st ? `<div class="seg">${['new', 'progress', 'solved'].map((s) => `<button class="${r.state === s ? 'on' : ''}" data-state="${s}">${STATE[s]}</button>`).join('')}</div>` : pill(r.state)}</div></div>`;
  const tabs = st ? `<div class="tabs2"><button class="${S.tab === 'chat' ? 'on' : ''}" data-tab="chat">Chat · ${chat.length}</button><button class="${S.tab === 'log' ? 'on' : ''}" data-tab="log">Timeline · ${arr(r.log).length}</button></div>` : '';
  const LOG = { create: 'Created the report', enter: 'Joined', state: 'Set state', title: 'Changed the title', tag: 'Tagged', untag: 'Cleared the tag', hide: 'Hid message', show: 'Showed message', add: 'Added a player', kick: 'Removed a player', act: '' };
  const body = st && S.tab === 'log'
    ? `<div class="tl">${arr(r.log).slice().reverse().map((l) => `<div class="tli"><i></i><div><b>${esc(l.by)}</b> <span>${esc(LOG[l.kind] ?? l.kind)}${l.detail ? `${LOG[l.kind] ? ': ' : ''}${esc(l.kind === 'state' ? STATE[l.detail] || l.detail : l.detail)}` : ''}</span></div><time>${when(l.at)}</time></div>`).join('')}</div>`
    : `<div class="chat" id="chat">${chat.length ? chat.map((m) => msgHtml(m, r, st)).join('') : `<div class="empty">${ic('chat')}No messages yet. Say what happened.</div>`}</div>
      ${solved ? `<div class="solvedbar">${ic('check')}Solved${r.solvedBy ? ` by ${esc(r.solvedBy)}` : ''}. ${st ? 'Set it back to In progress to write again.' : 'Make a new report if you need more help.'}</div>`
        : `<div class="compose">${S.reply ? `<div class="replying">Replying to <b>${esc(S.reply.name)}</b> ${esc(S.reply.text.slice(0, 70))}<button data-do="noreply">CLEAR</button></div>` : ''}
          <div class="row"><textarea id="f-msg" class="field" maxlength="${(S.home.limits || {}).maxText || 600}" placeholder="Write a message… (Enter to send, Shift+Enter for a new line)">${esc(S.draft)}</textarea><button class="btn go icon" data-do="send">${ic('send')}</button></div>
          ${S.err ? `<div class="err">${esc(S.err)}</div>` : ''}</div>`}`;

  const ppl = [];
  if (r.by) ppl.push(personRow(r.by, 'author', 0, st));
  if (r.target) ppl.push(personRow(r.target, 'target', 0, st));
  arr(r.members).forEach((p, i) => ppl.push(personRow(p, 'member', i, st)));
  const others = arr(S.home.players);
  const sideHtml = `<div class="rside">
    <div class="card" style="padding:16px"><div class="kv"><span>ID</span><span>#${r.id}</span><span>State</span><span>${STATE[r.state]}</span><span>Opened</span><span>${when(r.at)}</span><span>Author</span><span>${esc(r.by ? r.by.name : '?')}</span>${r.solvedBy ? `<span>Solved by</span><span>${esc(r.solvedBy)}</span>` : ''}</div></div>
    ${st ? `<div><span class="lbl">Tag</span><div class="tagsel">${arr(S.home.tags).map((t) => `<button class="tag ${r.tag === t.id ? 'on' : ''}" data-tag="${r.tag === t.id ? '' : esc(t.id)}" style="color:${esc(t.color)};border-color:${esc(t.color)}55;background:${esc(t.color)}18">${esc(t.label)}</button>`).join('')}</div></div>` : ''}
    <div><div class="sect"><span class="lbl">Players</span>${st ? '<small>Click one for actions</small>' : ''}</div><div class="ppl" style="margin-top:9px">${ppl.join('')}</div>
      ${st && !solved ? `<div class="addrow" style="margin-top:8px"><select id="f-add" class="field"><option value="">Add a player to this report…</option>${others.map((p) => `<option value="${p.id}" ${String(S.addPick) === String(p.id) ? 'selected' : ''}>#${p.id} · ${esc(p.name)}</option>`).join('')}</select><button class="btn sm" data-do="add">${ic('plus')}</button></div>` : ''}</div>
    <div><span class="lbl">Staff</span><div class="ppl">${arr(r.staffPeople).length ? arr(r.staffPeople).map((p, i) => personRow(p, 'staff', i, false)).join('') : '<span class="hint">No staff yet.</span>'}</div></div>
    ${st ? `<div><div class="sect"><span class="lbl">Nearby when made</span><small>${arr(r.area).length}</small></div><div class="ppl" style="margin-top:9px">${arr(r.area).length ? arr(r.area).map((p, i) => personRow(p, 'area', i, true)).join('') : '<span class="hint">Nobody was close.</span>'}</div></div>
      ${r.pos ? `<button class="btn sm" data-pact="place">${ic('pin')}Go to where it was made</button>` : ''}` : ''}
  </div>`;
  return `<div class="body flush"><div class="rmain">${head}${tabs}${body}</div>${sideHtml}</div>`;
}

// ---------------------------------------------------------------- render
function render() {
  if (!S.open) return;
  // keep the caret where it was
  const a = document.activeElement; const fid = a && a.id && a.id.startsWith('f-') ? a.id : null;
  const sel = fid ? [a.selectionStart, a.selectionEnd] : null;
  const chatEl = $('#chat'); const nearBottom = chatEl ? chatEl.scrollHeight - chatEl.scrollTop - chatEl.clientHeight < 60 : true;
  const keepScroll = chatEl ? chatEl.scrollTop : 0;
  side();
  const P = { home: pHome, overview: pOverview, history: pHistory, stats: pStats, chat: pChat, report: pReport }[S.page] || pHome;
  $('#page').innerHTML = P();
  bind();
  const c = $('#chat'); if (c) c.scrollTop = nearBottom ? c.scrollHeight : keepScroll;
  if (fid) { const el = document.getElementById(fid); if (el) { el.focus(); try { el.setSelectionRange(sel[0], sel[1]); } catch (e) {} } }
}
function scrollDown() { const c = $('#chat'); if (c) c.scrollTop = c.scrollHeight; }

let qTimer = null;
function bind() {
  const on = (id, f) => { const el = document.getElementById(id); if (el) el.oninput = () => f(el.value); };
  on('f-title', (v) => { S.title = v; });
  on('f-text', (v) => { S.text = v; });
  on('f-msg', (v) => { S.draft = v; });
  on('f-sc', (v) => { S.scText = v; });
  on('f-rt', (v) => { S.titleDraft = v; });
  const t = $('#f-target'); if (t) t.onchange = () => { S.target = t.value; };
  const ad = $('#f-add'); if (ad) ad.onchange = () => { S.addPick = ad.value; };
  on('f-q', (v) => { S.q = v; clearTimeout(qTimer); qTimer = setTimeout(async () => { await loadList(); render(); }, 300); });
  on('f-hq', (v) => { S.hq = v; clearTimeout(qTimer); qTimer = setTimeout(() => go('history'), 300); });
  const enterSends = (id, f) => { const el = document.getElementById(id); if (el) el.onkeydown = (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); f(); } }; };
  enterSends('f-msg', sendMsg);
  enterSends('f-sc', sendStaff);
  enterSends('f-rt', saveTitle);
}

// ---------------------------------------------------------------- doing
async function sendMsg() {
  const text = S.draft.trim(); if (!text || !S.r) return;
  const r = await act('msg', { id: S.r.id, text, reply: S.reply ? S.reply.id : null });
  if (r.ok) { S.draft = ''; S.reply = null; S.err = ''; } else S.err = r.why || 'Not sent.';
  render();
}
async function sendStaff() {
  const text = S.scText.trim(); if (!text) return;
  const r = await act('staffSay', { text });
  if (r.ok) S.scText = ''; else toast({ title: 'Staff chat', text: r.why, kind: 'warn' });
  render();
}
async function saveTitle() {
  const r = await act('title', { id: S.r.id, title: S.titleDraft });
  if (r.ok) S.editTitle = false; else toast({ title: 'Title', text: r.why, kind: 'warn' });
  render();
}
async function staffDo(op, a, okText) {
  const r = await act(op, { id: S.r.id, ...a });
  if (!r.ok) toast({ title: 'Report', text: r.why || 'That didn\'t work.', kind: 'warn' });
  else if (okText) toast({ title: 'Report', text: okText, kind: 'ok' });
  render();
  return r;
}

document.addEventListener('click', async (e) => {
  const b = e.target.closest('[data-go],[data-do],[data-open],[data-quick],[data-filter],[data-tab],[data-state],[data-tag],[data-reply],[data-hidemsg],[data-person],[data-pact],[data-kick]');
  if (!b) return;
  const d = b.dataset;
  if (d.kick) { e.stopPropagation(); await staffDo('kick', { index: +d.kick }); return; }
  if (d.go) return go(d.go);
  if (d.open) return go('report', +d.open);
  if (d.quick) { S.quick = S.quick === +d.quick ? null : +d.quick; S.err = ''; return render(); }
  if (d.filter) { S.filter = d.filter; await loadList(); return render(); }
  if (d.tab) { S.tab = d.tab; render(); if (d.tab === 'chat') scrollDown(); return; }
  if (d.state) return staffDo('state', { state: d.state });
  if (d.tag !== undefined) return staffDo('tag', { tag: d.tag });
  if (d.reply) { const m = arr(S.r && S.r.chat).find((x) => x.id === +d.reply); if (m) { S.reply = { id: m.id, name: m.name, text: m.text }; render(); const f = $('#f-msg'); if (f) f.focus(); } return; }
  if (d.hidemsg) return staffDo('hidemsg', { mid: +d.hidemsg, hidden: d.h === '1' });
  if (d.person) { S.person = S.person === d.person ? null : d.person; return render(); }
  if (d.pact) return staffDo('act', { action: d.pact, target: d.t ? +d.t : null }, { goto: 'On your way.', bring: 'Brought.', place: 'On your way.' }[d.pact]);
  switch (d.do) {
    case 'close': post('close'); break;
    case 'hide': post('hide'); break;
    case 'custom': S.quick = null; render(); break;
    case 'create': {
      S.busy = true; S.err = ''; render();
      const r = await act('create', { quick: S.quick, title: S.title, text: S.text, target: S.target ? +S.target : null });
      S.busy = false;
      if (r.ok) { S.title = ''; S.text = ''; S.target = ''; S.quick = null; toast({ title: 'Report sent', text: r.why, kind: 'ok' }); return go('report', r.data && r.data.id); }
      S.err = r.why || 'Not sent.'; render(); break;
    }
    case 'send': sendMsg(); break;
    case 'scsend': sendStaff(); break;
    case 'noreply': S.reply = null; render(); break;
    case 'edittitle': S.editTitle = true; S.titleDraft = S.r.title; render(); { const f = $('#f-rt'); if (f) { f.focus(); f.select(); } } break;
    case 'canceltitle': S.editTitle = false; render(); break;
    case 'savetitle': saveTitle(); break;
    case 'add': if (S.addPick) { const r = await staffDo('add', { player: +S.addPick }); if (r.ok) S.addPick = ''; render(); } break;
    case 'duty': { const r = await act('duty', { on: !S.home.duty }); if (r.ok) { S.home.duty = !S.home.duty; toast({ title: 'Reports', text: r.why, kind: 'ok' }); } render(); break; }
    default: break;
  }
});

// ---------------------------------------------------------------- keys the browser may not get (see client.luau)
let lastNativeKey = -1e9;
document.addEventListener('keydown', (e) => {
  if (e.isTrusted) lastNativeKey = performance.now();
  if (e.key === 'Escape' && S.open) { if (S.editTitle) { S.editTitle = false; render(); } else post('close'); }
}, true);
function typeInto(el, put, back) {
  let from = el.selectionStart ?? el.value.length; const to = el.selectionEnd ?? el.value.length;
  if (back && from === to) from = Math.max(0, from - 1);
  if (put && el.maxLength > 0 && el.value.length - (to - from) + put.length > el.maxLength) return;
  el.setRangeText(put, from, to, 'end');
  el.dispatchEvent(new Event('input', { bubbles: true }));
}
function handedKeys(d) {
  const at = performance.now();
  setTimeout(() => {
    if (lastNativeKey >= at - 150) return;
    const el = document.activeElement;
    const field = el && (el.tagName === 'INPUT' || el.tagName === 'TEXTAREA') ? el : null;
    for (const c of String((d && d.text) || '')) {
      if (c === '\x1b') { post('close'); return; }
      if (!field) continue;
      if (c === '\b') typeInto(field, '', true);
      else if (c === '\r' || c === '\n') { if (field.onkeydown) field.onkeydown({ key: 'Enter', shiftKey: false, preventDefault() {} }); else if (field.tagName === 'TEXTAREA') typeInto(field, '\n', false); }
      else if (c >= ' ') typeInto(field, c, false);
    }
    if (field) for (const k of arr(d && d.keys)) {
      const p = { left: field.selectionStart - 1, right: field.selectionEnd + 1, home: 0, end: field.value.length }[k];
      if (p !== undefined) { const q = Math.max(0, Math.min(field.value.length, p)); field.setSelectionRange(q, q); }
      else if (k === 'delete') { const s = field.selectionStart; field.setRangeText('', s, Math.min(field.value.length, s + 1), 'end'); field.dispatchEvent(new Event('input', { bubbles: true })); }
    }
  }, 60);
}

// ---------------------------------------------------------------- toasts, ping, banner, size
function toast(t) {
  if (!t || !t.text) return;
  const el = document.createElement('div');
  el.className = `toast ${t.kind || ''}`;
  el.innerHTML = `<b>${esc(t.title || 'Reports')}</b>${esc(t.text)}`;
  $('#toasts').appendChild(el);
  setTimeout(() => el.remove(), 6000);
}
function ping() {
  try {
    const a = new AudioContext(); const o = a.createOscillator(); const g = a.createGain();
    o.type = 'sine'; o.frequency.value = 880; g.gain.value = 0.0001;
    o.connect(g); g.connect(a.destination); o.start();
    g.gain.exponentialRampToValueAtTime(0.12, a.currentTime + 0.02);
    o.frequency.setValueAtTime(1320, a.currentTime + 0.12);
    g.gain.exponentialRampToValueAtTime(0.0001, a.currentTime + 0.4);
    o.stop(a.currentTime + 0.45);
  } catch (e) {}
}
function banner() {
  const b = $('#banner');
  if (!S.hidden || !S.r) { b.classList.add('hidden'); return; }
  b.classList.remove('hidden');
  b.innerHTML = `<div class="mark">${ic('flag')}</div><div><b>Report #${S.r.id} open</b><small>Press <kbd>${esc((S.home.hideKey || 'J').toUpperCase())}</kbd> or /report to show it</small></div>${S.unread ? `<span class="n">${S.unread}</span>` : ''}`;
}
function fit() {
  const s = Math.min(innerWidth / 1920, innerHeight / 1080) * 1.12;
  $('#panel').style.transform = `translate(-50%,-50%) scale(${Math.min(1.2, Math.max(0.45, s))})`;
  const t = Math.max(0.6, Math.min(1, innerHeight / 1080));
  $('#toasts').style.zoom = t; $('#banner').style.zoom = t;
}
addEventListener('resize', fit); fit();

function setVisible(v) {
  S.open = v;
  $('#panel').classList.toggle('hidden', !v); $('#shade').classList.toggle('hidden', !v);
}

let listTimer = null;
addEventListener('message', (ev) => {
  const m = ev.data || {}; const d = m.data;
  switch (m.action) {
    case 'typed': if (S.open) handedKeys(d); break;
    case 'open':
      S.home = (d && d.home) || {}; S.view = d && d.view === 'staff' ? 'staff' : 'player';
      if (S.home.counts) S.counts = S.home.counts;
      S.hidden = false; S.r = null; banner(); setVisible(true);
      go(S.view === 'staff' && staff() ? 'overview' : 'home');
      break;
    case 'show': S.hidden = false; S.unread = 0; banner(); setVisible(true); render(); scrollDown(); break;
    case 'hide': S.hidden = true; setVisible(false); banner(); break;
    case 'close': S.hidden = false; S.r = null; setVisible(false); banner(); break;
    case 'done': { const f = pending.get(d.rid); if (f) { pending.delete(d.rid); f({ ok: d.ok, why: d.why, data: d.data }); } break; }
    case 'report':
      if (S.r && d && d.id === S.r.id) {
        const grew = arr(d.chat).length > arr(S.r.chat).length;
        S.r = d;
        if (S.hidden) { if (grew) { S.unread += 1; ping(); } banner(); } else if (S.open && S.page === 'report') render();
      }
      break;
    case 'gone': if (S.r && S.r.id === d) { S.r = null; S.hidden = false; banner(); if (S.open) go('home'); } break;
    case 'counts': S.counts = d || S.counts; if (S.open) side(); break;
    case 'listChanged': if (S.open && S.page === 'overview') { clearTimeout(listTimer); listTimer = setTimeout(async () => { await loadList(); if (S.page === 'overview') render(); }, 250); } break;
    case 'staffChat':
      if (S.open && S.page === 'chat') { S.sc.push(d); render(); } else { S.scUnread += 1; if (S.open) side(); }
      break;
    case 'toast': if (S.open) toast(d); break;
    case 'ping': ping(); break;
    default: break;
  }
});
