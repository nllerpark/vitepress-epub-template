#!/usr/bin/env bash
set -euo pipefail

FORCE=0
[ "${1:-}" = "--force" ] && FORCE=1

CFG="project.config.env"
if [ -f "$CFG" ] && [ "$FORCE" -ne 1 ]; then
  echo "OK: $CFG already exists. Edit it, or rerun with --force."
  exit 0
fi

# defaults (override via env before running, or edit project.config.env after)
SITE_TITLE="${SITE_TITLE:-사내 보안을 위한 Bitwarden 101}"
SITE_DESC="${SITE_DESC:-VitePress + Pandoc 기반 정적 문서/EPUB 템플릿}"

BOOK_TITLE="${BOOK_TITLE:-사내 보안을 위한 Bitwarden 101}"
BOOK_AUTHOR="${BOOK_AUTHOR:-Mlle Math Gaki}"
BOOK_AUTHOR_EMAIL="${BOOK_AUTHOR_EMAIL:-mathgaki@outlook.com}"
BOOK_PUBLISHER="${BOOK_PUBLISHER:-NinjaSlayer}"
BOOK_RIGHTS="${BOOK_RIGHTS:-© $(date +%Y) ${BOOK_AUTHOR}}"
BOOK_LANG="${BOOK_LANG:-ko}"
BOOK_SLUG="${BOOK_SLUG:-bitwarden-101}"
BOOK_DATE="${BOOK_DATE:-$(date +%F)}"

# optional
BOOK_INPUTS="${BOOK_INPUTS:-docs/index.md docs/free-sharing-for-two.md}"
BOOK_COVER="${BOOK_COVER:-}"  # e.g., docs/public/cover.png
BOOK_CSS="${BOOK_CSS:-}"      # e.g., scripts/epub.css
BOOK_TOC_DEPTH="${BOOK_TOC_DEPTH:-3}"
BOOK_CHAPTER_LEVEL="${BOOK_CHAPTER_LEVEL:-2}"

cat > "$CFG" <<EOF
# ---- Site (VitePress) ----
SITE_TITLE="${SITE_TITLE}"
SITE_DESC="${SITE_DESC}"

# ---- Book (Pandoc EPUB) ----
BOOK_TITLE="${BOOK_TITLE}"
BOOK_AUTHOR="${BOOK_AUTHOR}"
BOOK_AUTHOR_EMAIL="${BOOK_AUTHOR_EMAIL}"
BOOK_PUBLISHER="${BOOK_PUBLISHER}"
BOOK_RIGHTS="${BOOK_RIGHTS}"
BOOK_LANG="${BOOK_LANG}"
BOOK_SLUG="${BOOK_SLUG}"
BOOK_DATE="${BOOK_DATE}"

# Book content order (space-separated paths)
BOOK_INPUTS="${BOOK_INPUTS}"

# Optional assets
BOOK_COVER="${BOOK_COVER}"
BOOK_CSS="${BOOK_CSS}"

# TOC / chapter split
BOOK_TOC_DEPTH="${BOOK_TOC_DEPTH}"
BOOK_CHAPTER_LEVEL="${BOOK_CHAPTER_LEVEL}"
EOF

mkdir -p docs/.vitepress
cat > docs/.vitepress/config.mts <<EOF
import { defineConfig } from 'vitepress'

export default defineConfig({
  title: "${SITE_TITLE}",
  description: "${SITE_DESC}",
  themeConfig: {
    nav: [
      { text: '개인용', link: '/' },
      { text: '무료 공유', link: '/free-sharing-for-two' }
    ],
    sidebar: [
      {
        text: '강좌',
        items: [
          { text: '개인용 시작하기', link: '/' },
          { text: '두 명을 위한 무료 공유', link: '/free-sharing-for-two' }
        ]
      }
    ]
  }
})
EOF

echo "Wrote: $CFG"
echo "Wrote: docs/.vitepress/config.mts"
echo "Next:"
echo "  npm run docs:dev"
echo "  npm run pandoc:install"
echo "  npm run epub"