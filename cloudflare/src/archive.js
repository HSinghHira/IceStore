// Small tar.gz and zip helpers for the custom bundle Worker. No dependencies:
// gzip goes through the runtime's CompressionStream, and zips are merged by
// copying each entry's compressed bytes as they are, so nothing is inflated.

const enc = new TextEncoder();
const dec = new TextDecoder();

export async function gunzip(bytes) {
  const stream = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
  return new Uint8Array(await new Response(stream).arrayBuffer());
}

export async function gzip(bytes) {
  const stream = new Blob([bytes]).stream().pipeThrough(new CompressionStream("gzip"));
  return new Uint8Array(await new Response(stream).arrayBuffer());
}

function cstr(b, off, len) {
  let end = off;
  while (end < off + len && b[end] !== 0) end++;
  return dec.decode(b.subarray(off, end));
}

function octal(b, off, len) {
  const s = cstr(b, off, len).trim();
  return s ? parseInt(s, 8) : 0;
}

/** [name, bytes] for every regular file in a tar (ustar, pax "path" and GNU long names). */
export function untar(b) {
  const out = [];
  let off = 0;
  let longName = null;
  while (off + 512 <= b.length) {
    if (b.subarray(off, off + 512).every((x) => x === 0)) break;
    let name = cstr(b, off, 100);
    const prefix = cstr(b, off + 345, 155);
    if (prefix) name = prefix + "/" + name;
    const size = octal(b, off + 124, 12);
    const type = String.fromCharCode(b[off + 156] || 48);
    const data = b.subarray(off + 512, off + 512 + size);
    off += 512 + Math.ceil(size / 512) * 512;
    if (type === "x") {
      // pax header: "<len> key=value\n" records
      const text = dec.decode(data);
      const m = text.match(/\d+ path=([^\n]*)\n/);
      if (m) longName = m[1];
      continue;
    }
    if (type === "L") {
      longName = cstr(data, 0, data.length);
      continue;
    }
    if (type === "g") continue;
    if (longName) {
      name = longName;
      longName = null;
    }
    if (type === "0" || type === "\0") out.push([name, data.slice()]);
  }
  return out;
}

function header(name, size, type = "0") {
  const h = new Uint8Array(512);
  const put = (s, off, len) => h.set(enc.encode(s).subarray(0, len), off);
  const oct = (n, off, len) => put(n.toString(8).padStart(len - 1, "0") + "\0", off, len);
  put(name, 0, 100);
  oct(0o644, 100, 8);
  oct(0, 108, 8);
  oct(0, 116, 8);
  oct(size, 124, 12);
  oct(0, 136, 12); // mtime 0, like one_app_stores.py
  h.fill(32, 148, 156); // checksum field counts as spaces
  h[156] = type.charCodeAt(0);
  put("ustar\0", 257, 6);
  put("00", 263, 2);
  let sum = 0;
  for (const x of h) sum += x;
  put(sum.toString(8).padStart(6, "0") + "\0 ", 148, 8);
  return h;
}

function paxRecord(key, value) {
  const body = ` ${key}=${value}\n`;
  const size = enc.encode(body).length;
  let len = size + 1;
  while (String(len).length + size !== len) len = String(len).length + size;
  return enc.encode(`${len}${body}`);
}

/** A tar of [name, bytes] pairs, sorted by name, fixed times (same bytes for the same input). */
export function tar(members) {
  const parts = [];
  const pad = (n) => new Uint8Array((512 - (n % 512)) % 512);
  for (const [name, data] of [...members].sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0))) {
    if (enc.encode(name).length > 99) {
      const rec = paxRecord("path", name);
      parts.push(header("PaxHeader/" + name.slice(-80), rec.length, "x"), rec, pad(rec.length));
    }
    parts.push(header(name, data.length), data, pad(data.length));
  }
  parts.push(new Uint8Array(1024));
  return concat(parts);
}

export function concat(parts) {
  const total = parts.reduce((n, p) => n + p.length, 0);
  const out = new Uint8Array(total);
  let off = 0;
  for (const p of parts) {
    out.set(p, off);
    off += p.length;
  }
  return out;
}

/** Central directory entries of a zip: name, the raw local record (header + data) and its central record. */
function zipEntries(b) {
  const v = new DataView(b.buffer, b.byteOffset, b.byteLength);
  let eocd = -1;
  for (let i = b.length - 22; i >= Math.max(0, b.length - 22 - 65535); i--) {
    if (v.getUint32(i, true) === 0x06054b50) {
      eocd = i;
      break;
    }
  }
  if (eocd < 0) throw new Error("not a zip file");
  const count = v.getUint16(eocd + 10, true);
  let p = v.getUint32(eocd + 16, true);
  const out = [];
  for (let n = 0; n < count; n++) {
    if (v.getUint32(p, true) !== 0x02014b50) throw new Error("bad zip central directory");
    const flags = v.getUint16(p + 8, true);
    const csize = v.getUint32(p + 20, true);
    const nlen = v.getUint16(p + 28, true);
    const xlen = v.getUint16(p + 30, true);
    const clen = v.getUint16(p + 32, true);
    const local = v.getUint32(p + 42, true);
    const name = dec.decode(b.subarray(p + 46, p + 46 + nlen));
    const central = b.slice(p, p + 46 + nlen + xlen + clen);
    const lnlen = v.getUint16(local + 26, true);
    const lxlen = v.getUint16(local + 28, true);
    let end = local + 30 + lnlen + lxlen + csize;
    if (flags & 0x08) {
      // data descriptor after the data, with or without its signature
      end += v.getUint32(end, true) === 0x08074b50 ? 16 : 12;
    }
    out.push({ name, record: b.subarray(local, end), central });
    p += 46 + nlen + xlen + clen;
  }
  return out;
}

/** One zip holding every entry of the given zips; a name seen twice is kept once (the "Apps/" folder). */
export function mergeZips(zips) {
  const seen = new Set();
  const entries = [];
  for (const z of zips) {
    for (const e of zipEntries(z)) {
      if (seen.has(e.name)) continue;
      seen.add(e.name);
      entries.push(e);
    }
  }
  entries.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
  const locals = [];
  const centrals = [];
  let off = 0;
  for (const e of entries) {
    const c = e.central.slice();
    new DataView(c.buffer).setUint32(42, off, true);
    locals.push(e.record);
    centrals.push(c);
    off += e.record.length;
  }
  const cd = concat(centrals);
  const end = new Uint8Array(22);
  const ev = new DataView(end.buffer);
  ev.setUint32(0, 0x06054b50, true);
  ev.setUint16(8, entries.length, true);
  ev.setUint16(10, entries.length, true);
  ev.setUint32(12, cd.length, true);
  ev.setUint32(16, off, true);
  return concat([...locals, cd, end]);
}
