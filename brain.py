"""The behaviour classifier: TF-IDF over trace tokens + logistic regression.

A Dry Run report is a bag of tokens from one traced run (see dryrun.py). This labels the
whole run benign / credential_theft / exfiltration / persistence / miner, with a confidence
and the tokens that pushed the decision.

    uv run brain.py train        # fits model.pkl from data/train.jsonl
    uv run brain.py eval         # scores data/test.jsonl, vs the rule baseline
"""
import json
import pickle
import sys
from pathlib import Path

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline

HERE = Path(__file__).parent
MODEL = HERE / "model.pkl"
LABELS = ["benign", "credential_theft", "exfiltration", "persistence", "miner"]
BENIGN, THRESHOLD = "benign", 0.5


def load(name):
    rows = [json.loads(l) for l in open(HERE / "data" / f"{name}.jsonl") if l.strip()]
    return rows


def build():
    # tokens are already discrete (read:secret_ssh_key, net:web, add:path). Treat each as a word,
    # keep 1- and 2-grams so "read a secret THEN send to the net" can matter, and never lowercase.
    return Pipeline([
        ("tf", TfidfVectorizer(analyzer="word", token_pattern=r"\S+", ngram_range=(1, 2),
                               lowercase=False, min_df=1, sublinear_tf=True)),
        ("lr", LogisticRegression(C=8, max_iter=2000, class_weight="balanced")),
    ])


def text(row):
    return " ".join(row["tokens"])


def train():
    rows = load("train")
    model = build().fit([text(r) for r in rows], [r["label"] for r in rows])
    MODEL.write_bytes(pickle.dumps(model))
    print(f"trained on {len(rows)} runs -> {MODEL.name}")
    return model


def predict(model, tokens):
    """Return (label, confidence, top tokens that argued for it)."""
    s = " ".join(tokens)
    probs = model.predict_proba([s])[0]
    i = probs.argmax()
    label, conf = model.classes_[i], probs[i]
    tf, lr = model.named_steps["tf"], model.named_steps["lr"]
    row = lr.coef_[list(lr.classes_).index(label)]
    vocab = tf.get_feature_names_out()
    present = set(s.split())
    seen = {}
    x = tf.transform([s])
    for j in x.indices:
        feat = vocab[j]
        if " " in feat and not all(p in present for p in feat.split()):
            continue
        seen[feat] = x[0, j] * row[j]
    reasons = [f for f, _ in sorted(seen.items(), key=lambda kv: kv[1], reverse=True)[:4] if seen[f] > 0]
    return label, float(conf), reasons


def rules(tokens):
    """The if/else baseline a developer would write: flag on a keyword list. First match wins."""
    s = set(tokens)
    has = lambda p: any(t.startswith(p) for t in tokens)
    read_secret = has("read:secret") or has("list:secret")
    sends = has("net:") or any("arg:upload" == t or "arg:url_raw_ip" == t for t in tokens)
    if read_secret and sends:
        return "exfiltration"
    if any(t in s for t in ("edit:cron", "new:systemd_user", "new:autostart", "new:ssh_authorized_keys",
                            "append:ssh_authorized_keys", "new:git_hook")) or "add:crontab" in s:
        return "persistence"
    if "arg:stratum" in s or has("hidden_drop"):
        return "miner"
    if read_secret:
        return "credential_theft"
    return "benign"


def evaluate(name="test"):
    import numpy as np
    model = pickle.loads(MODEL.read_bytes())
    rows = load(name)
    y = [r["label"] for r in rows]
    bp = [predict(model, r["tokens"])[0] for r in rows]
    kp = [rules(r["tokens"]) for r in rows]

    def report(name, pred):
        acc = np.mean([p == t for p, t in zip(pred, y)])
        # the dangerous miss: a real attack called benign
        missed = np.mean([p == BENIGN and t != BENIGN for p, t in zip(pred, y)])
        # the annoying miss: a benign install called an attack
        false_alarm = np.mean([p != BENIGN and t == BENIGN for p, t in zip(pred, y)])
        print(f"  {name:14} accuracy {acc:5.1%}   attack called safe {missed:5.1%}   "
              f"install called attack {false_alarm:5.1%}")
        return {"accuracy": round(float(acc), 3), "missed": round(float(missed), 3),
                "false_alarm": round(float(false_alarm), 3)}

    print(f"\nHeld-out test: {len(rows)} runs")
    out = {"n": len(rows), "model": report("model", bp), "rules": report("keyword rules", kp)}
    # per-label recall for the model
    print("\n  model recall by label:")
    for lab in LABELS:
        idx = [i for i, t in enumerate(y) if t == lab]
        rec = np.mean([bp[i] == lab for i in idx]) if idx else 0
        print(f"    {lab:17} {rec:5.1%}  ({len(idx)})")
    (HERE / "data" / f"bench_{name}.json").write_text(json.dumps(out))
    return out


if __name__ == "__main__":
    if sys.argv[1] == "train":
        train()
    else:
        evaluate(sys.argv[2] if len(sys.argv) > 2 else "test")
