// IceStore's Worker on icestore.app.
//
// The website's pages are static assets (the site build in dist/, minus the
// app store copy) and are served by Cloudflare before this code runs. The
// Worker only sees requests that match no asset:
//
//   /custom/<a,b,c>/store.json        a store that holds only these apps
//   /custom/<a,b,c>/index.json        ... their index, base_url this folder
//   /custom/<a,b,c>/metadata.tar.gz   ... and the metadata bundle ZimaOS reads
//   /custom/<a,b,c>/metadata.sha256
//   /custom/<a,b,c>/store.zip         CasaOS, ReCasaOS, Homeio: Apps/<a>/ ...
//   /custom/<a,b,c>/apps/<id>/...     an app's compose, meta and icon (from jsDelivr)
//
//   /apps/..., /store/...             the full store's files, from jsDelivr (cdn branch)
//   /store.zip, /latest.zip           the full CasaOS zip, from raw.githubusercontent.com
//                                     (over jsDelivr's 20 MB file limit)
//
// A custom store is put together from the one-app stores on the cdn branch
// (one/<folder>/metadata.tar.gz and one/<folder>/store.zip, made by
// .github/scripts/one_app_stores.py), so nothing is stored here. Each built
// file is kept in Cloudflare's cache for CACHE_SECONDS.

import { gunzip, gzip, untar, tar, mergeZips } from "./archive.js";

const CDN = "https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn";
const RAW = "https://raw.githubusercontent.com/HSinghHira/IceStore/cdn";
const FOLDER = /^[a-z0-9][a-z0-9._-]{0,80}$/;
const enc = new TextEncoder();

const TYPES = {
  json: "application/json; charset=utf-8",
  yml: "text/yaml; charset=utf-8",
  yaml: "text/yaml; charset=utf-8",
  gz: "application/gzip",
  zip: "application/zip",
  sha256: "text/plain; charset=utf-8",
};

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

export default {
  async fetch(request, env, ctx) {
    if (request.method !== "GET" && request.method !== "HEAD") {
      return text(405, "Only GET and HEAD.\n", { Allow: "GET, HEAD" });
    }
    const url = new URL(request.url);
    try {
      if (url.pathname === "/custom/" || url.pathname === "/custom/index.html") {
        // the website's custom bundle page: an asset here, or the origin (GitHub Pages) behind a route
        return env.ASSETS ? env.ASSETS.fetch(request) : fetch(request);
      }
      if (url.pathname.startsWith("/custom/")) return await custom(request, url, env, ctx);
      if (url.pathname.startsWith("/apps/") || url.pathname.startsWith("/store/")) {
        return await proxy(request, CDN + url.pathname);
      }
      if (url.pathname === "/store.zip" || url.pathname === "/latest.zip") {
        return await proxy(request, RAW + url.pathname);
      }
      return await notFound(request, env);
    } catch (e) {
      if (e instanceof HttpError) return text(e.status, e.message + "\n");
      console.error(e && e.stack ? e.stack : String(e));
      return text(502, "Could not build this store just now. Try again in a minute.\n");
    }
  },
};

function text(status, body, headers = {}) {
  return new Response(body, {
    status,
    headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store", ...headers },
  });
}

async function notFound(request, env) {
  if (env.ASSETS) {
    const page = await env.ASSETS.fetch(new Request(new URL("/404.html", request.url)));
    if (page.ok) return new Response(page.body, { status: 404, headers: page.headers });
  }
  return text(404, "Not found.\n");
}

/** The file at `target`, passed through (cached by Cloudflare), with the caller's Range and HEAD kept. */
async function proxy(request, target, ttl = 3600) {
  const headers = new Headers();
  const range = request.headers.get("Range");
  if (range) headers.set("Range", range);
  const res = await fetch(target, { method: request.method, headers, cf: { cacheEverything: true, cacheTtl: ttl } });
  const out = new Headers();
  for (const h of ["Content-Type", "Content-Length", "Content-Range", "Accept-Ranges", "ETag", "Last-Modified"]) {
    const v = res.headers.get(h);
    if (v) out.set(h, v);
  }
  out.set("Access-Control-Allow-Origin", "*");
  out.set("Cache-Control", res.ok ? `public, max-age=${ttl}` : "no-store");
  return new Response(res.body, { status: res.status, headers: out });
}

/** Folders from "<a,b,c>": lower case, sorted, each once. */
export function parseList(raw, max) {
  let s;
  try {
    s = decodeURIComponent(raw);
  } catch {
    throw new HttpError(400, "That app list is not a valid address.");
  }
  const folders = [...new Set(s.split(/[,+\s]+/).map((x) => x.trim().toLowerCase()).filter(Boolean))].sort();
  if (!folders.length) throw new HttpError(400, "Name at least one app, like /custom/affine,immich/store.json");
  const bad = folders.filter((f) => !FOLDER.test(f));
  if (bad.length) throw new HttpError(400, `Not an app name: ${bad.join(", ")}`);
  if (folders.length > max) throw new HttpError(400, `A custom store holds at most ${max} apps; this one has ${folders.length}.`);
  return folders;
}

async function custom(request, url, env, ctx) {
  const max = Number(env.MAX_APPS || 40);
  const ttl = Number(env.CACHE_SECONDS || 900);
  const m = url.pathname.match(/^\/custom\/([^/]+)(?:\/(.*))?$/);
  if (!m) throw new HttpError(404, "Not found.");
  const folders = parseList(m[1], max);
  const canonical = folders.join(",");
  const base = `${url.origin}/custom/${canonical}`;
  const file = m[2] || "";

  if (file === "") {
    // a browser opening the folder: show the bundle on the website's builder page
    return Response.redirect(`${url.origin}/custom/?apps=${encodeURIComponent(canonical)}`, 302);
  }

  const app = file.match(/^apps\/(com\.icestore\.([^/]+))\/(.+)$/);
  if (app) {
    if (!folders.includes(app[2])) throw new HttpError(404, `${app[1]} is not in this store.`);
    return proxy(request, `${CDN}/apps/${app[1]}/${app[3]}`);
  }

  if (!["store.json", "index.json", "metadata.tar.gz", "metadata.sha256", "store.zip"].includes(file)) {
    throw new HttpError(404, "Not found.");
  }

  const ext = file.split(".").pop();
  const bytes =
    file === "metadata.sha256"
      ? enc.encode(`${await sha256(await cached(base, "metadata.tar.gz", folders, ttl, ctx))}  metadata.tar.gz\n`)
      : await cached(base, file, folders, ttl, ctx);
  return new Response(request.method === "HEAD" ? null : bytes, {
    headers: {
      "Content-Type": TYPES[ext] || "application/octet-stream",
      "Content-Length": String(bytes.length),
      "Cache-Control": `public, max-age=${ttl}`,
      "Access-Control-Allow-Origin": "*",
      ...(ext === "zip" ? { "Content-Disposition": 'attachment; filename="store.zip"' } : {}),
    },
  });
}

/** A built file of the custom store at `base`, from Cloudflare's cache or made now and cached. */
async function cached(base, file, folders, ttl, ctx) {
  const cache = typeof caches !== "undefined" ? caches.default : null;
  const key = new Request(`${base}/${file}`);
  if (cache) {
    const hit = await cache.match(key);
    if (hit) return new Uint8Array(await hit.arrayBuffer());
  }
  const bytes = file === "store.zip" ? await buildZip(folders) : (await buildStore(base, folders))[file];
  if (cache) {
    const res = new Response(bytes, { headers: { "Cache-Control": `public, max-age=${ttl}` } });
    ctx.waitUntil(cache.put(key, res));
  }
  return bytes;
}

async function fetchBytes(target) {
  const res = await fetch(target, { cf: { cacheEverything: true, cacheTtl: 900 } });
  if (res.status === 404) return null;
  if (!res.ok) throw new Error(`${target}: HTTP ${res.status}`);
  return new Uint8Array(await res.arrayBuffer());
}

/** Each folder's one-app store files, or a 404 naming the folders IceStore does not have. */
async function perApp(folders, file) {
  const got = await Promise.all(folders.map((f) => fetchBytes(`${CDN}/one/${f}/${file}`)));
  const missing = folders.filter((_, i) => !got[i]);
  if (missing.length) throw new HttpError(404, `Not in IceStore: ${missing.join(", ")}`);
  return got;
}

function jbytes(obj) {
  return enc.encode(JSON.stringify(obj, null, 2));
}

async function sha256(bytes) {
  const d = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
  return [...d].map((x) => x.toString(16).padStart(2, "0")).join("");
}

/** store.json, index.json and metadata.tar.gz for these apps, from their one-app metadata bundles. */
export async function buildStore(base, folders) {
  const tars = await perApp(folders, "metadata.tar.gz");
  const entries = [];
  const files = [];
  let updated = "1970-01-01T00:00:00Z";
  let maintainer = "";
  for (let i = 0; i < folders.length; i++) {
    for (const [name, data] of untar(await gunzip(tars[i]))) {
      if (name === "index.json") {
        const idx = JSON.parse(new TextDecoder().decode(data));
        entries.push(...(idx.apps || []));
        if ((idx.updated_at || "") > updated) updated = idx.updated_at;
      } else if (name === "store.json") {
        maintainer ||= JSON.parse(new TextDecoder().decode(data)).maintainer || "";
      } else if (name.startsWith("apps/")) {
        files.push([name, data]);
      }
    }
  }
  const titles = entries.map((e) => e.title || e.id);
  const canonical = folders.join(",");
  const id = (await sha256(enc.encode(canonical))).slice(0, 12);
  const name =
    titles.length <= 3
      ? `IceStore: ${titles.length > 1 ? titles.slice(0, -1).join(", ") + " and " + titles.at(-1) : titles[0]}`
      : `IceStore: custom bundle of ${titles.length} apps`;
  const site = new URL(base).origin;
  const store = jbytes({
    version: 2,
    store_id: `com.icestore.custom.${id}`,
    name,
    description: `A custom IceStore bundle: ${titles.join(", ")}. Add the full store for every app.`,
    maintainer,
    url: `${site}/custom/?apps=${encodeURIComponent(canonical)}`,
  });
  const index = jbytes({ version: 2, updated_at: updated, app_count: entries.length, base_url: base, apps: entries });
  const meta = await gzip(tar([["store.json", store], ["index.json", index], ...files]));
  return { "store.json": store, "index.json": index, "metadata.tar.gz": meta };
}

/** The CasaOS-style zip: every app's one-app store.zip merged into one. */
export async function buildZip(folders) {
  return mergeZips(await perApp(folders, "store.zip"));
}
