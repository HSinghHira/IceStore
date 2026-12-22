// Headstarr start-up for IceStore.
//
// Headstarr reads one JSON file. ZimaOS sets apps up with variables, so this
// writes /config/headstarr.config.json from them on every start and then
// runs Headstarr. A config file the person wrote themselves (one without the
// "_icestore" key) is used as it is and the variables are ignored.
//
// While a required value (a Jellyfin API key, a Radarr or Sonarr API key) is
// missing, Headstarr would refuse to start and the container would restart
// over and over; instead a small page on the same port says what to fill in.
import { existsSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { createServer } from 'node:http';

const env = (name, def = '') => {
  const v = process.env[name];
  return v === undefined || v.trim() === '' ? def : v.trim();
};
const num = (name, def) => {
  const n = Number(env(name, String(def)));
  return Number.isFinite(n) ? n : def;
};
const bool = (name, def) => /^(1|true|yes|on)$/i.test(env(name, def ? 'true' : 'false'));
const noSlash = (u) => u.replace(/\/+$/, '');

const file = process.env.HEADSTARR_CONFIG || '/config/headstarr.config.json';
const port = num('PORT', 8097);
const log = (m) => console.log(`[icestore] ${m}`);

function ownFile() {
  if (!existsSync(file)) return false;
  try {
    return JSON.parse(readFileSync(file, 'utf8').replace(/^\uFEFF/, ''))._icestore !== true;
  } catch {
    return true; // a file we can't read is not ours to overwrite
  }
}

function mapping(fromVar, toVar, defFrom = '', defTo = '') {
  const from = env(fromVar, defFrom);
  const to = env(toVar, defTo);
  return from && to && from !== to ? [{ from: noSlash(from), to: noSlash(to) }] : [];
}

function build() {
  const missing = [];
  const arrs = [];
  for (const [type, def, defCat] of [['radarr', 'http://host.docker.internal:6828', 'radarr'],
                                     ['sonarr', 'http://host.docker.internal:6827', 'tv-sonarr']]) {
    const P = type.toUpperCase();
    const key = env(`${P}_API_KEY`);
    if (!key) continue;
    arrs.push({
      name: type, type, url: noSlash(env(`${P}_URL`, def)), apiKey: key,
      category: env(`${P}_CATEGORY`, defCat),
      pathMappings: mapping(`${P}_PATH_FROM`, `${P}_PATH_TO`),
    });
  }
  if (!arrs.length) missing.push('RADARR_API_KEY or SONARR_API_KEY (at least one)');
  if (!env('JELLYFIN_API_KEY')) missing.push('JELLYFIN_API_KEY');
  const publicUrl = noSlash(env('PUBLIC_URL'));
  if (!/^https?:\/\//i.test(publicUrl) || publicUrl.includes('[')) missing.push('PUBLIC_URL (like http://192.168.1.10:7337)');

  const cfg = {
    _icestore: true,
    logLevel: env('LOG_LEVEL', 'info'),
    pollSeconds: num('POLL_SECONDS', 10),
    stateFile: './headstarr-state.json',
    server: {
      bind: '0.0.0.0', port, publicBaseUrl: publicUrl,
      statusPage: env('STATUS_PAGE', 'on'), statusPassword: env('STATUS_PASSWORD'),
    },
    downloadClient: {
      type: 'qbittorrent',
      url: noSlash(env('QBITTORRENT_URL', 'http://host.docker.internal:6805')),
      username: env('QBITTORRENT_USERNAME', 'admin'),
      password: env('QBITTORRENT_PASSWORD'),
      manageOrdering: bool('MANAGE_ORDERING', true),
      pathMappings: mapping('QBITTORRENT_PATH_FROM', 'QBITTORRENT_PATH_TO', '/downloads', '/DATA/Downloads'),
    },
    arrs,
    jellyfin: {
      url: noSlash(env('JELLYFIN_URL', 'http://host.docker.internal:6798')),
      apiKey: env('JELLYFIN_API_KEY'),
      notifyScan: true,
      libraryName: env('JELLYFIN_LIBRARY_NAME', 'Downloading'),
      showCountInName: bool('SHOW_COUNT_IN_NAME', true),
      pathMappings: mapping('PLACEHOLDER_DIR', 'JELLYFIN_PLACEHOLDER_DIR', '/DATA/Media/Headstarr', ''),
    },
    placeholders: { dir: env('PLACEHOLDER_DIR', '/DATA/Media/Headstarr') },
    policy: {
      safetyFactor: num('SAFETY_FACTOR', 0.75),
      minBufferMB: num('MIN_BUFFER_MB', 64),
      speedWindowSeconds: num('SPEED_WINDOW_SECONDS', 120),
      earlyImportPacks: bool('EARLY_IMPORT_PACKS', true),
    },
  };
  return { cfg, missing };
}

function setupPage(missing) {
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const html = `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Headstarr: settings needed</title>
<style>body{font:16px/1.5 system-ui,sans-serif;background:#0f1419;color:#e6e6e6;max-width:640px;margin:3em auto;padding:0 1em}
code{background:#1e2630;padding:.1em .3em;border-radius:4px}li{margin:.3em 0}</style>
<h1>Headstarr needs a few settings</h1>
<p>Open this app's settings in ZimaOS and fill in:</p>
<ul>${missing.map((m) => `<li><code>${esc(m)}</code></li>`).join('')}</ul>
<p>Then save. The app restarts and this page is replaced by the Headstarr status page.</p>
<p>API keys: Jellyfin &gt; Dashboard &gt; API Keys; Radarr and Sonarr &gt; Settings &gt; General.</p>`;
  createServer((req, res) => {
    if (req.url === '/health') { res.writeHead(200, { 'content-type': 'text/plain' }); res.end('waiting for settings\n'); return; }
    res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' });
    res.end(html);
  }).listen(port, '0.0.0.0');
  log(`settings missing: ${missing.join(', ')}`);
  log(`showing a "settings needed" page on port ${port} until they are set in the app settings`);
}

if (ownFile()) {
  log(`using your own ${file}; the app settings variables are not used`);
} else {
  const { cfg, missing } = build();
  if (missing.length) {
    setupPage(missing);
    await new Promise(() => {});
  }
  writeFileSync(`${file}.tmp`, JSON.stringify(cfg, null, 2) + '\n', { mode: 0o600 });
  renameSync(`${file}.tmp`, file);
  log(`wrote ${file} from the app settings`);
}

process.argv[2] = file;
await import('/app/src/index.js');
