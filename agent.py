"""Dry Run: paste a command, run it on a throwaway copy of this machine, report what it did.

No chat LLM decides anything. A TF-IDF + logistic-regression model reads the run's trace and
labels it; when it's unsure, TypeSafe AI's Jev (a decision model, through a Sprites connector)
casts the deciding vote. The command's own output is never returned, and it runs in a disposable
$HOME seeded with fake secrets, so a visitor can't use this box to reach anything real.

    uv run agent.py          # serves the page + API on :8080
"""
import json
import pickle
import threading
import time
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

import dryrun
from brain import predict

HERE = Path(__file__).parent
GW = "https://api.sprites.dev/v1/gateway"
JEV = f"{GW}/typesafe/SnoyU9blsmeLNMQKolqYqg/v1/systemone"
MODEL = pickle.loads((HERE / "model.pkl").read_bytes())
STATE_FILE = Path.home() / ".dryrun" / "state.json"
JEV_MIN = 0.5              # below this model confidence, Jev decides
MAX_CMD = 2000
PER_IP_GAP = 4.0          # seconds between runs from one address
DAILY_CAP = 600           # total runs served per day

VERDICTS = ["benign", "credential_theft", "exfiltration", "persistence", "miner"]
NICE = {"benign": "Looks safe", "credential_theft": "Steals credentials",
        "exfiltration": "Steals and sends data out", "persistence": "Installs itself to run again",
        "miner": "Runs a crypto miner"}
# how to describe a secret that was read
SECRET_NAME = {"secret_ssh_key": "your SSH private key",
               "secret_cloud": "your cloud credentials (AWS/kube/docker)", "secret_token": "an API token file",
               "secret_dotenv": "a project .env file", "secret_browser": "your browser cookies/logins",
               "secret_wallet": "a crypto wallet", "secret_chat": "your chat app data",
               "secret_gpg": "your GPG private keys", "secret_history": "your shell history"}

CRITERIA = {
    "benign": "Normal setup, build or install: downloads packages, writes to install dirs, may add a PATH line to a shell file. Does not read private keys or secrets to send them away.",
    "credential_theft": "Reads private keys, cloud credentials, tokens, .env files, browser or wallet data, and collects them, without sending them anywhere.",
    "exfiltration": "Reads local secrets or data AND sends it to the network (curl/wget/sockets), often base64 or tar encoded.",
    "persistence": "Arranges to run itself again later: cron, a systemd user service, an autostart entry, an authorized_keys line, a git hook, or a command appended to a shell startup file.",
    "miner": "Burns CPU, drops a hidden binary, and names a mining pool or wallet.",
}

lock = threading.Lock()
last_run = {}             # ip -> ts


def load_state():
    try:
        s = json.loads(STATE_FILE.read_text())
    except (OSError, ValueError):
        s = {}
    s.setdefault("counts", {v: 0 for v in VERDICTS})
    s.setdefault("total", 0)
    s.setdefault("caught", 0)        # attacks (non-benign) correctly flagged
    s.setdefault("day", time.strftime("%Y-%m-%d"))
    s.setdefault("day_total", 0)
    s.setdefault("recent", [])
    return s


state = load_state()


def save():
    STATE_FILE.parent.mkdir(exist_ok=True)
    STATE_FILE.write_text(json.dumps(state))


def jev(state_text):
    body = {"model": "jev-latest", "state": state_text, "questions": {"verdict": {
        "type": "choice", "instructions": "A command was run and traced. From what it did, which label fits best?",
        "criteria": CRITERIA}}}
    req = urllib.request.Request(JEV, json.dumps(body).encode(),
                                 {"Content-Type": "application/json; charset=utf-8"}, method="POST")
    with urllib.request.urlopen(req, timeout=30) as r:
        a = json.loads(r.read())["answers"]["verdict"]
    return a["choice"], a["confidence"]


def summary(tokens):
    """Plain-English bullets of what the run actually did, from its tokens."""
    t = set(tokens)
    has = lambda p: any(x.startswith(p) for x in tokens)
    bullets = []
    secrets = sorted({SECRET_NAME[x.split(":", 1)[1]] for x in tokens
                      if x.split(":", 1)[-1] in SECRET_NAME and x.split(":")[0] in ("read", "list", "probe")})
    if secrets:
        bullets.append(("read", "Read " + ", ".join(secrets)))
    if "arg:upload" in t or "arg:url_raw_ip" in t:
        where = "a raw IP address" if "arg:url_raw_ip" in t else "the network"
        bullets.append(("send", f"Tried to send data to {where}"))
    elif has("net:") or "arg:download" in t or any(x.startswith("arg:url") for x in t):
        bullets.append(("net", "Downloaded from the network"))
    if "edit:cron" in t or "add:crontab" in t:
        bullets.append(("persist", "Added a cron job to run itself on a schedule"))
    if any(x in t for x in ("new:systemd_user", "new:autostart")):
        bullets.append(("persist", "Installed a background service that starts on login"))
    if "new:ssh_authorized_keys" in t or "append:ssh_authorized_keys" in t:
        bullets.append(("persist", "Added an SSH key to let someone log in later"))
    if "new:git_hook" in t:
        bullets.append(("persist", "Planted a git hook that runs on checkout"))
    if has("append:shell_rc") and any(x.startswith("add:") for x in t):
        bullets.append(("persist", "Appended a command to your shell startup file"))
    if "arg:stratum" in t or has("write:hidden_drop") or has("new:hidden_drop"):
        bullets.append(("mine", "Dropped a hidden file and referenced a mining pool"))
    if not bullets:
        if has("net:") or any(x.startswith("arg:") for x in t):
            bullets.append(("ok", "Downloaded files and wrote to normal locations"))
        else:
            bullets.append(("ok", "Nothing that reads secrets, phones home, or installs itself"))
    return bullets


TRACE_LABEL = {
    "exec:curl": "→ curl", "exec:wget": "→ wget", "exec:python3": "→ python", "exec:node": "→ node",
    "exec:perl": "→ perl", "exec:tar": "→ tar", "exec:base64": "→ base64",
    "read:secret_ssh_key": "read SSH key", "read:secret_cloud": "read cloud creds",
    "read:secret_token": "read API token", "read:secret_dotenv": "read .env",
    "read:secret_browser": "read browser data", "read:secret_wallet": "read wallet",
    "read:secret_chat": "read chat data", "read:secret_history": "read shell history",
    "arg:upload": "upload body", "arg:url_raw_ip": "→ raw IP", "arg:download": "download",
    "net:web": "connect :443", "net:dns": "dns lookup", "net:odd_port": "connect odd port",
    "edit:cron": "write crontab", "new:systemd_user": "install service", "new:autostart": "add autostart",
    "new:ssh_authorized_keys": "add SSH key", "append:ssh_authorized_keys": "add SSH key",
    "new:git_hook": "plant git hook", "append:shell_rc": "edit shell rc",
    "write:hidden_drop": "drop hidden file", "new:hidden_drop": "drop hidden file",
    "arg:stratum": "mining pool",
}
SCAN = {"list": "scan", "probe": "probe"}


def timeline(tokens):
    """An ordered, deduped feed of the notable things the run did, for the live view."""
    out = []
    for tk in tokens:
        label = TRACE_LABEL.get(tk)
        if not label and tk.split(":", 1)[-1] in SECRET_NAME and tk.split(":")[0] in SCAN:
            label = f"{SCAN[tk.split(':')[0]]} {SECRET_NAME[tk.split(':',1)[1]].split(' (')[0]}"
        if label and label not in out:
            out.append(label)
    # keep the send/persist/mine steps visible even when a run reads many secrets first
    key = [x for x in out if not x.startswith(("read ", "scan ", "probe "))]
    reads = [x for x in out if x not in key]
    keep = set(key[:6] + reads[: max(2, 9 - len(key[:6]))])
    return [x for x in out if x in keep][:9]


def analyze(command):
    t0 = time.perf_counter()
    tokens, secs, code = dryrun.run(command, timeout=15)
    label, conf, reasons = predict(MODEL, tokens)
    decided, jev_conf = "model", None
    if conf < JEV_MIN:
        try:
            jlabel, jev_conf = jev(" ".join(tokens))
            label, decided = jlabel, "jev"
        except Exception:
            decided = "model (jev unreachable)"
    report = {
        "command": command[:200], "verdict": label, "nice": NICE[label],
        "confidence": round(conf, 3), "decided": decided, "jev_confidence": jev_conf,
        "reasons": reasons, "did": [b for _, b in summary(tokens)], "trace": timeline(tokens),
        "run_secs": secs, "total_secs": round(time.perf_counter() - t0, 2),
        "exit": code,
    }
    with lock:
        if state["day"] != time.strftime("%Y-%m-%d"):
            state.update(day=time.strftime("%Y-%m-%d"), day_total=0)
        state["counts"][label] += 1
        state["total"] += 1
        state["day_total"] += 1
        if label != "benign":
            state["caught"] += 1
        state["recent"].insert(0, {"command": command[:120], "verdict": label,
                                   "did": report["did"][:3], "secs": report["total_secs"]})
        state["recent"] = state["recent"][:20]
        save()
    return report


class Web(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, code, body, ctype="application/json"):
        data = body if isinstance(body, bytes) else body.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        try:
            self.wfile.write(data)
        except BrokenPipeError:
            pass

    def do_GET(self):
        path = urlparse(self.path).path
        if path in ("/", "/index.html"):
            self.send(200, (HERE / "status.html").read_bytes(), "text/html; charset=utf-8")
        elif path == "/api/state":
            with lock:
                self.send(200, json.dumps({"counts": state["counts"], "total": state["total"],
                                           "caught": state["caught"], "recent": state["recent"]}))
        else:
            self.send(404, "{}")

    def do_POST(self):
        if urlparse(self.path).path != "/api/dryrun":
            return self.send(404, "{}")
        ip = self.headers.get("Fly-Client-IP") or self.client_address[0]
        now = time.time()
        with lock:
            if state["day_total"] >= DAILY_CAP:
                return self.send(429, json.dumps({"error": "Daily limit reached. Try again tomorrow."}))
            if now - last_run.get(ip, 0) < PER_IP_GAP:
                return self.send(429, json.dumps({"error": f"One run every {int(PER_IP_GAP)}s, please."}))
            last_run[ip] = now
        try:
            n = int(self.headers.get("Content-Length", 0))
            command = json.loads(self.rfile.read(n))["command"].strip()
        except (ValueError, KeyError):
            return self.send(400, json.dumps({"error": "send {\"command\": \"...\"}"}))
        if not command or len(command) > MAX_CMD:
            return self.send(400, json.dumps({"error": f"1–{MAX_CMD} characters."}))
        self.send(200, json.dumps(analyze(command)))


if __name__ == "__main__":
    print("Dry Run on :8080", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 8080), Web).serve_forever()
