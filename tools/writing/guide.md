# Writing for The Zen Tester

Run commands from the website repository in your terminal. Keep this vault local.
Only notes inside individual folders under `Drafts/` are previewed.

The **zt-03a** palette follows **Settings → Appearance → Base color scheme**.
Choose Dark, Light or Adapt to system. To return to Obsidian's own colors,
turn off **zt-03a** under **Appearance → CSS snippets**.

## 1. Start a draft

```bash
./tools/post new "Building My Home Lab"
```

Open `Drafts/building-my-home-lab/building-my-home-lab.md` in Obsidian. The
folder name sets the URL slug. Keep that folder name and one Markdown note
inside. Change the title in Properties whenever you like.

| Property | Example | How to use it |
| --- | --- | --- |
| title | Building My Home Lab | The headline on the site |
| categories | Guides | Pick one of CTFs, Guides, Personal or Reviews |
| topics | Home Lab, Networking | Add each subject as a separate list item. These become [blog tags](https://thezentester.com/tags/). |
| description | My first weekend with Proxmox | Optional summary |
| image | cover.png | Optional filename from this note's attachments folder |

Start typing in either list to see suggestions. Try `Gu` for Guides or
`Ker` for Kerberos. If nothing appears, click the property icon and check
that its type is **List**. Open **Categories and topics** at the vault root
for the full list. This reference refreshes from the site's posts whenever
you run `init`, `new`, `preview` or `promote`. It stays out of the blog.
Add new subjects directly in your draft.

The author and publication date are automatic. Reserve the Certifications
topic for exam experiences and reviews. Course tips can use the specific
course or exam name.

## 2. Write and paste

Paste a screenshot with Ctrl+V. Obsidian saves it in the note's
`attachments/` subfolder. In Live Preview, select the image once and press
**Enter** to reveal its Markdown. If needed, use **Ctrl+P → Toggle source
mode** and run it again to return to Live Preview.

Describe the image between the square brackets. Leave the path in
parentheses alone. This description becomes the alt text for readers and
supplies the exported filename. You can leave the local filename as is.
To set a display width, add a pipe and the width in pixels. The original
resolution is preserved.

```markdown
![Network layout](attachments/Pasted%20image%20123.png)
![Network layout|600](attachments/Pasted%20image%20123.png)
![[Pasted image 123.png|600]]
![External demo](https://example.org/demo.gif)
```

The converter exports the cover first, then local images in order of first
use. Repeated references share one file. With a cover and the example above,
the screenshot becomes `02-network-layout.webp`. Without alt text, the
post slug supplies the name. Local PNG, JPEG and static WebP images become
lossless WebP. Local GIFs keep their animation. External images stay external.

Use standard Markdown links for articles and other websites. Links to notes
in other vaults, embedded notes, and plugin output such as Dataview queries
do not automatically become web content.

### Callouts

Use Obsidian's **Insert callout** command, or type a block like this.

```markdown
> [!tip] Before you start
> Take a snapshot.

> [!example]- Show my notes
> This starts collapsed.
>
> > [!warning] Heads up
> > Nested callouts work too.
```

Try the example here.

> [!example]- Show my notes
> This starts collapsed.
>
> > [!warning] Heads up
> > Nested callouts work too.

Use `+` for an initially expanded, collapsible box. Leave the sign off for
a static callout. Keep a blank line between separate callouts.

### Terminals

Mark the command lines after a fenced block so the copy button skips output.
Count from 1, including blank lines.

~~~~markdown
```bash
pwd
/home/reader
date +%Y
2026
```
{: data-commands="1,3" }
~~~~

For a script, use a language such as `python` and optionally add
`{: file="example.py" }` immediately after the closing fence.

## 3. Preview and revise

```bash
./tools/post preview
```

Open [the local preview](http://127.0.0.1:4001/). It includes all your
drafts. Saving a note triggers a rebuild. If a draft disappears, check
the terminal for a missing attachment or invalid Properties entry.

Check the rendered layout, links, image labels and code blocks. Look
carefully at screenshots for sensitive text. Stripping metadata cannot
redact visible pixels. Stop preview with Ctrl+C before promotion.

## 4. Prepare and review

```bash
./tools/post promote building-my-home-lab
./tools/test.sh
git status --short
```

Promotion creates a dated Jekyll post and copies only referenced images.
Your entire original draft folder moves to `Published/`, including unused
attachments. This is a local archive on the same disk. Git ignores it.

Review the generated files before committing and pushing. Promotion does
neither. Make later corrections in the public Markdown under `_posts/`.
Changing an archived note has no effect on the published site.
