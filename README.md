# VitePress + Pandoc EPUB Template

A cross-platform documentation template for building:

- a **VitePress static documentation website**
- an **EPUB e-book**
- from the same Markdown source files

This project was created for technical and research documentation workflows
where static HTML alone is not always sufficient.

---

## Motivation

While writing technical and research documents, I found that static HTML,
although convenient, is not always the most appropriate distribution format.

Readers consume material across:

- tablets
- e-readers
- mobile devices
- offline environments

In these contexts, providing an **EPUB version** is often more practical and usable
than static HTML alone.

As for PDF:

- If the goal is a fully typeset academic document, it should be written in **TeX** properly.
- If the goal is a responsive reading experience, **PDF is the wrong medium**.

This template reflects that philosophy:

- Web → VitePress
- Ebook → EPUB (Pandoc)
- Academic typesetting → TeX (outside the scope of this tool)

Markdown remains the single source of truth.

---

## Features

- Static documentation site powered by VitePress
- EPUB generation using Pandoc
- Clean separation between web and book pipelines
- Cross-platform support (Debian, RHEL, macOS)
- Automatic OS detection for Pandoc installation
- Automatic conversion of VitePress containers for EPUB compatibility
- Optional remote image embedding into EPUB
- Configuration-driven metadata via `project.config.env`

---

## Supported Platforms

| OS | Supported |
|---|---|
| Debian / Ubuntu | Yes |
| RHEL / Fedora / Rocky / Alma | Yes |
| macOS | Yes |
| Windows (WSL recommended) | Partial |

---

## Project Structure

```text
.
├── bootstrap-vitepress-init.sh
├── bootstrap-vitepress-config.sh
├── project.config.env
├── docs/
│   ├── index.md
│   ├── free-sharing-for-two.md
│   └── .vitepress/
│       └── config.mts
└── scripts/
    ├── install-pandoc.sh
    └── make-epub.sh
```

---

## Quick Start

### 1) Initialize a new project

```bash
chmod +x bootstrap-vitepress-init.sh
./bootstrap-vitepress-init.sh my-book
cd my-book
```

This will:

- create `package.json`
- create `docs/`
- create `scripts/`
- install VitePress

---

### 2) Generate configuration

```bash
chmod +x bootstrap-vitepress-config.sh
./bootstrap-vitepress-config.sh
```

This generates:

- `project.config.env`
- `docs/.vitepress/config.mts`

You can modify `project.config.env` at any time.

---

## Running the Documentation Site

Start the development server:

```bash
npm run docs:dev
```

Open:

```
http://localhost:5173
```

---

## Building Static HTML

```bash
npm run docs:build
```

Output directory:

```
docs/.vitepress/dist/
```

This can be deployed to:

- GitHub Pages
- Netlify
- Vercel
- any static host

---

## Installing Pandoc

Pandoc is required only for EPUB generation.

Install automatically:

```bash
npm run pandoc:install
```

The installer detects:

- apt-get (Debian/Ubuntu)
- dnf / yum (RHEL-based)
- brew (macOS)

---

## macOS Installation Options

Pandoc can be installed via:

### Homebrew

```bash
brew install pandoc
```

https://brew.sh

### MacPorts

```bash
sudo port install pandoc
```

https://www.macports.org

### Official Installer

Download the `.pkg` installer from:

https://pandoc.org/installing.html

---

## Generating EPUB

After installing Pandoc:

```bash
npm run epub
```

Output file:

```
<BOOK_SLUG>.epub
```

Example:

```
my-book.epub
```

---

## Configuration (`project.config.env`)

This file controls both:

- VitePress metadata
- EPUB metadata

Example:

```bash
SITE_TITLE="Example Documentation Site"
SITE_DESC="Example description"

BOOK_TITLE="Example EPUB Book"
BOOK_AUTHOR="Anonymous Author"
BOOK_AUTHOR_EMAIL="author@example.invalid"
BOOK_PUBLISHER="Anonymous Publisher"

BOOK_LANG="en"
BOOK_SLUG="example-book"
BOOK_DATE="2000-01-01"

BOOK_INPUTS="docs/index.md docs/free-sharing-for-two.md"
BOOK_TOC_DEPTH="3"
BOOK_CHAPTER_LEVEL="2"
```

---

## Adding Chapters

1. Add Markdown files under `docs/`
2. Update build order in `project.config.env`

Example:

```bash
BOOK_INPUTS="docs/index.md docs/ch1.md docs/ch2.md"
```

Pandoc will concatenate chapters in that order.

---

## EPUB-Specific Processing

### VitePress Container Handling

Blocks like:

```md
::: info
Important note
:::
```

are converted into blockquotes during EPUB generation
to avoid Pandoc parsing issues.

---

### Remote Image Embedding

Markdown images like:

```md
![image](https://example.com/image.png)
```

are automatically:

- downloaded
- stored locally
- embedded into the EPUB

This ensures offline compatibility and better e-reader support.

---

## Optional Dependencies

| Tool      | Required    | Purpose                                   |
|-----------|------------|-------------------------------------------|
| Node.js   | Yes        | VitePress                                 |
| npm       | Yes        | Build scripts                             |
| Pandoc    | EPUB only  | Ebook generation                          |
| Python3   | Recommended| Image embedding & container conversion    |

If Python3 is missing:

- EPUB still builds
- Some advanced processing may be skipped

---

## Recommended Workflow

1. Write documentation in Markdown.
2. Preview with VitePress.
3. Deploy static HTML if needed.
4. Generate EPUB for distribution.
5. Use TeX separately if producing serious academic PDFs.

---

## Philosophy

- Markdown is the source of truth.
- HTML is for the web.
- EPUB is for portable reading.
- TeX is for formal typesetting.
- Tools should not be forced to behave like something they are not.

---
