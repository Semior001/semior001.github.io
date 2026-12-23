# semior.dev

Personal site. The home page is the CV. Hugo builds the page, headless Chromium prints it to `cv.pdf`.

## CV content

All CV text lives in `data/cv.toml`. Edit this file to change the page and the PDF.
The layout is `layouts/index.html`, the style is `static/style.css`.

- The first `[[nav]]` entry is the brand link. The other entries are the nav items.
- `summary`, `quote`, `interests`, `note`, `bullets` and `text` accept inline markdown.
- In `[[experience]]`, `note`, `bullets` and `text` are optional. In `[[projects]]`, `url` is optional.
- `photo` is a relative path. It is also the link preview image.

`task check` looks for fixed strings from every section of the built page, in minified form.
When you rename or remove such a string, update the list in `Taskfile.yml`.

## Tasks

Tasks need [Task](https://taskfile.dev). `task serve`, `task build` and `task check` need Hugo. `task pdf` needs Docker only.
The templates use `hugo.Data`, so Hugo must be recent. The Dockerfile uses 0.173.0.

- `task serve` - run the Hugo development server on port 1313.
- `task build` - build the site to `public`.
- `task check` - build the site to a temporary directory. It fails on a Hugo warning or on missing CV content.
- `task pdf` - run the Docker build stage, then refresh `static/cv.pdf` from it.

## Build

`docker build .` builds the site, prints `cv.pdf` from the built page, and packs the result into an nginx image.

The build fails on a Hugo warning. It also fails unless the PDF has 2 pages and embeds the fonts.
It does not run the content checks of `task check`.

## PDF

- Chromium prints the PDF from `file:///site/public/index.html`.
- Keep the stylesheet, font and image URLs relative. Absolute URLs do not load from `file://`.
- Fonts are self-hosted in `static/fonts`.
- The print layout is the `@media print` block in `static/style.css`.
- Write narrow-screen rules as `@media screen and (max-width: ...)`. A4 is about 794 CSS px wide.
- Run `task pdf` after you change `data/cv.toml` or the style.
- `static/cv.pdf` is a committed copy for `task serve`. The image ships the PDF printed in the build.
