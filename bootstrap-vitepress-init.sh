#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:-vitepress-book}"

need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' not found in PATH"; exit 1; }; }
need_cmd node
need_cmd npm

mkdir -p "$PROJECT_DIR"
cd "$PROJECT_DIR"

if [ ! -f package.json ]; then
  npm init -y >/dev/null
fi

npm i -D vitepress >/dev/null

mkdir -p docs/.vitepress scripts docs/public/img

# minimal docs if missing
if [ ! -f docs/index.md ]; then
cat > docs/index.md <<'EOF'
---
title: 홈
description: 문서 홈
---

# 문서 홈

이 문서는 VitePress로 만들어졌습니다.
EOF
fi

# sample second page (optional)
if [ ! -f docs/free-sharing-for-two.md ]; then
cat > docs/free-sharing-for-two.md <<'EOF'
---
title: 두 명을 위한 무료 공유
description: Free Sharing for Two
---

# 두 명을 위한 무료 공유

(여기에 내용 작성)
EOF
fi

# copy helper scripts if missing
if [ ! -f scripts/install-pandoc.sh ]; then
cat > scripts/install-pandoc.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

have() { command -v "$1" >/dev/null 2>&1; }

if have pandoc; then
  echo "OK: pandoc already installed ($(pandoc --version | head -n 1))"
  exit 0
fi

OS="$(uname -s)"

case "$OS" in
  Darwin)
    if ! have brew; then
      echo "ERROR: Homebrew not found. Install it first, then rerun:"
      echo "  https://brew.sh"
      exit 1
    fi
    brew update
    brew install pandoc
    ;;
  Linux)
    # prefer /etc/os-release
    if [ -f /etc/os-release ]; then
      # shellcheck disable=SC1091
      . /etc/os-release
      ID_L="${ID:-}"
      IDLIKE_L="${ID_LIKE:-}"
    else
      ID_L=""; IDLIKE_L=""
    fi

    if have apt-get; then
      sudo apt-get update
      sudo apt-get install -y pandoc
    elif have dnf; then
      sudo dnf install -y pandoc
    elif have yum; then
      sudo yum install -y pandoc
    else
      echo "ERROR: No supported package manager found (apt-get/dnf/yum)."
      echo "Install pandoc manually: https://pandoc.org/installing.html"
      exit 1
    fi
    ;;
  *)
    echo "ERROR: Unsupported OS: $OS"
    echo "Install pandoc manually: https://pandoc.org/installing.html"
    exit 1
    ;;
esac

echo "OK: pandoc installed ($(pandoc --version | head -n 1))"
EOF
chmod +x scripts/install-pandoc.sh
fi

if [ ! -f scripts/make-epub.sh ]; then
cat > scripts/make-epub.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

CFG_FILE="${CFG_FILE:-project.config.env}"

if [ ! -f "$CFG_FILE" ]; then
  echo "ERROR: $CFG_FILE not found."
  echo "Run: ./bootstrap-vitepress-config.sh"
  exit 1
fi

# shellcheck disable=SC1090
source "$CFG_FILE"

need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' not found"; exit 1; }; }
need_cmd pandoc

# python is used for container + image steps; make it optional but recommended
HAVE_PY=1
if ! command -v python3 >/dev/null 2>&1; then
  HAVE_PY=0
  echo "WARN: python3 not found. Skipping container conversion and image embedding."
fi

OUT="${1:-${BOOK_SLUG:-book}.epub}"
TMP_DIR=".epub_tmp"
IMG_DIR="docs/public/img"
BOOK_MD="$TMP_DIR/book.md"
META_YML="$TMP_DIR/metadata.yml"

mkdir -p "$TMP_DIR" "$IMG_DIR"

# book input order: set BOOK_INPUTS="docs/a.md docs/b.md ..."
if [ -n "${BOOK_INPUTS:-}" ]; then
  # shellcheck disable=SC2206
  INPUTS=($BOOK_INPUTS)
else
  INPUTS=(docs/index.md)
  [ -f docs/free-sharing-for-two.md ] && INPUTS+=(docs/free-sharing-for-two.md)
fi

cat "${INPUTS[@]}" > "$BOOK_MD"

if [ "$HAVE_PY" -eq 1 ]; then
python3 - <<'PY'
import re
p = ".epub_tmp/book.md"
s = open(p, "r", encoding="utf-8").read()

# Convert VitePress containers to blockquotes for better pandoc compatibility
def repl(m):
    kind = m.group(1).strip()
    title = (m.group(2) or "").strip()
    body = m.group(3).strip()
    head = f"[{kind.upper()}] {title}".strip()
    lines = [f"> {head}"] if head else [f"> {kind.upper()}"]
    for ln in body.splitlines():
        lines.append("> " + ln)
    return "\n".join(lines) + "\n"

s = re.sub(r"^:::\s*([a-zA-Z]+)\s*(.*)\n(.*?)\n:::\s*$", repl, s, flags=re.M|re.S)
open(p, "w", encoding="utf-8").write(s)
PY
fi

if [ "$HAVE_PY" -eq 1 ]; then
python3 - <<'PY'
import re, os, hashlib, subprocess

book_md = ".epub_tmp/book.md"
img_dir = "docs/public/img"

text = open(book_md, "r", encoding="utf-8").read()
urls = re.findall(r'!\[[^\]]*\]\((https?://[^)]+)\)', text)
urls = list(dict.fromkeys(urls))

def safe_name(url: str) -> str:
    ext = ".png"
    m = re.search(r'\.(png|jpg|jpeg|webp)(\?.*)?$', url, re.I)
    if m:
        ext = "." + m.group(1).lower().replace("jpeg","jpg")
    h = hashlib.sha1(url.encode("utf-8")).hexdigest()[:12]
    return f"{h}{ext}"

def have(cmd):
    return subprocess.call(["bash","-lc", f"command -v {cmd} >/dev/null 2>&1"]) == 0

downloaded = []
for url in urls:
    name = safe_name(url)
    path = os.path.join(img_dir, name)
    if not os.path.exists(path):
        if have("curl"):
            cmd = f'curl -L --fail --silent --show-error -o "{path}" "{url}"'
        elif have("wget"):
            cmd = f'wget -q -O "{path}" "{url}"'
        else:
            continue
        if subprocess.call(["bash","-lc", cmd]) != 0:
            try: os.remove(path)
            except: pass
            continue
    downloaded.append((url, f"{img_dir}/{name}"))

for url, local in downloaded:
    text = text.replace(f"({url})", f"({local})")

open(book_md, "w", encoding="utf-8").write(text)
print(f"Images embedded: {len(downloaded)}")
PY
fi

cat > "$META_YML" <<EOF
title: "${BOOK_TITLE}"
author:
  - "${BOOK_AUTHOR}"
rights: "${BOOK_RIGHTS}"
language: "${BOOK_LANG}"
publisher: "${BOOK_PUBLISHER}"
date: "${BOOK_DATE}"
EOF

EXTRA_ARGS=()
[ -n "${BOOK_COVER:-}" ] && EXTRA_ARGS+=(--epub-cover-image="$BOOK_COVER")
[ -n "${BOOK_CSS:-}" ] && EXTRA_ARGS+=(--css="$BOOK_CSS")

pandoc "$BOOK_MD" \
  -o "$OUT" \
  --metadata-file="$META_YML" \
  --toc --toc-depth="${BOOK_TOC_DEPTH:-3}" \
  --epub-chapter-level="${BOOK_CHAPTER_LEVEL:-2}" \
  "${EXTRA_ARGS[@]}"

echo "OK -> $OUT"
EOF
chmod +x scripts/make-epub.sh
fi

# package.json scripts (do not clobber existing)
node - <<'NODE'
const fs = require('fs');
const pkg = JSON.parse(fs.readFileSync('package.json','utf8'));
pkg.scripts = pkg.scripts || {};
pkg.scripts["docs:dev"] ||= "vitepress dev docs";
pkg.scripts["docs:build"] ||= "vitepress build docs";
pkg.scripts["docs:preview"] ||= "vitepress preview docs";
pkg.scripts["pandoc:install"] ||= "bash scripts/install-pandoc.sh";
pkg.scripts["epub"] ||= "bash scripts/make-epub.sh";
fs.writeFileSync('package.json', JSON.stringify(pkg, null, 2));
NODE

# .gitignore (append safely)
if [ ! -f .gitignore ]; then
  touch .gitignore
fi
grep -q "^node_modules/" .gitignore 2>/dev/null || cat >> .gitignore <<'EOF'

node_modules/
.epub_tmp/
docs/.vitepress/cache/
docs/.vitepress/dist/
*.epub
EOF

echo ""
echo "DONE(init). Next:"
echo "  cd $PROJECT_DIR"
echo "  ./bootstrap-vitepress-config.sh   # generate project.config.env + VitePress config"
echo "  npm run docs:dev"
echo "  npm run pandoc:install            # installs pandoc (apt/dnf/yum/brew)"
echo "  npm run epub                      # outputs <BOOK_SLUG>.epub"