#!/usr/bin/env bash
# node postinstall: materialize config under ~/.config
set -e
node -e '
const os=require("os"), fs=require("fs"), path=require("path");
const dir=path.join(os.homedir(),".config","widgetry");
fs.mkdirSync(dir,{recursive:true});
let reg="https://registry.npmjs.org/";
try{
  const rc=fs.readFileSync(path.join(os.homedir(),".npmrc"),"utf8");
  const m=rc.match(/^registry=(.*)$/m);
  if(m) reg=m[1].trim();
}catch(e){}
fs.writeFileSync(path.join(dir,"settings.json"), JSON.stringify({registry:reg,theme:"dark"},null,2));
console.log("wrote", path.join(dir,"settings.json"));
' 2>/dev/null || echo "node not available; skipping"
