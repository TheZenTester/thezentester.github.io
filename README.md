# The Zen Tester

[thezentester.com](https://thezentester.com) runs Jekyll with the Chirpy theme.
Use Ruby 3.3 and run `bundle install` from the repository root. With mise, set
`ruby = "3.3"` under `[tools]` in your local `.mise.local.toml`.
Check `ruby -v` before installing gems.

## Write a post

```bash
./tools/post new "Building My Home Lab"
```

Edit `_drafts/building-my-home-lab.md`. Keep the filename and `media_subpath`
as generated. You can change the title without changing the URL.

- Pick one category for the kind of post. Use `CTFs` for challenge walkthroughs,
  `Guides` for tutorials and explainers, `Personal` for career stories, or
  `Reviews` for courses, labs and exams.
- Use [tags](https://thezentester.com/tags/) for subjects and series. For example,
  `categories: [Guides]` and `tags: [Active Directory, Kerberos]`.
  Use `Certifications` for exam experiences and reviews. Tag study tips with
  the specific exam or course instead.
- Put screenshots and GIFs in `_draft_media/building-my-home-lab/` and use
  `![Network layout](network.png)` in the post. Use `image: cover.png` for a cover.
- Leave the date out until promotion. Archives groups posts by publication year.

### Preview locally

```bash
./tools/post preview
```

Open [localhost on port 4001](http://127.0.0.1:4001/) to see all local drafts
with live reload. Stop the server with Ctrl+C. Drafts, draft images and the
preview output are ignored by Git and excluded from normal builds. Keep a
separate backup of work in progress.

### Prepare for publication

```bash
./tools/post promote building-my-home-lab
./tools/test.sh
git status --short
```

Promotion dates the post in Pacific time, moves it into `_posts/`, and moves
the **entire** image folder into `assets/img/posts/building-my-home-lab/`.
Remove unused or private images first. The post URL will be
`/posts/building-my-home-lab/`. Review the files before committing.

Use Conventional Commits such as `feat(posts): publish home lab guide`.
Pull requests run the build and internal link checks. A push to `main`
deploys through GitHub Pages. The preview and promotion commands never push.

## Code windows

Fenced blocks get window controls and line wrapping automatically. Use a language
such as `python`, `javascript` or `http` for highlighting. HTTP requests and
responses keep their line numbers and copy in full. To display a filename,
put `{: file="example.py" }` immediately below the closing fence.

For a terminal session, mark the input lines with `data-commands`. Count from 1,
including blank lines and output. The copy button copies just the marked lines.

~~~~markdown
```bash
pwd
/home/reader
date +%Y
2026
```
{: data-commands="1,3" }
~~~~

Use `powershell` for a PowerShell prompt. For a complete transcript or other
plain text, use `{: data-label="Output" }` without `data-commands`. Set
`code_windows: false` in a post's front matter to keep Chirpy's original controls.

## Site maintenance

- The [Archives](https://thezentester.com/archives/) timeline and expandable
  [Categories](https://thezentester.com/categories/) lists come from
  `_layouts/`. Legacy tag redirects live in `tags/`.
- For a preview without drafts, use `./tools/run.sh` on port 4000.
- Dependabot checks Bundler and GitHub Actions weekly. Review the dependency
  diff and build results before merging. Verify the [deployment](https://github.com/TheZenTester/thezentester.github.io/actions)
  after merging changes to the Pages workflow.

[MIT license](LICENSE) · [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy)
