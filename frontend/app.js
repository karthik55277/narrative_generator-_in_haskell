/**
 * app.js — Behavioral Narrative Generator Dashboard
 * Polls Flask /alerts every 3 seconds and renders live updates.
 */

const API_BASE   = "http://127.0.0.1:5000";
const POLL_MS    = 3000;
const seenIds    = new Set();
let   stats      = { total: 0, critical: 0, high: 0, medium: 0, normal: 0 };

// ── DOM refs ──────────────────────────────────────────────────────
const feed       = document.getElementById("alert-feed");
const dot        = document.getElementById("connection-dot");
const connLabel  = document.getElementById("connection-label");
const lastUpd    = document.getElementById("last-updated");

// ── Polling ───────────────────────────────────────────────────────
async function fetchAlerts() {
  try {
    const res  = await fetch(`${API_BASE}/alerts`);
    const data = await res.json();
    setConnected(true);
    processAlerts(data);
  } catch {
    setConnected(false);
  }
}

function processAlerts(alerts) {
  // alerts is newest-first from the API
  const fresh = alerts.filter(a => !seenIds.has(a.id));
  if (fresh.length === 0) return;

  // Remove empty state placeholder
  const empty = feed.querySelector(".empty-state");
  if (empty) empty.remove();

  fresh.forEach(alert => {
    seenIds.add(alert.id);
    updateMetricCards(alert.metrics, alert.severity);
    updateStats(alert);
    prependAlertItem(alert);
  });

  lastUpd.textContent = "Updated " + new Date().toLocaleTimeString();
}

// ── Metric Cards ──────────────────────────────────────────────────
function updateMetricCards(m, severity) {
  setMetric("cpu",    m.cpu.toFixed(1) + "%",  m.cpu / 100,       m.cpu > 85 ? severity : null);
  setMetric("mem",    m.memory.toFixed(1) + "%", m.memory / 100,  m.memory > 88 ? severity : null);
  setMetric("logins", m.logins,                  Math.min(m.logins / 40, 1), m.logins > 10 ? severity : null);
  setMetric("net",    m.network.toFixed(0) + " MB/s", m.network / 500, m.network > 380 ? severity : null);
}

function setMetric(key, value, ratio, alertSev) {
  document.getElementById(`val-${key}`).textContent = value;

  const bar  = document.getElementById(`bar-${key}`);
  bar.style.width = (ratio * 100).toFixed(1) + "%";
  bar.style.background = barColor(ratio);

  const card = document.getElementById(`card-${key}`);
  card.className = "metric-card" + (alertSev ? ` alert-${alertSev}` : "");
}

function barColor(ratio) {
  if (ratio > 0.85) return "var(--critical)";
  if (ratio > 0.70) return "var(--high)";
  if (ratio > 0.50) return "var(--medium)";
  return "var(--accent)";
}

// ── Stats ─────────────────────────────────────────────────────────
function updateStats(alert) {
  stats.total++;
  if (!alert.is_anomaly) {
    stats.normal++;
  } else {
    stats[alert.severity] = (stats[alert.severity] || 0) + 1;
  }
  document.getElementById("stat-total").textContent    = stats.total;
  document.getElementById("stat-critical").textContent = stats.critical;
  document.getElementById("stat-high").textContent     = stats.high;
  document.getElementById("stat-medium").textContent   = stats.medium;
  document.getElementById("stat-normal").textContent   = stats.normal;
}

// ── Alert Item ────────────────────────────────────────────────────
function prependAlertItem(alert) {
  const sev  = alert.severity || "low";
  const time = new Date(alert.time).toLocaleTimeString();
  const m    = alert.metrics;

  const el = document.createElement("div");
  el.className = `alert-item sev-${sev}`;
  el.innerHTML = `
    <div class="alert-stripe"></div>
    <div class="alert-content">
      <div class="alert-top">
        <span class="alert-badge">${sev}</span>
        <span class="alert-id">#${alert.id}</span>
        <span class="alert-time">${time}</span>
      </div>
      <div class="alert-msg">${escapeHtml(alert.message)}</div>
      <div class="alert-metrics">
        <span>CPU: ${m.cpu.toFixed(1)}%</span>
        <span>MEM: ${m.memory.toFixed(1)}%</span>
        <span>LOGINS: ${m.logins}</span>
        <span>NET: ${m.network.toFixed(0)} MB/s</span>
        <span>SCORE: ${(alert.anomaly_score * 100).toFixed(1)}%</span>
      </div>
    </div>`;

  feed.insertBefore(el, feed.firstChild);

  // Keep feed to 30 items max
  while (feed.children.length > 30) feed.removeChild(feed.lastChild);
}

// ── Connection Status ─────────────────────────────────────────────
function setConnected(ok) {
  dot.className   = ok ? "dot dot-green" : "dot dot-red";
  connLabel.textContent = ok ? "Live" : "Disconnected";
  if (!ok) lastUpd.textContent = "Connection lost — retrying...";
}

// ── Helpers ───────────────────────────────────────────────────────
function escapeHtml(str) {
  return str.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
}

function clearAlerts() {
  feed.innerHTML = '<div class="empty-state">Feed cleared. Waiting for new alerts...</div>';
  seenIds.clear();
  stats = { total: 0, critical: 0, high: 0, medium: 0, normal: 0 };
  ["stat-total","stat-critical","stat-high","stat-medium","stat-normal"]
    .forEach(id => document.getElementById(id).textContent = "0");
}

// ── Start ─────────────────────────────────────────────────────────
fetchAlerts();
setInterval(fetchAlerts, POLL_MS);
