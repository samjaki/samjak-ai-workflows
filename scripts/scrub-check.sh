#!/usr/bin/env bash
# scrub-check.sh - pre-publish scan for the public workflows repo.
#
# Usage:
#   bash scripts/scrub-check.sh [DIR]        scan DIR (default: repo root, the parent of scripts/)
#   bash scripts/scrub-check.sh --self-test run the built-in self-test in a temp folder
#
# Exit codes: 0 = clean, 1 = findings (do not publish), 2 = usage/setup error.
# Findings print file:line, the rule name and a masked excerpt. Secret values are never printed in full.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "scrub-check: python3 is required" >&2
  exit 2
fi

MODE="scan"
TARGET=""
if [ "${1:-}" = "--self-test" ]; then
  MODE="self-test"
elif [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  sed -n '2,9p' "$0"
  exit 0
else
  TARGET="${1:-$(dirname "$HERE")}"
fi

SCRUB_MODE="$MODE" SCRUB_TARGET="$TARGET" SCRUB_HERE="$HERE" python3 - <<'PY'
import os, re, sys, tempfile, shutil

mode = os.environ["SCRUB_MODE"]
target = os.environ["SCRUB_TARGET"]
here = os.environ["SCRUB_HERE"]

# Files that describe the rules themselves and legitimately mention paths.
# They are still scanned for secrets, emails, phones and forbidden names.
DOC_FILES = {"SCRUBBING-CHECKLIST.md"}
SELF = os.path.realpath(os.path.join(here, "scrub-check.sh"))

SKIP_DIRS = {".git", "node_modules", "__pycache__", ".venv", "venv"}
TEXT_EXT = None  # scan every file that decodes as text
MAX_BYTES = 5 * 1024 * 1024

# Forbidden client / firm names, assembled so this script does not contain them literally.
FORBIDDEN_NAMES = ["coo" + "ley"]

SECRET_RULES = [
    ("private-key", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |DSA |PGP )?PRIVATE KEY-----")),
    ("github-token", re.compile(r"\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b")),
    ("openai-style-key", re.compile(r"\bsk-(?:proj-|ant-)?[A-Za-z0-9_-]{20,}\b")),
    ("slack-token", re.compile(r"\bxox[abprs]-[A-Za-z0-9-]{10,}\b")),
    ("aws-access-key", re.compile(r"\b(?:AKIA|ASIA)[0-9A-Z]{16}\b")),
    ("google-api-key", re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b")),
    ("stripe-key", re.compile(r"\b[sr]k_(?:live|test)_[0-9A-Za-z]{16,}\b")),
    ("jwt", re.compile(r"\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b")),
    ("bearer-token", re.compile(r"(?i)\bbearer\s+[A-Za-z0-9._~+/=-]{20,}")),
    ("assigned-secret", re.compile(
        r"(?i)\b(?:api[_-]?key|apikey|secret|token|password|passwd|pwd|client[_-]?secret|access[_-]?key)"
        r"\b\s*[\"']?\s*[:=]\s*[\"']?([^\s\"',}]{12,})")),
    ("n8n-credential-id", re.compile(r'"credentials"\s*:\s*\{[^}]*"id"\s*:\s*"[^"]+"', re.S)),
]

PLACEHOLDER = re.compile(
    r"(?i)^(?:x{3,}|\*{3,}|<[^>]*>|\{\{.*\}\}|\$\{.*\}|\$[A-Z_]+|your[_-].*|example.*|placeholder.*|"
    r"changeme.*|replace.*|redacted.*|none|null|true|false|process\.env.*|env\..*|os\.environ.*|\[.*\])$")

OTHER_RULES = [
    ("email", re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")),
    ("phone", re.compile(r"(?<![\d\w])(?:\+?1[ .-]?)?\(?\d{3}\)?[ .-]\d{3}[ .-]\d{4}(?![\d\w])")),
    ("internal-path", re.compile(r"(?:/home/box|/cursor/stores|/workspace/|~?/\.ssh/|[A-Za-z]:\\Users\\)")),
    ("internal-host-or-ip", re.compile(r"\b(?:100\.\d{1,3}\.\d{1,3}\.\d{1,3}|10\.\d{1,3}\.\d{1,3}\.\d{1,3})\b")),
    ("internal-id", re.compile(r"(?i)\b(?:notion\.so|notion\.site)/[A-Za-z0-9_/-]*[0-9a-f]{32}\b")),
    ("positioning", re.compile(r"(?i)\bleading expert\b")),
]
EMAIL_ALLOW = re.compile(r"(?i)@(?:example\.(?:com|org|net)|[a-z0-9.-]*example|users\.noreply\.github\.com|yourdomain\.com|domain\.com)$")
NAME_RULE = re.compile(r"(?i)\b(?:" + "|".join(re.escape(n) for n in FORBIDDEN_NAMES) + r")\b")

def mask(s):
    s = s.strip()
    if len(s) <= 6:
        return s[:2] + "***"
    return s[:4] + "***" + "(len %d)" % len(s)

def is_text(path):
    try:
        with open(path, "rb") as f:
            chunk = f.read(8192)
        if b"\x00" in chunk:
            return False
        chunk.decode("utf-8")
        return True
    except Exception:
        return False

def scan(root):
    findings = []
    scanned = 0
    root = os.path.abspath(root)
    paths = []
    if os.path.isfile(root):
        paths.append(root)
    else:
        for dp, dns, fns in os.walk(root):
            dns[:] = [d for d in dns if d not in SKIP_DIRS]
            for fn in fns:
                paths.append(os.path.join(dp, fn))
    for p in sorted(paths):
        rel = os.path.relpath(p, root if os.path.isdir(root) else os.path.dirname(root))
        base = os.path.basename(p)
        low = base.lower()
        if low == ".env" or low.startswith(".env.") or low.endswith((".pem", ".key", ".p12", ".pfx")) or "credential" in low and low.endswith(".json"):
            findings.append((rel, 0, "sensitive-filename", base))
            continue
        try:
            if os.path.getsize(p) > MAX_BYTES or not is_text(p):
                continue
            text = open(p, encoding="utf-8", errors="replace").read()
        except Exception as e:
            findings.append((rel, 0, "unreadable", str(e)[:60]))
            continue
        scanned += 1
        is_self = os.path.realpath(p) == SELF
        is_doc = base in DOC_FILES
        lines = text.splitlines()

        def add(lineno, rule, excerpt):
            findings.append((rel, lineno, rule, excerpt))

        for i, line in enumerate(lines, 1):
            if not is_self:
                for rule, rx in SECRET_RULES:
                    if rule == "n8n-credential-id":
                        continue
                    for m in rx.finditer(line):
                        if rule == "assigned-secret":
                            val = m.group(1)
                            if PLACEHOLDER.match(val) or not re.search(r"\d", val) and not re.search(r"[A-Z].*[a-z]|[a-z].*[A-Z]", val):
                                continue
                        add(i, rule, mask(m.group(0)))
                for m in NAME_RULE.finditer(line):
                    add(i, "forbidden-client-name", "[name hidden]")
            for rule, rx in OTHER_RULES:
                if is_self:
                    continue
                if rule == "internal-path" and is_doc:
                    continue
                for m in rx.finditer(line):
                    val = m.group(0)
                    if rule == "email" and EMAIL_ALLOW.search(val):
                        continue
                    if rule == "phone" and re.search(r"555[ .-]?01\d\d", val):
                        continue
                    add(i, rule, mask(val) if rule in ("email", "phone") else val[:40])
        if not is_self and low.endswith(".json"):
            for m in SECRET_RULES[-1][1].finditer(text):
                ln = text.count("\n", 0, m.start()) + 1
                add(ln, "n8n-credential-id", "credentials block with id")
    return scanned, findings

def report(root, scanned, findings):
    if not findings:
        print(f"scrub-check: CLEAN ({scanned} text files scanned in {root})")
        return 0
    print(f"scrub-check: {len(findings)} finding(s) in {root} ({scanned} text files scanned)")
    for rel, ln, rule, ex in findings:
        print(f"  {rel}:{ln}  [{rule}]  {ex}")
    print("scrub-check: FAIL. Fix or remove the items above before publishing.")
    return 1

def self_test():
    tmp = tempfile.mkdtemp(prefix="scrub-selftest-")
    ok = True
    try:
        bad = os.path.join(tmp, "bad")
        good = os.path.join(tmp, "good")
        os.makedirs(bad); os.makedirs(good)
        fake = {
            "gh": "ghp_" + "A1b2C3d4E5f6G7h8I9j0K1l2M3n4O5p6Q7r8",
            "sk": "sk-" + "proj-" + "abcdefghijklmnopqrstuvwxyz1234",
            "aws": "AKIA" + "ABCDEFGHIJKLMNOP",
        }
        with open(os.path.join(bad, "leak.md"), "w") as f:
            f.write("token " + fake["gh"] + "\n")
            f.write("key " + fake["sk"] + "\n")
            f.write("aws " + fake["aws"] + "\n")
            f.write("api_key = \"" + "Zx9" * 8 + "\"\n")
            f.write("contact jane.doe" + "@" + "realcompany.com or 313" + "-555-" + "7788\n")
            f.write("saved to " + "/home/" + "box/agent-data/x and " + "/cursor/" + "stores/y\n")
            f.write("client " + "Coo" + "ley LLP\n")
            f.write("Sam is a leading" + " expert\n")
        with open(os.path.join(bad, "wf.json"), "w") as f:
            f.write('{"nodes":[{"credentials":{"gmailOAuth2":{"id":"abc123","name":"Gmail"}}}]}')
        with open(os.path.join(bad, ".env"), "w") as f:
            f.write("X=1\n")
        with open(os.path.join(good, "README.md"), "w") as f:
            f.write("Contact name@example.com or 313-555-0100.\n")
            f.write("Set API_KEY=<your key> and token = ${N8N_TOKEN}\n")
            f.write("Work for an Am Law 25 law firm. Ex-Microsoft.\n")
            f.write('{"credentials":{"gmailOAuth2":{}}}\n')
        s1, f1 = scan(bad)
        s2, f2 = scan(good)
        rules = {r for _, _, r, _ in f1}
        expected = {"github-token", "openai-style-key", "aws-access-key", "assigned-secret", "email", "phone",
                    "internal-path", "forbidden-client-name", "positioning", "n8n-credential-id", "sensitive-filename"}
        missing = expected - rules
        print(f"self-test: bad sample -> {len(f1)} findings, rules hit: {', '.join(sorted(rules))}")
        if missing:
            ok = False
            print("self-test: MISSED rules: " + ", ".join(sorted(missing)))
        print(f"self-test: good sample -> {len(f2)} findings")
        for x in f2:
            print("   unexpected:", x)
        if f2:
            ok = False
        # staged repo itself must be clean
        repo_root = os.path.dirname(here)
        s3, f3 = scan(repo_root)
        rc = report(repo_root, s3, f3)
        if rc != 0:
            ok = False
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print("self-test: " + ("PASS" if ok else "FAIL"))
    return 0 if ok else 1

if mode == "self-test":
    sys.exit(self_test())
if not os.path.exists(target):
    print(f"scrub-check: path not found: {target}", file=sys.stderr)
    sys.exit(2)
scanned, findings = scan(target)
sys.exit(report(target, scanned, findings))
PY
