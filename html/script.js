// script.js — VULTURE NUI controller
'use strict';

const TOOLS = [
  { id: 'signalScan',   icon: '📡', name: 'Signal Scan',    desc: 'Passive RF sweep of the area' },
  { id: 'doorHack',     icon: '🔓', name: 'Door Hack',      desc: 'Bypass a nearby electronic lock' },
  { id: 'nfcClone',     icon: '🏷', name: 'NFC Clone',      desc: 'Skim the nearest NPC\'s tag' },
  { id: 'radioJam',     icon: '📶', name: 'Radio Jam',      desc: 'Suppress radios in the area' },
  { id: 'subghzReplay', icon: '🔁', name: 'Sub-GHz Replay', desc: 'Replay the stored tag at a door' },
];

let selectedIndex = 0;
let isOpen = false;

const $ = id => document.getElementById(id);

// ── Render (built once; selection is updated in place) ─────────────────────
function buildList() {
  const body = $('screen-body');
  body.innerHTML = '';
  TOOLS.forEach((t, i) => {
    const row = document.createElement('div');
    row.className = 'tool-row';
    row.dataset.index = i;
    row.innerHTML = `<span class="tool-icon">${t.icon}</span><span class="tool-name">${t.name}</span>`;
    row.addEventListener('click', () => { select(i); activate(); });
    row.addEventListener('mouseenter', () => select(i));
    body.appendChild(row);
  });
  select(0);
}

function select(i) {
  selectedIndex = (i + TOOLS.length) % TOOLS.length;
  document.querySelectorAll('.tool-row').forEach((row, idx) => {
    row.classList.toggle('selected', idx === selectedIndex);
  });
  const t = TOOLS[selectedIndex];
  $('screen-title').textContent = `${t.icon} ${t.name.toUpperCase()}`;
  $('screen-desc').textContent  = t.desc;
}

function nav(dir) { select(selectedIndex + dir); }

// ── NUI callbacks ──────────────────────────────────────────────────────────
function post(endpoint) {
  return fetch(`https://${GetParentResourceName()}/${endpoint}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({}),
  });
}

function activate() {
  const tool = TOOLS[selectedIndex];
  if (!tool || !isOpen) return;
  setStatus('BUSY', 'status-busy');
  post(tool.id).catch(() => setStatus('ERR', 'status-err'));
}

function closeUI() {
  if (!isOpen) return;
  post('close').catch(() => {});
}

function setStatus(text, cls) {
  const el = $('screen-status');
  el.textContent = text;
  el.className = cls;
}

// ── Wiring ─────────────────────────────────────────────────────────────────
$('btn-up').addEventListener('click',    () => nav(-1));
$('btn-left').addEventListener('click',  () => nav(-1));
$('btn-right').addEventListener('click', () => nav(1));
$('btn-down').addEventListener('click',  () => nav(1));
$('btn-ok').addEventListener('click',    activate);
$('btn-back').addEventListener('click',  closeUI);
$('btn-x').addEventListener('click',     closeUI);

document.addEventListener('keydown', e => {
  if (!isOpen) return;
  if (e.key === 'ArrowUp'   || e.key === 'w' || e.key === 'W') nav(-1);
  if (e.key === 'ArrowDown' || e.key === 's' || e.key === 'S') nav(1);
  if (e.key === 'Enter')  activate();
  if (e.key === 'Escape') closeUI();
});

window.addEventListener('message', e => {
  if (e.data.action === 'open') {
    isOpen = true;
    select(0);
    setStatus('READY', 'status-ok');
    $('vulture-wrap').classList.remove('hidden');
  } else if (e.data.action === 'close') {
    isOpen = false;
    $('vulture-wrap').classList.add('hidden');
  }
});

buildList();
