# Screenshots

The main README still shows screenshots from the original myTermux project.
Put your own here, then point the README's Screenshots section at them.

## What to capture

Save each one in this folder with the file name shown.

| File name | What to show |
| --- | --- |
| `fetch.png` | A new Termux session with the fetch screen |
| `chtheme.png` | The `chtheme` menu |
| `chcolor.png` | `chcolor` partway through the list, showing the live preview |
| `chzsh.png` | `chzsh` with the prompt preview pane |
| `fresh.png` | Fresh editing a file, with the keyboard bar visible |
| `cheditor.png` | The `cheditor` list |
| `install.png` | The installer on a phone held upright |

## How to take them

- `ss` in Termux takes a framed screenshot of the terminal (needs root: `airier root on`).
- Without root: press power and volume down together, then run `ss last` to frame it.
- Either way it's saved in your Screenshots folder (`shots` goes there). Copy it to this folder.

## Add them to the README

Replace an image line in the main README, for example:

```markdown
![fetch](docs/screenshots/fetch.png)
```

Then commit and push:

```bash
git add docs/screenshots README.md
git commit -m "Add my screenshots"
git push
```
