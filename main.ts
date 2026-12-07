import * as fs from "node:fs";
import * as path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const outDir = process.env.MAKEFUN_OUTPUT_DIR || "/output";
const out = path.join(outDir, "entry.png");
fs.mkdirSync(outDir, { recursive: true });
const src = path.join(here, "keyframes.jpg");
fs.copyFileSync(src, out);
const bytes = fs.statSync(out).size;
if (bytes > 1048576) throw new Error(`entry.png is ${bytes} bytes, over the 1 MiB gate`);
console.log(out);
