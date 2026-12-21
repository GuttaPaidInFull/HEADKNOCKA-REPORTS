// HEADKNOCKA-REPORTS page 1.0.0
const $ = (q) => document.querySelector(q);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const post = (name, body) => fetch(`/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body || {}) }).then((r) => r.json()).catch(() => null);
// Luau sends an empty list as {}: always arrays here.
const arr = (v) => (Array.isArray(v) ? v : v && typeof v === 'object' ? Object.values(v) : []);
const ago = (t) => { const s = Math.max(0, Math.floor(Date.now() / 1000 - t)); return s < 60 ? 'just now' : s < 3600 ? `${Math.floor(s / 60)} min ago` : s < 86400 ? `${Math.floor(s / 3600)} h ago` : `${Math.floor(s / 86400)} d ago`; };

const S = { open: false, view: 'player', tab: 'new', state: null, cat: null, target: '', text: '', sel: null, filter: 'open', list: [], counts: { open: 0, claimed: 0 }, err: '', reply: '', note: '', busy: false };
let rid = 0;
const pending = new Map();
function act(op, a) {
  rid += 1; const id = rid;
  S.busy = true;
  return new Promise((done) => { pending.set(id, done); post('do', { op, a: { ...a, view: S.view }, rid: id }); setTimeout(() => { if (pending.has(id)) { pending.delete(id); S.busy = false; done({ ok: false, why: 'No answer from the server.' }); } }, 8000); });
}

function tabs() {
  const t = S.view === 'staff'
    ? [['open', `Open<span class="n">${S.counts.open + S.counts.claimed}</span>`], ['closed', 'Closed'], ['all', 'All']]
    : [['new', 'New report'], ['mine', `My reports${arr(S.state && S.state.mine).filter((r) => r.status !== 'closed').length ? `<span class="n">${arr(S.state.mine).filter((r) => r.status !== 'closed').length}</span>` : ''}`]];
  const cur = S.view === 'staff' ? S.filter : S.tab;
  $('#tabs').innerHTML = t.map(([id, label]) => `<button class="${cur === id ? 'on' : ''}" data-tab="${id}">${label}</button>`).join('');
  $('#sub').textContent = S.view === 'staff' ? 'Staff view · claim, answer, go to, close' : "Tell staff what's going on";
}

function itemHtml(r, staff) {
  const who = staff ? `${r.by ? `<span class="dot ${r.by.online ? 'on' : ''}"></span> ${esc(r.by.name)}` : '?'}${r.target ? ` → ${esc(r.target.name || r.target)}` : ''}` : (r.target ? `About ${esc(r.target)}` : esc(r.cat));
  return `<div class="item ${S.sel === r.id ? 'on' : ''}" data-sel="${r.id}">
    <div class="top"><span class="id">#${r.id}</span><span class="meta">${esc(r.cat)}</span><span class="pill ${r.status}">${r.status}</span></div>
    <div class="t">${esc(r.text)}</div>
    <div class="meta">${who} · ${ago(r.at)}${r.claimedBy ? ` · ${esc(r.claimedBy)}` : r.staff ? ` · ${esc(r.staff)}` : ''}</div></div>`;
}

function threadHtml(r) {
  return `<div class="first">${esc(r.text)}</div><div class="thread">${arr(r.msgs).map((m) => `<div class="msg ${m.from}"><small>${esc(m.name)} · ${ago(m.at)}</small>${esc(m.text)}</div>`).join('')}</div>${r.note ? `<div class="hint">Closing note: ${esc(r.note)}</div>` : ''}`;
}

function renderPlayer() {
  const st = S.state || {};
  const cats = arr(st.cats);
  if (!S.cat && cats.length) S.cat = cats[0].id;
  const cat = cats.find((c) => c.id === S.cat) || {};
  const mine = arr(st.mine);
  const main = $('#main'); main.className = '';
  if (S.tab === 'new') {
    main.innerHTML = `<section class="col">
      <h2>New report</h2>
      <span class="lbl">What is it about?</span>
      <div class="chips">${cats.map((c) => `<button class="chip ${S.cat === c.id ? 'on' : ''}" data-cat="${esc(c.id)}">${esc(c.label)}</button>`).join('')}</div>
      ${cat.player ? `<span class="lbl">Which player?</span><select id="target"><option value="">Pick a player (or describe them below)</option>${arr(st.players).map((p) => `<option value="${p.id}" ${String(S.target) === String(p.id) ? 'selected' : ''}>#${p.id} · ${esc(p.name)}</option>`).join('')}</select>` : ''}
      <span class="lbl">What happened?</span>
      <textarea id="text" maxlength="${st.maxText || 600}" placeholder="What happened, where, and when. The more staff know, the faster they can help.">${esc(S.text)}</textarea>
      <div class="row"><button class="btn go" data-do="send" ${S.busy ? 'disabled' : ''}>Send report</button><span class="hint">Where you stand is sent with it.</span></div>
      ${S.err ? `<span class="err">${esc(S.err)}</span>` : ''}
    </section>
    <section class="col"><h2>Your latest</h2><div class="list">${mine.length ? mine.slice(0, 6).map((r) => itemHtml(r, false)).join('') : '<div class="empty">No reports yet.</div>'}</div></section>`;
  } else {
    const r = mine.find((x) => x.id === S.sel) || mine[0];
    if (r) S.sel = r.id;
    main.innerHTML = `<section class="col"><h2>My reports</h2><div class="list">${mine.length ? mine.map((x) => itemHtml(x, false)).join('') : '<div class="empty">No reports yet.</div>'}</div></section>
    <section class="col">${r ? `<h2>Report #${r.id}</h2><div class="kv"><span>Kind</span><span>${esc(r.cat)}</span><span>Status</span><span>${esc(r.status)}${r.staff ? ` · ${esc(r.staff)}` : ''}</span>${r.target ? `<span>About</span><span>${esc(r.target)}</span>` : ''}<span>Sent</span><span>${ago(r.at)}</span></div>${threadHtml(r)}
      ${r.status !== 'closed' ? `<textarea id="reply" style="min-height:calc(70px*var(--s))" placeholder="Add something for staff">${esc(S.reply)}</textarea><div class="row"><button class="btn go" data-do="preply">Send</button></div>` : ''}${S.err ? `<span class="err">${esc(S.err)}</span>` : ''}` : '<div class="empty">Pick a report.</div>'}</section>`;
  }
}

function renderStaff() {
  const list = arr(S.list);
  const r = list.find((x) => x.id === S.sel) || list[0];
  if (r) S.sel = r.id;
  const main = $('#main'); main.className = '';
  main.innerHTML = `<section class="col"><h2>${S.filter === 'closed' ? 'Closed' : S.filter === 'all' ? 'All reports' : 'Waiting'}</h2><div class="list">${list.length ? list.map((x) => itemHtml(x, true)).join('') : '<div class="empty">Nothing here. Good city.</div>'}</div></section>
  <section class="col">${r ? `<h2>Report #${r.id}</h2>
    <div class="kv"><span>From</span><span><span class="dot ${r.by && r.by.online ? 'on' : ''}"></span> ${esc(r.by ? r.by.name : '?')}${r.by && r.by.online ? ` (#${r.by.online})` : ' (offline)'}</span>
    ${r.target ? `<span>About</span><span><span class="dot ${r.target.online ? 'on' : ''}"></span> ${esc(r.target.name)}${r.target.online ? ` (#${r.target.online})` : ' (offline)'}</span>` : ''}
    <span>Kind</span><span>${esc(r.cat)}</span><span>Status</span><span>${esc(r.status)}${r.claimedBy ? ` · ${esc(r.claimedBy)}` : ''}</span><span>Sent</span><span>${ago(r.at)}</span></div>
    <div class="row">
      ${r.status === 'open' ? '<button class="btn sm go" data-op="claim">Claim</button>' : ''}
      <button class="btn sm" data-op="goto" ${r.by && r.by.online ? '' : 'disabled'}>Go to reporter</button>
      <button class="btn sm" data-op="bring" ${r.by && r.by.online ? '' : 'disabled'}>Bring reporter</button>
      ${r.target ? `<button class="btn sm" data-op="goto" data-who="target" ${r.target.online ? '' : 'disabled'}>Go to reported</button>` : ''}
      ${r.pos ? '<button class="btn sm" data-op="place">Where it was sent</button>' : ''}
    </div>
    ${threadHtml(r)}
    ${r.status !== 'closed' ? `<textarea id="reply" style="min-height:calc(70px*var(--s))" placeholder="Answer ${esc(r.by ? r.by.name : 'them')} (they see it in /report)">${esc(S.reply)}</textarea>
      <div class="row"><button class="btn go sm" data-op="reply">Send answer</button><input id="note" style="flex:1;min-width:0" placeholder="Closing note (optional)" value="${esc(S.note)}"><button class="btn bad sm" data-op="close">Close</button></div>`
      : '<div class="row"><button class="btn sm" data-op="reopen">Reopen</button></div>'}
    ${S.err ? `<span class="err">${esc(S.err)}</span>` : ''}` : '<div class="empty">Pick a report.</div>'}</section>`;
}

function render() {
  if (!S.open) return;
  tabs();
  if (S.view === 'staff') renderStaff(); else renderPlayer();
  bind();
}

function bind() {
  const t = $('#text'); if (t) t.oninput = () => { S.text = t.value; };
  const tg = $('#target'); if (tg) tg.onchange = () => { S.target = tg.value; };
  const rp = $('#reply'); if (rp) rp.oninput = () => { S.reply = rp.value; };
  const nt = $('#note'); if (nt) nt.oninput = () => { S.note = nt.value; };
}

async function refreshStaff() {
  const r = await act('list', { filter: S.filter });
  if (r && r.ok === false && r.why) S.err = r.why;
}

document.addEventListener('click', async (e) => {
  const b = e.target.closest('button, .item'); if (!b) return;
  if (b.dataset.do === 'close') { post('close'); return; }
  if (b.dataset.tab) {
    S.err = ''; S.sel = null; S.reply = '';
    if (S.view === 'staff') { S.filter = b.dataset.tab; await refreshStaff(); } else S.tab = b.dataset.tab;
    render(); return;
  }
  if (b.dataset.cat) { S.cat = b.dataset.cat; render(); return; }
  if (b.dataset.sel) { S.sel = +b.dataset.sel; S.reply = ''; S.err = ''; if (S.view === 'player') S.tab = 'mine'; render(); return; }
  if (b.dataset.do === 'send') {
    S.err = '';
    const r = await act('submit', { cat: S.cat, target: S.target ? +S.target : null, text: S.text });
    if (r.ok) { S.text = ''; S.target = ''; S.tab = 'mine'; S.sel = null; } else S.err = r.why || 'Not sent.';
    render(); return;
  }
  if (b.dataset.do === 'preply') {
    const r = await act('preply', { id: S.sel, text: S.reply });
    if (r.ok) S.reply = ''; else S.err = r.why || 'Not sent.';
    render(); return;
  }
  if (b.dataset.op) {
    S.err = '';
    const op = b.dataset.op;
    const r = await act(op, { id: S.sel, who: b.dataset.who, text: S.reply, note: S.note });
    if (r.ok) { if (op === 'reply') S.reply = ''; if (op === 'close') S.note = ''; } else S.err = r.why || 'That didn\'t work.';
    if (op !== 'goto' && op !== 'bring' && op !== 'place') { await refreshStaff(); }
    render();
  }
});

// ---- keys the browser may not get (see client.luau) ----
let lastNativeKey = -1e9;
document.addEventListener('keydown', (e) => {
  if (e.isTrusted) lastNativeKey = performance.now();
  if (e.key === 'Escape' && S.open) post('close');
}, true);
function typeInto(el, put, back) {
  let from = el.selectionStart ?? el.value.length, to = el.selectionEnd ?? el.value.length;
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
      else if (c === '\r' || c === '\n') { if (field.tagName === 'TEXTAREA') typeInto(field, '\n', false); }
      else if (c >= ' ') typeInto(field, c, false);
    }
    if (field) for (const k of arr(d && d.keys)) {
      const p = { left: field.selectionStart - 1, right: field.selectionEnd + 1, home: 0, end: field.value.length }[k];
      if (p !== undefined) { const q = Math.max(0, Math.min(field.value.length, p)); field.setSelectionRange(q, q); }
      else if (k === 'delete') { const s = field.selectionStart; field.setRangeText('', s, Math.min(field.value.length, s + 1), 'end'); field.dispatchEvent(new Event('input', { bubbles: true })); }
    }
  }, 60);
}

function toast(t) {
  const el = document.createElement('div');
  el.className = `toast ${t.kind || ''}`;
  el.innerHTML = `<b>${esc(t.title || 'Reports')}</b>${esc(t.text)}`;
  $('#toasts').appendChild(el);
  setTimeout(() => el.remove(), 6000);
}
function ping() {
  try {
    const a = new AudioContext(), o = a.createOscillator(), g = a.createGain();
    o.type = 'sine'; o.frequency.value = 880; g.gain.value = 0.0001;
    o.connect(g); g.connect(a.destination); o.start();
    g.gain.exponentialRampToValueAtTime(0.12, a.currentTime + 0.02);
    o.frequency.setValueAtTime(1320, a.currentTime + 0.12);
    g.gain.exponentialRampToValueAtTime(0.0001, a.currentTime + 0.4);
    o.stop(a.currentTime + 0.45);
  } catch (e) {}
}

addEventListener('message', (ev) => {
  const m = ev.data || {}; const d = m.data;
  if (m.action === 'typed') { if (S.open) handedKeys(d); return; }
  if (m.action === 'open') { S.open = true; S.view = d === 'staff' ? 'staff' : 'player'; S.err = ''; S.sel = null; if (S.view === 'player') S.tab = 'new'; else S.filter = 'open'; $('#app').classList.remove('hidden'); render(); }
  else if (m.action === 'close') { S.open = false; $('#app').classList.add('hidden'); }
  else if (m.action === 'state') { S.state = d; if (d.list) S.list = arr(d.list); if (d.counts) S.counts = d.counts; render(); }
  else if (m.action === 'counts') { S.counts = d; if (S.open) tabs(); }
  else if (m.action === 'done') {
    const f = pending.get(d.rid);
    if (f) { pending.delete(d.rid); S.busy = false; f({ ok: d.ok, why: d.why }); }
    if (d.ok && d.why && typeof d.why === 'object') { if (d.why.list) S.list = arr(d.why.list); if (d.why.counts) S.counts = d.why.counts; }
  }
  else if (m.action === 'toast') { if (S.open) toast(d); }
  else if (m.action === 'ping') ping();
});
