# The Zen Tester

[thezentester.com](https://thezentester.com) runs Jekyll with the Chirpy theme.
Use Ruby 3.3 and run `./tools/bundler install` from the repository root. With mise, set
`ruby = "3.3"` under `[tools]` in your local `.mise.local.toml`.
The local preview and test scripts use the project's mise environment even
when your shell hasn't activated it. Without mise they use `bundle` on PATH.

## Write in Obsidian

Run `./tools/post init` once. In Obsidian, use **Manage vaults → Open folder as vault**
and select the repository's `_writing/` directory. Open **Start here** for the
[writing guide](tools/writing/guide.md). No community plugins or sync are required.
Setup installs the vault's **zt-03a** CSS snippet once. Switch between light
and dark under **Settings → Appearance → Base color scheme**. To turn the
palette off, disable **zt-03a** under **CSS snippets**. Running setup again
preserves that choice and any edits to the local CSS.

A generated **Categories and topics**
note at the vault root supplies suggestions for both list properties. It refreshes
from `_posts/` on setup, draft creation, preview startup and promotion.

- Local image conversion uses ImageMagick's `convert`
  with WebP support. On Ubuntu the package is `imagemagick`.
- The vault uses Live Preview, relative Markdown links and the attachment
  folder `./attachments`. Paste screenshots directly into your draft. Select
  an image and press **Enter** to edit the alt text used for its export name.
- The vault, preview cache and local preview output are Git-ignored.
  Drafts and archived originals are local only. The production build reads
  the exported files without Obsidian or ImageMagick.

### From draft to publication

```bash
./tools/post new "Building My Home Lab"
# Edit the note in Obsidian, then preview and revise.
./tools/post preview
# In another terminal, review one draft or omit the slug to check all.
./tools/post check building-my-home-lab
# Stop with Ctrl+C. When ready, prepare the dated post and images.
./tools/post promote building-my-home-lab
./tools/test.sh
git status --short
```

Run `./tools/post preview` without a path. It serves all drafts at
[127.0.0.1:4001](http://127.0.0.1:4001/). Preview and promotion
share the converter under `tools/writing/`. Promotion sets the Pacific date,
writes `_posts/YYYY-MM-DD-building-my-home-lab.md` and exports the referenced
images into `assets/img/posts/building-my-home-lab/`. Check both before
committing. The original note and images stay in `_writing/Published/`.

Use Conventional Commits such as `feat(posts): publish home lab guide`.
Pull requests run the build and internal link checks. A push to `main`
deploys through GitHub Pages. The preview and promotion commands never push.

## Code windows

See the [writing guide](tools/writing/guide.md#code-blocks-at-a-glance)
for examples to copy. The outer `~~~~markdown` lines display the Markdown
itself. Omit them when writing a working code block.

Fenced blocks get window controls and line wrapping automatically. Use a language
such as `python`, `javascript` or `http` for highlighting. HTTP requests and
responses keep their line numbers and copy in full. To display a filename,
put `{: file="example.py" }` immediately below the closing fence.

For a terminal session, mark the input lines with `data-commands`. Count from 1,
including blank lines and output. The header button copies the marked
lines together. When two or more lines are marked, each has its own copy
button too. Prompts and output stay out of the clipboard.

~~~~markdown
```bash
pwd
/home/reader
date +%Y
2026
```
{: data-commands="1,3" }
~~~~

For a [pasted console transcript](tools/writing/guide.md#keep-the-console-prompt-visible)
with `>` prompts, use `text` and `{: data-console="Demo" data-commands="1,3" }`.
The header shows the console name. Copy omits each marked line's prompt.

Use `powershell` for a PowerShell prompt. For a complete transcript or other
plain text, use `{: data-label="Output" }` without `data-commands`. Set
`code_windows: false` in a post's front matter to keep Chirpy's original controls.

## Site maintenance

- Run `ruby tools/test-writing.rb` to test export and validation on temporary drafts.

- The [Archives](https://thezentester.com/archives/) timeline and expandable
  [Categories](https://thezentester.com/categories/) lists come from
  `_layouts/`. Legacy tag redirects live in `tags/`.
- For a preview without drafts, use `./tools/run.sh` on port 4000.
- Dependabot checks Bundler and GitHub Actions weekly. Review the dependency
  diff and build results before merging. Verify the [deployment](https://github.com/TheZenTester/thezentester.github.io/actions)
  after merging changes to the Pages workflow.

### External link audit

The [External link audit](https://github.com/TheZenTester/thezentester.github.io/actions/workflows/external-links.yml)
runs on the first of each month at 16:17 UTC. For an extra check, select
**Run workflow** on `main`. Open the run's **Summary** for links to the
affected posts. Findings never block deployment or change posts.

The audit checks outgoing links and media in the production post bodies and
About page. It skips code samples, known lab domains, private addresses and
nonstandard ports. Links to different sections of one page share a request.
Check 404 and 410 results first. Other errors can come from rate limits,
login requirements or bot filtering. Verify them in a browser before editing.

To ignore a known dead link, copy its destination from the summary into
[`tools/link-exceptions.yml`](tools/link-exceptions.yml) with a short reason.

```yaml
"https://example.org/old-file.zip": "Retired challenge download kept for historical context."
```

The exception skips that exact URL everywhere on the site, including links
to sections of the same page. Other paths and query strings remain separate.
The audit runs again when the list changes on `main`. Expand **Known exceptions**
in the summary to check the result. Remove an entry to return to the usual
audit rules. Known lab domains remain excluded.

To run locally from a fresh production build, use `./tools/test.sh` followed by
`./tools/bundler exec ruby tools/audit-links.rb`. Run the offline tests with
`./tools/bundler exec ruby tools/test-audit-links.rb`.

[MIT license](LICENSE) · [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy)
