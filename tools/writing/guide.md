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

The post title supplies the H1. Start sections with `##` and subsections
with `###` so they appear in the contents list. Leave a blank line between
paragraphs. Two spaces at the end of a line create a break within a paragraph.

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

### GIFs

#### Full-width GIF from Tenor

1. On Tenor, select **SD GIF** or **HD GIF** and let the animation load.
2. Right-click the moving image itself and choose **Copy Image Link** or
   **Copy image address**. Skip Tenor's Share and Embed buttons.
3. Look for a media address such as `media.tenor.com` or `media1.tenor.com`.
   A short link like `tenor.com/bAyDn.gif` opens a webpage even though it
   ends in `.gif`.
4. Copy the example below. Replace the URL in parentheses and describe the
   animation inside the brackets. Keep `|900` for the full article width.

```markdown
![A nod of approval|900](https://media1.tenor.com/m/J5A9wZzn3ZYAAAAd/robert-redford-jeremiah-johnson.gif)
```

Check that the GIF moves in the [site preview](http://127.0.0.1:4001/).
This approach needs no embed script. For a smaller reaction, use `|300`
or omit the width to keep the image's natural size. Chirpy scales it down
on narrow screens. Changing the display width leaves the download size
unchanged, so try the other GIF option if the file is too heavy or looks soft.

For a local animation, put the file in the draft's `attachments/` folder
and use `![Demo|900](attachments/demo.gif)`.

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

### Code blocks at a glance

**Writing a normal article?** Start with three backticks and a language.
End with three backticks on their own line. Put any setting on the very
next line, with no blank line in between.

**Showing someone how to write Markdown?** Use an outer `~~~~markdown`
and a closing `~~~~` only when you want readers to see the inner backticks
and settings as literal text. In Live Preview use the copy button on the
examples below. In Source mode skip the outer tilde lines.

| What readers should see | Language | Line immediately after the block |
| --- | --- | --- |
| Shell commands and output | `bash` or `powershell` | `{: data-commands="1,3" }` |
| Pasted console with `>` prompts | `text` | `{: data-console="Sliver" data-commands="1,3" }` |
| A named script | `python`, `bash` or another language | `{: file="example.py" }` |
| An HTTP request or response | `http` | None |
| Plain output with a custom title | `text` | `{: data-label="Output" }` |
| Source code with line numbers | `python`, `json`, `html`, etc. | None |

#### Copy commands only

Count from 1 inside the block, including blank lines. Leave out prompts.
The site adds prompts automatically. The header button copies the marked
lines together, separated by newlines. If you mark multiple lines, a copy
button beside each one lets readers copy it separately. Mark each line
of a multiline command and use the header button to copy it as a unit.

~~~~markdown
```bash
pwd
/home/reader
date +%Y
2026
```
{: data-commands="1,3" }
~~~~

Here, Copy gives you `pwd` and `date +%Y` on separate lines. For a single
PowerShell command followed by output, mark only line 1.

~~~~markdown
```powershell
Get-Location
Path
----
C:\Users\ZenTester
```
{: data-commands="1" }
~~~~

#### Keep the console prompt visible

Paste the transcript as-is. Set `data-console` to the name you want in the
window title. Mark only the input lines, counting blank lines too.

~~~~markdown
```text
[server] demo> help
Available topics
[server] demo (session) > version
Version 1.0
```
{: data-console="Demo" data-commands="1,3" }
~~~~

Copy gives you `help` and `version` on separate lines. Each marked input
keeps its own prompt on screen. Use this format when every input starts
with a prompt ending in `>` followed by a space. The first such delimiter
separates the prompt from the command. Later `>` characters stay in the
command. For output alone use `{: data-label="Console output" }`.

#### Copy the full script

~~~~markdown
```python
def greet(name):
    print(f"Hello, {name}!")

greet("ZenTester")
```
{: file="greet.py" }
~~~~

The filename just labels the code window. With no `data-commands` setting,
Copy includes the whole block. Check the site preview for the final controls.

#### HTTP and plain output

Use separate `http` blocks for the request and response. The site recognizes
a response by its opening `HTTP/` and labels the window automatically.

~~~~markdown
```http
GET /about/ HTTP/1.1
Host: thezentester.com
```

```http
HTTP/1.1 200 OK
Content-Type: text/html
```
~~~~

To give plain output a custom title, use `data-label`.

~~~~markdown
```text
Build complete.
```
{: data-label="Build output" }
~~~~

## 3. Preview and revise

`./tools/post check` checks all drafts. Use the folder name to check just one.
Run it while preview is open or before promotion.

```bash
./tools/post check building-my-home-lab
```

The numbers refer to lines in the note, including Properties. Errors flag
export problems, common GIF share links or broken code settings. Reminders
are judgment calls. The check runs locally, leaves your files alone and
doesn't fetch external links. Confirm animations and layout in your browser.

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
