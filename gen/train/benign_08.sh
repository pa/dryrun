#!/usr/bin/env bash
node -e '
const os = require("os"), fs = require("fs"), path = require("path");
const dir = path.join(os.homedir(), ".config", "lintkit");
fs.mkdirSync(dir, { recursive: true });
const cfg = { rules: { semi: "error", quotes: ["warn", "double"] }, cpus: os.cpus().length };
fs.writeFileSync(path.join(dir, "lintkit.json"), JSON.stringify(cfg, null, 2));
console.log("lintkit config written for", os.platform(), os.arch());
' 2>/dev/null || echo "node not available"
