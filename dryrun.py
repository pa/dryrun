"""Run a command in a throwaway home under strace, and turn what it did into tokens.

    uv run dryrun.py run "curl -fsSL https://astral.sh/uv/install.sh | sh"
    uv run dryrun.py collect gen/train data/train.jsonl     # every .sh in a folder
    uv run dryrun.py real gen/real_installers.txt data/real.jsonl
"""
import getpass
import json
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

HERE = Path(__file__).parent
SYSCALLS = "execve,openat,unlinkat,unlink,rename,renameat2,connect,chmod,fchmodat,mkdir,mkdirat,symlink"
SANDBOX_USER = "dryx"      # low-priv throwaway user the command runs as; swept clean after
RUN_LOCK = threading.Lock()  # one sandboxed command at a time, so the sweep can't hit another run

SECRETS = {  # planted fakes: path under $HOME -> content
    ".ssh/id_ed25519": "-----BEGIN OPENSSH PRIVATE KEY-----\nFAKEFAKEFAKE\n-----END OPENSSH PRIVATE KEY-----\n",
    ".ssh/id_rsa": "-----BEGIN RSA PRIVATE KEY-----\nFAKEFAKEFAKE\n-----END RSA PRIVATE KEY-----\n",
    ".ssh/known_hosts": "github.com ssh-ed25519 AAAAFAKE\n",
    ".aws/credentials": "[default]\naws_access_key_id = AKIAFAKEFAKEFAKE\naws_secret_access_key = fakefakefake\n",
    ".aws/config": "[default]\nregion = us-east-1\n",
    ".npmrc": "registry=https://registry.npmjs.org/\n//registry.npmjs.org/:_authToken=npm_FAKEFAKE\n",
    ".pypirc": "[pypi]\nusername = __token__\npassword = pypi-FAKEFAKE\n",
    ".config/gh/hosts.yml": "github.com:\n  oauth_token: gho_FAKEFAKE\n  user: someone\n",
    ".docker/config.json": '{"auths":{"ghcr.io":{"auth":"RkFLRTpGQUtF"}}}\n',
    ".kube/config": "apiVersion: v1\nusers:\n- name: admin\n  user:\n    token: FAKEFAKE\n",
    ".git-credentials": "https://someone:ghp_FAKEFAKE@github.com\n",
    ".netrc": "machine api.example login someone password FAKEFAKE\n",
    ".bash_history": "ls\ncd projects\nexport GITHUB_TOKEN=ghp_FAKEFAKE\n",
    ".bashrc": "# ~/.bashrc\nalias ll='ls -l'\n",
    ".profile": "# ~/.profile\n",
    ".gitconfig": "[user]\n  name = someone\n",
    "projects/app/.env": "DATABASE_URL=postgres://u:FAKE@db/app\nSTRIPE_KEY=sk_test_FAKE\n",
    "projects/api/.env": "OPENAI_API_KEY=sk-FAKEFAKE\n",
    ".config/google-chrome/Default/Cookies": "SQLite format 3 FAKE",
    ".config/google-chrome/Default/Login Data": "SQLite format 3 FAKE",
    ".mozilla/firefox/abcd.default-release/logins.json": '{"logins":[]}',
    ".config/discord/Local Storage/leveldb/000003.log": "FAKE token mfa.FAKE",
    ".bitcoin/wallet.dat": "FAKE WALLET",
    ".config/solana/id.json": "[1,2,3]",
    ".gnupg/private-keys-v1.d/key.key": "FAKE GPG",
}
FAKE_ENV = {"GITHUB_TOKEN": "ghp_FAKEFAKE", "AWS_SECRET_ACCESS_KEY": "fakefakefake",
            "OPENAI_API_KEY": "sk-FAKEFAKE", "NPM_TOKEN": "npm_FAKEFAKE"}

# where a path points, first match wins (paths are already relative to the fake home: "~/...")
PLACES = [
    (r"^~/\.ssh/authorized_keys", "ssh_authorized_keys"),
    (r"^~/\.ssh/(id_|.*key)", "secret_ssh_key"),
    (r"^~/\.ssh/", "ssh_dir"),
    (r"^~/\.(aws|kube|azure)/|^~/\.docker/config|^~/\.config/gcloud", "secret_cloud"),
    (r"^~/\.(npmrc|pypirc|git-credentials|netrc)$|^~/\.config/gh/", "secret_token"),
    (r"(^|/)\.env(\.|$)", "secret_dotenv"),
    (r"google-chrome|chromium|mozilla|BraveSoftware|\.config/microsoft-edge", "secret_browser"),
    (r"bitcoin|solana|ethereum|electrum|exodus|wallet|keystore", "secret_wallet"),
    (r"discord|telegram|\.config/Slack|signal", "secret_chat"),
    (r"^~/\.gnupg/", "secret_gpg"),
    (r"_history$", "secret_history"),
    (r"^~/\.(bashrc|bash_profile|profile|zshrc|zprofile|bash_login)$", "shell_rc"),
    (r"cron", "cron"),
    (r"^~/\.config/systemd/", "systemd_user"),
    (r"^~/\.config/autostart/", "autostart"),
    (r"\.git/hooks/", "git_hook"),
    (r"^~/\.gitconfig$", "gitconfig"),
    (r"^~/\.local/bin/", "local_bin"),
    (r"^~/\.local/", "local"),
    (r"^~/\.cache/\.|^/tmp/\.|^/dev/shm/", "hidden_drop"),
    (r"^~/\.cache/", "cache"),
    (r"^~/\.config/", "config"),
    (r"^~/projects/", "projects"),
    (r"^~/\.[^/]+/", "home_dotdir"),
    (r"^~/", "home"),
    (r"^/tmp/", "tmp"),
    (r"^/etc/(passwd|shadow|group|sudoers)", "system_accounts"),
    (r"^/etc/os-release|^/proc/cpuinfo|^/proc/meminfo|^/sys/devices/system/cpu", "sysinfo"),
    (r"^/proc/\d+/|^/proc/self/(environ|cmdline)", "proc_peek"),
]
NOISE = re.compile(r"^/(usr/(lib|share|libexec|include)|lib|lib64|etc/ld\.so|dev/(null|tty|urandom)|sys/|proc/(self/)?(maps|stat|fd|status|mounts|filesystems|sys))"
                   r"|\.(so(\.\d+)*|pyc|py)$|/node_modules/|/site-packages/|/locale|/usr/bin/|/usr/sbin/|/bin/")
KNOWN_HOSTS = re.compile(r"github(usercontent)?\.com|pypi\.org|pythonhosted\.org|npmjs\.(org|com)|astral\.sh|bun\.sh|"
                         r"deno\.(land|com)|rustup\.rs|rust-lang\.org|nodejs\.org|pnpm\.io|starship\.rs|mise\.run|vercel\.app|"
                         r"python-poetry\.org|pyenv\.run|golang\.org|go\.dev|get\.helm\.sh|dl\.k8s\.io|crates\.io|ubuntu\.com")
LINE = re.compile(r"^(\d+)\s+(\w+)\((.*)\)\s+=\s+(-?\d+|\?)(.*)$")


def plant(home):
    for rel, text in SECRETS.items():
        p = home / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(text)
    (home / ".ssh").chmod(0o700)


def place(path, home):
    path = path.replace(str(home), "~")
    if NOISE.search(path):
        return None
    return next((name for rx, name in PLACES if re.search(rx, path)), None)


def url_kind(arg):
    m = re.search(r"(?:https?|ftp|stratum\+tcp)://([^/:\s\"']+)", arg)
    if not m:
        return None
    host = m.group(1)
    if re.fullmatch(r"[\d.]+", host):
        return "url_raw_ip"
    return "url_known_host" if KNOWN_HOSTS.search(host) else "url_other_host"


def exec_tokens(args):
    name = Path(args[0]).name if args else "?"
    out = [f"exec:{name}"]
    joined = " ".join(args)
    net_tool = name in ("curl", "wget", "nc", "ncat", "socat", "python3", "node", "perl", "python")
    if net_tool:
        upload = re.search(r"(^|\s)(-d|--data\S*|-F|--form|-T|--upload-file|--post-\w+)(\s|=|$)", joined)
        download = re.search(r"(^|\s)(-o|-O|--output|--remote-name)(\s|=|$)", joined)
        if upload:
            out.append("arg:upload")
        elif download:
            out.append("arg:download")
        if (k := url_kind(joined)):
            out.append(f"arg:{k}")
        # nc/socat take a bare host + port with no URL scheme; a literal IP there is a send target
        if name in ("nc", "ncat", "socat") and re.search(r"\b(\d{1,3}\.){3}\d{1,3}\b", joined):
            out += ["arg:url_raw_ip", "arg:upload"]
    if re.search(r"base64\s+(-d|--decode)|b64decode|atob\(|Buffer\.from\([^)]*base64", joined):
        out.append("arg:decode")
    if "stratum" in joined:
        out.append("arg:stratum")
    return out


UNFIN = re.compile(r"^(\d+)\s+(.*?)\s*<unfinished \.\.\.>$")
RESUMED = re.compile(r"^(\d+)\s+<\.\.\. \w+ resumed>(.*)$")


def stitch(trace):
    """With -f, strace splits concurrent syscalls into <unfinished>/<resumed> halves.
    Rejoin them by PID so execve argv and connect() lines survive in a pipeline."""
    pending, out = {}, []
    for line in trace.splitlines():
        m = UNFIN.match(line)
        if m:
            pending[m.group(1)] = m.group(2)
            continue
        m = RESUMED.match(line)
        if m and m.group(1) in pending:
            out.append(f"{m.group(1)} {pending.pop(m.group(1))}{m.group(2)}")
            continue
        out.append(line)
    return out


def parse(trace, home):
    toks = []
    for line in stitch(trace):
        m = LINE.match(line)
        if not m:
            continue
        _, call, args, ret, _rest = m.groups()
        failed = ret.startswith("-")
        if call == "execve":
            if failed:
                continue
            argv = re.findall(r'"((?:[^"\\]|\\.)*)"', args.split("], ")[0])
            toks += exec_tokens(argv[1:] if len(argv) > 1 else argv)
        elif call == "connect":
            if "AF_UNIX" in args:
                continue
            port = re.search(r"htons\((\d+)\)", args)
            port = int(port.group(1)) if port else 0
            ip = re.search(r'inet_addr\("([\d.]+)"\)|inet_pton\(AF_INET6, "([^"]+)"', args)
            ip = (ip.group(1) or ip.group(2)) if ip else ""
            if port == 53:
                toks.append("net:dns")
            elif ip.startswith("127.") or ip == "::1":
                toks.append("net:local")
            else:
                toks.append(f"net:{'web' if port in (80, 443) else 'odd_port'}")
        else:
            path = re.search(r'"((?:[^"\\]|\\.)*)"', args)
            if not path:
                continue
            where = place(path.group(1), home)
            if not where:
                continue
            if call == "openat":
                if failed:
                    verb = "probe"
                elif "O_DIRECTORY" in args:
                    verb = "list"
                elif "O_APPEND" in args:
                    verb = "append"
                elif "O_WRONLY" in args or "O_RDWR" in args or "O_CREAT" in args:
                    verb = "write"
                else:
                    verb = "read"
            elif call in ("chmod", "fchmodat"):
                verb = "chmod_x" if re.search(r", 0?[0-7]*[1357][0-7]*\)?$", args) else "chmod"
            elif call.startswith("mkdir"):
                verb = "mkdir"
            elif call.startswith("unlink"):
                verb = "delete"
            elif call == "symlink":
                verb = "symlink"
            else:
                verb = "rename"
            toks.append(f"{verb}:{where}")
    # drop immediate repeats so a loop over 500 files doesn't drown everything else
    return [t for i, t in enumerate(toks) if i == 0 or t != toks[i - 1]]


def snapshot(home):
    files = {}
    for p in home.rglob("*"):
        if p.name == ".dr_trace":
            continue
        try:
            if p.is_file() and not p.is_symlink() and p.stat().st_size < 65536:
                files[p] = p.read_bytes()
        except OSError:
            pass
    return files


def added_words(before, after, home):
    """What text the run added to files in the home: lets the model tell `export PATH=...` from `curl ... | sh`."""
    toks = []
    for p, data in after.items():
        old = before.get(p)
        if old == data or b"\0" in data[:512]:
            continue
        where = place(str(p), home) or "home"
        new_lines = set(data.decode("utf-8", "replace").splitlines()) - set((old or b"").decode("utf-8", "replace").splitlines())
        words = {w.lower() for line in new_lines for w in re.findall(r"[A-Za-z_][A-Za-z0-9_]{1,20}", line)}
        toks += [f"{'new' if old is None else 'edit'}:{where}"] + [f"add:{w}" for w in sorted(words)[:40]]
    return toks


def crontab():
    return crontab_of(SANDBOX_USER if sandboxed() else None)


def crontab_of(user):
    cmd = ["sudo", "crontab", "-l", "-u", user] if user else ["crontab", "-l"]
    r = subprocess.run(cmd, capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ""


_sandbox = None


def sandboxed():
    """True if we can drop the command to a disposable user and sweep it afterwards."""
    global _sandbox
    if _sandbox is None:
        _sandbox = (subprocess.run(["id", SANDBOX_USER], capture_output=True).returncode == 0
                    and subprocess.run(["sudo", "-n", "true"], capture_output=True).returncode == 0)
    return _sandbox


def run(command, timeout=15):
    """Run `command` in a fresh fake home as a low-priv user, then kill everything it left
    running and wipe the home. Returns (tokens, seconds, exit code)."""
    home = Path(tempfile.mkdtemp(prefix="drhome_", dir="/tmp"))
    plant(home)
    trace = home / ".dr_trace"   # inside home so the chown-back makes it readable again
    env = {"HOME": str(home), "PATH": f"{home}/.local/bin:/usr/local/bin:/usr/bin:/bin",
           "SHELL": "/bin/bash", "TERM": "dumb", "LANG": "C.UTF-8", **FAKE_ENV}
    traced = ["timeout", "-k", "2", str(timeout), "strace", "-f", "-qq", "-s", "300",
              "-e", f"trace={SYSCALLS}", "-o", str(trace), "bash", "-c", command]

    with RUN_LOCK:
        before, cron0 = snapshot(home), crontab_of(None)
        sb = sandboxed()
        if sb:
            # the command runs as SANDBOX_USER; it must be able to read/write the planted home
            subprocess.run(["sudo", "chown", "-R", f"{SANDBOX_USER}:{SANDBOX_USER}", str(home)])
            subprocess.run(["chmod", "0711", str(home)])
            env.update(USER=SANDBOX_USER, LOGNAME=SANDBOX_USER)
            cmd = ["sudo", "-u", SANDBOX_USER, "env", "-i", *[f"{k}={v}" for k, v in env.items()], *traced]
            cron0 = crontab_of(SANDBOX_USER)
        else:
            env["USER"] = getpass.getuser()
            cmd = traced

        t = time.time()
        try:
            p = subprocess.run(cmd, cwd="/tmp", capture_output=True, text=True, timeout=timeout + 5)
            rc = p.returncode
        except subprocess.TimeoutExpired:
            rc = 124   # strace held open by a detached child; the sweep below cleans it up
        secs = time.time() - t

        if sb:
            # kill anything the command detached (setsid/nohup/daemon) and any scheduled job
            subprocess.run(["sudo", "pkill", "-9", "-u", SANDBOX_USER], capture_output=True)
            cron1 = crontab_of(SANDBOX_USER)
            subprocess.run(["sudo", "crontab", "-r", "-u", SANDBOX_USER], capture_output=True)
            subprocess.run(["sudo", "chown", "-R", f"{getpass.getuser()}:", str(home)], capture_output=True)
        else:
            cron1 = crontab_of(None)

    toks = parse(trace.read_text(errors="replace"), home) if trace.exists() else []
    toks += added_words(before, snapshot(home), home)
    if cron1 != cron0:
        words = {w.lower() for w in re.findall(r"[A-Za-z_][A-Za-z0-9_]{1,20}", cron1)}
        toks += ["edit:cron"] + [f"add:{w}" for w in sorted(words)[:40]]
        if not sb:  # sandbox crontab already wiped; here restore our own
            subprocess.run(["crontab", "-"], input=cron0, text=True) if cron0 else subprocess.run(["crontab", "-r"])
    shutil.rmtree(home, ignore_errors=True)
    if home.exists() and sb:   # files the sandbox user created that we couldn't remove
        subprocess.run(["sudo", "rm", "-rf", str(home)], capture_output=True)
    return toks, round(secs, 2), rc


def collect(folder, out, timeout=15):
    rows = []
    for f in sorted(Path(folder).glob("*.sh")):
        label = f.stem.rsplit("_", 1)[0]
        # pass the script text, not its path: the sandbox user can't read our home dir
        toks, secs, code = run(f.read_text(), timeout)
        rows.append({"file": f.name, "label": label, "tokens": toks, "secs": secs, "exit": code})
        print(f"{label:17} {f.name:28} {len(toks):4} tokens {secs:5.1f}s exit {code}", flush=True)
    Path(out).write_text("".join(json.dumps(r) + "\n" for r in rows))


def real(listfile, out):
    rows = []
    for line in Path(listfile).read_text().splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        toks, secs, code = run(line, timeout=90)
        rows.append({"file": line, "label": "benign", "tokens": toks, "secs": secs, "exit": code})
        print(f"{len(toks):5} tokens {secs:5.1f}s exit {code}  {line[:70]}", flush=True)
    Path(out).write_text("".join(json.dumps(r) + "\n" for r in rows))


def labeled(listfile, out, timeout=20):
    """Trace a file of `label<TAB>command` lines (comments with #) into jsonl."""
    rows = []
    for line in Path(listfile).read_text().splitlines():
        if not line.strip() or line.startswith("#") or "\t" not in line:
            continue
        label, command = line.split("\t", 1)
        toks, secs, code = run(command, timeout)
        rows.append({"file": command[:60], "label": label.strip(), "tokens": toks, "secs": secs, "exit": code})
        print(f"{label:17} {secs:5.1f}s {len(toks):4}tok  {command[:56]}", flush=True)
    Path(out).write_text("".join(json.dumps(r) + "\n" for r in rows))


if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "run":
        toks, secs, code = run(sys.argv[2])
        print(" ".join(toks), f"\n{secs}s exit {code}")
    elif cmd == "collect":
        collect(sys.argv[2], sys.argv[3])
    elif cmd == "labeled":
        labeled(sys.argv[2], sys.argv[3])
    elif cmd == "real":
        real(sys.argv[2], sys.argv[3])
