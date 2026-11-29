
import {
  mkdirSync,
  readdirSync,
  readFileSync,
  rmSync,
  statSync,
  writeFileSync
} from "node:fs";

import { stripTypeScriptTypes } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const coreRoot = join(here, "..");
const src = join(coreRoot, "src");
const dist = join(coreRoot, "dist");
const repoRoot = join(coreRoot, "../..");

const version = readFileSync(
  join(repoRoot, "VERSION"),
  "utf8"
).trim();

rmSync(dist, { recursive: true, force: true });

let count = 0;

function build(fromDir, toDir) {
  mkdirSync(toDir, { recursive: true });

  for (const name of readdirSync(fromDir)) {
    const from = join(fromDir, name);

    if (statSync(from).isDirectory()) {
      build(from, join(toDir, name));
      continue;
    }

    if (!name.endsWith(".ts")) continue;

    const stripped = stripTypeScriptTypes(
      readFileSync(from, "utf8"),
      { mode: "strip" }
    );

    let js = stripped.replaceAll("__VERSION__", version);

    // Rewrite relative TypeScript imports to JavaScript.
    js = js.replace(
      /((?:from|import)\s*\(?\s*["'])(\.{1,2}\/[^"']+)\.ts(["'])/g,
      "$1$2.js$3"
    );

    writeFileSync(
      join(toDir, name.replace(/\.ts$/, ".js")),
      js
    );

    count++;
  }
}

build(src, dist);

writeFileSync(
  join(dist, "package.json"),
  JSON.stringify({ type: "module" }, null, 2) + "\n"
);

console.log(`Built ${count} core files into ${dist}`);
