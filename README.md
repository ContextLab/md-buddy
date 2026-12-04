<p align="center"><img src="docs/icon.png" width="128" alt="MD Buddy icon"></p>

<h1 align="center">MD Buddy</h1>

<p align="center">Quick Look previews for Markdown, Jupyter notebooks, source code and plain text on macOS.<br>
Select a file in Finder, press <kbd>Space</kbd>, and read it rendered.</p>

<p align="center">
  <img src="docs/screenshots/showcase-light.png" width="420" alt="Markdown preview, light mode">
  <img src="docs/screenshots/showcase-dark.png" width="420" alt="Markdown preview, dark mode">
</p>

MD Buddy is a Quick Look preview extension written from scratch in Swift. Markdown is parsed
natively with [cmark-gfm](https://github.com/swiftlang/swift-cmark), GitHub's C implementation of
CommonMark, and shown in a WebKit view styled like GitHub. Code is highlighted with a bundled copy
of [highlight.js](https://highlightjs.org), and math is typeset with a bundled copy of
[KaTeX](https://katex.org). The installed app is 1.8 MB and has no runtime dependencies.

## Features

**Markdown** (CommonMark plus GitHub Flavored Markdown)

- Headings, **bold**, *italic*, ~~strikethrough~~, `inline code`, links and autolinks
- Tables with column alignment, task lists, footnotes, nested lists and blockquotes
- Fenced code blocks with syntax highlighting for about 55 languages
- Images next to the file (`![](images/plot.png)`), including SVG
- Raw HTML: `<details>`, `<kbd>`, `<sub>`/`<sup>`, `<mark>`, `<img width=…>`, `<dl>`, aligned
  paragraphs and so on
- GitHub alerts (`> [!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`)
- YAML (`---`) and TOML (`+++`) front matter, shown as a collapsible block
- Math typeset as LaTeX: `$…$` and `\(…\)` inline, `$$…$$` and `\[…\]` as display equations.
  Prices such as "$5 and $10" are left alone, and so is anything in a code span or code block
- Heading anchors, so in-page links such as `[see below](#tables)` scroll the preview
- `.md`, `.markdown`, `.mdown`, `.mkd`, `.mkdn`, `.mdwn`, `.mdtext`, `.mdtxt`, `.Rmd`, `.qmd`

**Jupyter notebooks** (`.ipynb`), shown as a static, fully rendered notebook

- Markdown cells with everything listed above, including math and images attached to a cell.
  A LaTeX block written without dollar signs (`\begin{align}…\end{align}`) is typeset, as in
  Jupyter
- Code cells highlighted in the notebook's language, with their `[n]:` execution counts
- Outputs in their richest static form: HTML tables (pandas DataFrames, styled tables with
  their own colors), PNG, JPEG, GIF and SVG figures, Markdown, LaTeX, JSON and plain text
- Printed output, with stderr tinted, and error tracebacks with their terminal colors
- nbformat 4, and the older nbformat 3 on a best-effort basis

**Source code**: line numbers and highlighting for Python, R, Julia, MATLAB, C/C++,
Objective-C, Swift, Go, Rust, Java, Kotlin, Scala, JavaScript, TypeScript (`.tsx`), shell
scripts, SQL, LaTeX/BibTeX, YAML, TOML, JSON, CSS/SCSS, Makefiles, Dockerfiles and more. The
full list of extensions is `LanguageMap` in
[`DocumentKind.swift`](Core/Sources/MDBuddyCore/DocumentKind.swift).

**Plain text**: `.log` and other text files, in a monospaced font with soft wrapping.

Everything follows the system's light or dark appearance. Links open in your browser. Pinch
to zoom a preview.

### Code font size

Code, fenced code blocks and plain text are shown at 14 px. To change that, set macOS's
fixed-pitch font size, which MD Buddy reads if you have set it:

```bash
defaults write -g NSFixedPitchFontSize -float 16    # any size from 8 to 48
defaults delete -g NSFixedPitchFontSize             # back to MD Buddy's 14 px
```

The new size applies to the next file you preview. This is the Cocoa "user fixed-pitch font"
setting (`NSFont.userFixedPitchFont`); System Settings has no control for it, and any other app
that asks macOS for the user's fixed-pitch font gets the same size. When it isn't set, macOS
reports 11 pt; MD Buddy ignores that fallback and uses 14 px.

<table>
  <tr>
    <td><img src="docs/screenshots/quicklook-markdown-code.png" alt="Tables and highlighted code blocks in Quick Look"></td>
    <td><img src="docs/screenshots/quicklook-markdown-media.png" alt="Images and GitHub alerts in Quick Look"></td>
  </tr>
  <tr>
    <td align="center">Tables and code blocks</td>
    <td align="center">Local images, SVG and alerts</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/quicklook-python.png" alt="A Python file in Quick Look"></td>
    <td><img src="docs/screenshots/code-light.png" alt="A Python file, light mode"></td>
  </tr>
  <tr>
    <td align="center">A Python file (dark)</td>
    <td align="center">The same file (light)</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/quicklook-notebook.png" alt="A Jupyter notebook in Quick Look: Markdown cell with math"></td>
    <td><img src="docs/screenshots/quicklook-notebook-outputs.png" alt="A Jupyter notebook in Quick Look: tables and a figure"></td>
  </tr>
  <tr>
    <td align="center">A notebook: text, math, code</td>
    <td align="center">Its outputs: tables and figures</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/quicklook-markdown-math.png" alt="Typeset math in a Markdown file"></td>
    <td><img src="docs/screenshots/notebook-light.png" alt="A Jupyter notebook, light mode"></td>
  </tr>
  <tr>
    <td align="center">Math in a Markdown file</td>
    <td align="center">The notebook (light)</td>
  </tr>
</table>

The screenshots in this table, apart from the two light ones, are real Finder Quick Look
panels, captured by
[`scripts/screenshots.sh`](scripts/screenshots.sh).

## Install

You need macOS 13 or later (developed and tested on macOS 26.6) and [Xcode](https://apps.apple.com/app/xcode/id497799835) (the full
app; the Command Line Tools alone cannot build an app extension).

```bash
git clone https://github.com/ContextLab/md-buddy.git
cd md-buddy
make install
```

`make install` builds the app, copies it to `/Applications/MD Buddy.app`, registers the Quick
Look extension and resets Quick Look's cache. Then select a Markdown or code file in Finder and
press <kbd>Space</kbd>.

To install somewhere else: `scripts/install.sh --prefix ~/Applications`.

If previews don't change, open **System Settings › General › Login Items & Extensions**,
scroll to the *Extensions* list, click ⓘ next to **MD Buddy** and make sure Quick Look is
switched on. Opening `MD Buddy.app` shows the same instructions and a button that opens that
pane.

### Sharing a build with someone who doesn't have Xcode

`make dist` writes `dist/MD-Buddy-<version>.zip`. The app is signed ad hoc, not notarized, so
after unzipping it into `/Applications` the recipient has to clear the quarantine flag and open
it once:

```bash
xattr -dr com.apple.quarantine "/Applications/MD Buddy.app"
open "/Applications/MD Buddy.app"
```

## Uninstall

```bash
make uninstall
```

This removes `/Applications/MD Buddy.app`, unregisters the extension and resets Quick Look.

## Limitations

- **Files macOS keeps for itself.** Quick Look never hands some types to third-party
  extensions. On macOS 26.6, `.txt` files always get the system's text preview, and `.ts` and
  `.mts` are typed as MPEG-2 video, so they get the video preview (the
  [Syntax Highlight](https://github.com/sbarex/SourceCodeSyntaxHighlight) project documents the
  same for `.ts`, `.mts` and `.html`). MD Buddy leaves `.html`, `.csv`, `.svg`, `.plist` and
  `.xml` to the system's own previewers. Files with no extension (`README`, `LICENSE`) are plain text as far
  as macOS is concerned, so they get the system's text preview.
- **Remote images and media.** Images, video and audio loaded from `https://…` are fetched
  when the preview opens, so the server they come from sees a request. One that cannot be
  loaded (no connection, a dead link, a response that is not an image, an image over 16 MB)
  shows as a labelled placeholder with its alt text.
- **Diagrams.** Mermaid blocks appear as written, not drawn.
- **Math coverage.** Math is typeset by KaTeX, which supports most but not all of the LaTeX
  that MathJax (used by Jupyter and GitHub) does. A formula KaTeX cannot parse is shown as its
  source, in red. In `.md` files a `\begin{…}` block needs `$$` around it, as on GitHub; in
  notebooks it does not.
- **Notebooks are static.** Nothing runs. Interactive outputs (Plotly, Bokeh, widgets) show
  their static image or text version when the notebook saved one, and otherwise a note that
  the output cannot be shown. Cells marked hidden or collapsed are shown. Notebooks over 50 MB
  are not previewed, and a file that is not valid notebook JSON (for example one with
  unresolved merge conflict markers) is shown as highlighted JSON.
- **Scripts never run.** Raw `<script>`, `<iframe>` and `<style>` tags are neutralised (GitHub
  does the same), inline event handlers such as `onerror=` are blocked by the page's Content
  Security Policy, and `javascript:` links do nothing.
- **Large files.** Files over 8 MB are cut to their first 8 MB with a notice. Code over 1 MB is
  shown without highlighting, because highlight.js would make the preview slow to appear.

## How it works

```
Finder ── Space ──▶ Quick Look ──▶ MD Buddy Preview.appex
                                       │
                 PreviewDocument ◀─────┘  read file, decode text (UTF-8/16/32, Latin-1…)
                  ├─ Markdown ─▶ math lifted out ─▶ cmark-gfm ─▶ HTML (KaTeX typesets in the page)
                  ├─ notebook ─▶ JSON ─▶ cells: Markdown as above, code, outputs
                  ├─ code     ─▶ line-numbered <pre>, highlight.js
                  └─ text     ─▶ wrapped <pre>
                        │
                        ▼
                 one self-contained HTML page (inline CSS + JS, CSP with a nonce)
                        │
                        ▼
                 WKWebView ── mdbuddy-local:///path/… ──▶ images beside the file
```

- Parsing is native: cmark-gfm turns Markdown into HTML in C. On this Mac, the
  `mdbuddy-render` tool converts a 1.3 MB Markdown file (the showcase repeated 400 times) to a
  finished page in 0.26 s of wall-clock time, process start included (3 runs, Apple M2 Max,
  macOS 26.6).
- highlight.js (about 180 KB) is included only in pages that contain code, and KaTeX (about
  270 KB of script plus 370 KB of stylesheet with its fonts embedded) only in pages that
  contain math; plain text gets no script at all.
- Math is found in the Markdown source and set aside before cmark-gfm runs, so the
  underscores in `$a_i + b_i$` are not read as emphasis; KaTeX then typesets it in the page.
- A notebook's own markup never goes straight into the page. Rendered Markdown cells and HTML
  outputs are written escaped, and the page script inserts each into its own container (HTML
  outputs into a shadow root). An unclosed tag or a `<style>` block in one cell therefore
  cannot hide or restyle the cells after it, and scripts in a notebook never run.
- The page's base URL is the document's folder under a private
  `mdbuddy-local:` scheme, so a relative `src` resolves to the file beside the document and
  the extension reads it from disk.
- Quick Look sends a file to an extension only when the file's exact
  type identifier is listed, and many code extensions have no type on a stock Mac.
  [`scripts/gen_types.py`](scripts/gen_types.py) derives both lists from `LanguageMap`, and
  `RoutingTests` checks every extension against the installed system.

## Development

```
App/                 host app (carries the extension; declares file types)
PreviewExtension/    the Quick Look extension (QLPreviewingController + WKWebView)
Core/                Swift package: renderer, resources, mdbuddy-render CLI, tests
examples/            showcase.md, notebook.ipynb, code and text samples used by tests and screenshots
scripts/             install, uninstall, screenshots, type generation, icon, KaTeX vendoring,
                     the example notebook
```

| Command | What it does |
|-|-|
| `make test` | Run the test suite (`swift test` in `Core/`) |
| `make install` | Build, sign ad hoc, install and register |
| `make project` | Regenerate `MDBuddy.xcodeproj` from `project.yml` (needs `brew install xcodegen`) |
| `make screenshots` | Recapture `docs/screenshots/` from live Finder Quick Look panels |
| `make dist` | Zip the built app into `dist/` |
| `python3 scripts/gen_types.py` | Regenerate the declared and claimed file types after editing `LanguageMap` |
| `python3 scripts/vendor_katex.py` | Re-download the pinned KaTeX release and rebuild its two resource files |
| `python scripts/make_example_notebook.py` | Rebuild and re-run `examples/notebook.ipynb` (needs the packages in `scripts/requirements.txt`) |

The tests use real inputs throughout: they render the files in `examples/`, load pages in
WebKit to check heading anchors, alerts, highlighting, typeset math, notebook rendering, image
loading and script blocking, and
ask LaunchServices whether each known extension routes to the installed extension.
`RoutingTests` is skipped when MD Buddy isn't installed.

`mdbuddy-render` renders a file outside Quick Look, which helps when working on the styles:

```bash
swift run --package-path Core mdbuddy-render examples/showcase.md > /tmp/page.html
swift run --package-path Core mdbuddy-render examples/showcase.md --png /tmp/page.png --full --appearance light
swift run --package-path Core mdbuddy-render examples/showcase.md --eval 'document.title'
```

The screenshot script drives Finder with AppleScript, so the terminal running it needs
**Screen Recording** and **Accessibility** permission (System Settings › Privacy & Security).

### Troubleshooting

```bash
pluginkit -m -v -i org.contextlab.mdbuddy.preview   # is the extension registered? "+" means enabled
qlmanage -r && qlmanage -r cache                      # reset Quick Look
qlmanage -p examples/showcase.md                      # preview a file from the terminal
```

If another Markdown Quick Look app is installed, macOS may keep using it; remove it or switch
it off in the Quick Look extensions pane.

## License

MIT, see [LICENSE](LICENSE). MD Buddy bundles cmark-gfm (BSD-2-Clause) and highlight.js
(BSD-3-Clause); their notices are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
