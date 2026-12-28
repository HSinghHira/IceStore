// node --test cloudflare/test/*.test.mjs  (no network: tar and zip round trips, list parsing)
import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { tar, untar, gzip, gunzip, mergeZips } from "../src/archive.js";
import { parseList } from "../src/index.js";

const te = new TextEncoder();
const dir = mkdtempSync(join(tmpdir(), "icestore-cf-"));
const py = (code, ...args) => execFileSync("python3", ["-I", "-c", code, ...args], { encoding: "utf8" });

test("tar round trip, long names included, and Python reads it", async () => {
  const long = "apps/com.icestore." + "x".repeat(90) + "/docker-compose.amd64.yml";
  const members = [["store.json", te.encode("{}")], [long, te.encode("services: {}\n")]];
  const gz = await gzip(tar(members));
  const back = untar(await gunzip(gz));
  assert.deepEqual(back.map(([n]) => n), ["apps/com.icestore." + "x".repeat(90) + "/docker-compose.amd64.yml", "store.json"]);
  writeFileSync(join(dir, "m.tar.gz"), gz);
  const names = JSON.parse(py("import tarfile,json,sys;print(json.dumps(sorted(tarfile.open(sys.argv[1]).getnames())))", join(dir, "m.tar.gz")));
  assert.deepEqual(names, [long, "store.json"]);
});

test("mergeZips keeps every file once and Python's zipfile passes it", () => {
  const mk = (name, files) => {
    py(`import zipfile,sys,json
z=zipfile.ZipFile(sys.argv[1],'w',zipfile.ZIP_DEFLATED)
for n,d in json.loads(sys.argv[2]): z.writestr(n,d)
z.close()`, join(dir, name), JSON.stringify(files));
    return new Uint8Array(readFileSync(join(dir, name)));
  };
  const a = mk("a.zip", [["Apps/", ""], ["Apps/a/", ""], ["Apps/a/docker-compose.yml", "a".repeat(500)]]);
  const b = mk("b.zip", [["Apps/", ""], ["Apps/b/", ""], ["Apps/b/docker-compose.yml", "b".repeat(500)]]);
  writeFileSync(join(dir, "m.zip"), mergeZips([a, b]));
  const out = JSON.parse(py(`import zipfile,sys,json
z=zipfile.ZipFile(sys.argv[1]); assert z.testzip() is None
print(json.dumps({n: len(z.read(n)) for n in z.namelist()}))`, join(dir, "m.zip")));
  assert.deepEqual(out, { "Apps/": 0, "Apps/a/": 0, "Apps/a/docker-compose.yml": 500, "Apps/b/": 0, "Apps/b/docker-compose.yml": 500 });
});

test("parseList sorts, drops repeats and refuses bad names", () => {
  assert.deepEqual(parseList("jellyfin,Affine,immich,affine", 40), ["affine", "immich", "jellyfin"]);
  assert.deepEqual(parseList("a%2Cb", 40), ["a", "b"]);
  assert.throws(() => parseList("../x", 40), /Not an app name/);
  assert.throws(() => parseList("a,b,c", 2), /at most 2/);
  assert.throws(() => parseList(",", 40), /at least one/);
});
