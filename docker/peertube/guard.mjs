// Shown instead of PeerTube while PUBLIC_URL still holds the
// [ZIMAOS-IP-ADDRESS] placeholder. PeerTube writes its address into every
// account, channel and video when it first starts, so it must not start
// with a wrong one.
import { createServer } from 'node:http';

const port = Number(process.env.PEERTUBE_LISTEN_PORT || 9000);
const url = process.env.PUBLIC_URL || '';
const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const html = `<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>PeerTube: set PUBLIC_URL</title>
<style>body{font:16px/1.5 system-ui,sans-serif;background:#1a1a1a;color:#eee;max-width:640px;margin:3em auto;padding:0 1em}
code{background:#333;padding:.1em .3em;border-radius:4px}h1{color:#f2690d}</style>
<h1>PeerTube needs its address</h1>
<p><code>PUBLIC_URL</code> is still <code>${esc(url)}</code>.</p>
<p>Open this app's settings in ZimaOS and set <code>PUBLIC_URL</code> to the address you
open PeerTube at: <code>http://</code> your ZimaOS IP <code>:7338</code>, like
<code>http://192.168.1.10:7338</code>, or your https:// domain if a reverse proxy points at port 7338.</p>
<p>Then save. PeerTube starts with that address. The root login is printed in the app's log.</p>`;

createServer((req, res) => {
  res.writeHead(req.url === '/api/v1/ping' ? 200 : 503, { 'content-type': 'text/html; charset=utf-8' });
  res.end(req.url === '/api/v1/ping' ? 'waiting for PUBLIC_URL' : html);
}).listen(port, '0.0.0.0');
console.log(`[icestore] PUBLIC_URL is still ${url}: set it in the app settings. Showing a help page on port ${port} until then.`);
