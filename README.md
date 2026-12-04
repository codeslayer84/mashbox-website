# Mashbox website

The public website about Mashbox, in English only. Plain HTML and CSS, no build step, meant for GitHub Pages from
the root of `main`. The pages sit at the root (no `en/` or `da/` folders). It holds no Mashbox source code: the
app's repository is private and stays so. The plan is codeslayer84/mashbox#7. On 2026-12-04 Jacob decided to
publish the site and the installers without waiting for AAU TTO (codeslayer84/mashbox#5); the source code stays
private and unlicensed.

To look at it locally, run `python3 -m http.server 8741` in this folder and open `http://127.0.0.1:8741/` (check
first that the port is free). Opening `index.html` from the file system also works; all links are relative except
those of `404.html`, which asks the real address for its styling, so it looks unstyled until the site is live.

## Pages

`index.html` (front page, with a Download section and the contact form), `download.html` (what to expect, the
unsigned-build steps, ffmpeg, the terms, the one link to GitHub), `how-it-works.html`, `privacy.html`, `about.html`
and `404.html`. `sitemap.xml` lists the first five.

## Publishing day (all of it is Jacob's; none of it has been done)

1. **Have the release ready first, or at the same time.** The site's download link goes to
   `https://github.com/codeslayer84/Mashbox-releases/releases/latest`, a GitHub release in the existing public
   repository `codeslayer84/Mashbox-releases`. The link is useful only once a release exists there. The file names are
   not final, so no page names them. Each download must contain `TERMS.txt`, and that file must be finished first
   (the draft heading removed and the bracketed items filled in): the site says "terms of use included in the
   download" and describes them as a personal permission for non-commercial research and teaching, and both must be
   true of the file that ships. A ready-to-paste README for the releases repository is in
   `~/Mashbox-website-notes/releases-README.md`, outside this folder on purpose.
2. **Create the repository** `codeslayer84/mashbox-website` on GitHub, public (Pages on a free account needs a public
   repository). The site's addresses are built on `https://codeslayer84.github.io/mashbox-website`; if the name
   changes, replace that address in all files (commands under "Replacing the values later").
3. **Check what will go up:** `scripts/check-placeholders.sh --final` must pass and `git status` should show only the
   site. Working notes are in `~/Mashbox-website-notes/`, not here. Everything in this folder is served, including
   this README and `GLOSSARY.md`.
4. **Commit and push** to `main` (this folder has `git init` done, nothing committed and no remote).
5. **Enable Pages:** repository Settings, Pages, "Deploy from a branch", branch `main`, folder `/ (root)`. The first
   build takes a minute or two. `.nojekyll` is already in the root.
6. **Check the real address:** open `https://codeslayer84.github.io/mashbox-website/` and click through the five
   pages; open `https://codeslayer84.github.io/mashbox-website/no-such-page` and see that the 404 page is styled and
   its button leads to the front page; click the Download link on `download.html` and see that it reaches the release;
   try a narrow window and the light and dark button.
7. **Optional:** submit `https://codeslayer84.github.io/mashbox-website/sitemap.xml` in Google Search Console. A
   `robots.txt` cannot be served from the host root of a project site, so this is the only way to announce it.
8. **Afterwards:** link the site from the releases README and the app's README if wanted, and update
   codeslayer84/mashbox#7.

**Where the download link points:** only `download.html` links to GitHub (`…/Mashbox-releases/releases/latest`); the
front page, the header and the other pages lead to `download.html` first, so a visitor reads the unsigned-build,
ffmpeg and terms notes before reaching the files. To change the target, search for `Mashbox-releases`.

## The two values that were placeholders (replaced 2026-12-04)

`BASE-URL` stood for the site's address and `CONTACT-ADDRESS` for the e-mail address. They are now
`https://codeslayer84.github.io/mashbox-website` and `jdavidsen@ikk.aau.dk`. **That address is public**: it is written
in the pages (link text and `mailto:`), so anyone, and any harvesting program, can read it.

```
scripts/check-placeholders.sh            # lists every place the values are used, checks the pages use them alike
scripts/check-placeholders.sh --final    # the same, and fails while a placeholder (BASE-URL, CONTACT-ADDRESS) is left
```

The script changes nothing. It checks that each page's canonical link equals its `og:url`, that `og:image` ends in
`/assets/img/og.jpg` on the same base, that `sitemap.xml` lists exactly the five canonical addresses, that `404.html`
has no relative links, that all pages use one contact address, and that only one `?v=` value is in use.

### Replacing the values later

```
grep -rlI --exclude-dir=.git --exclude-dir=scripts --exclude=README.md --exclude=GLOSSARY.md 'https://codeslayer84.github.io/mashbox-website' . | xargs sed -i '' 's|https://codeslayer84.github.io/mashbox-website|NEW-BASE|g'
grep -rlI --exclude-dir=.git --exclude-dir=scripts --exclude=README.md --exclude=GLOSSARY.md 'jdavidsen@ikk.aau.dk' . | xargs sed -i '' 's|jdavidsen@ikk.aau.dk|NEW-ADDRESS|g'
```

`404.html` has absolute links on purpose: GitHub Pages serves it at any missing address however deep, where a
relative link would miss and the page would lose its styling. `assets/apply.js` reads the contact address from the
link with `id="apply-mail"`, so it is written once on each page that has the form (index and about).

## Conventions

- `assets/site.css`: the app's own palette (near-black panel `#14161D`, violet accent from `#6c5ce7`, amber for
  "keep original"; see the app's `src/styles.css`). The site starts light; a button in the header switches to dark,
  remembered in the browser's localStorage under `mashbox-site-theme` (`assets/theme.js`). Source Serif 4 and
  IBM Plex Sans are served from `assets/fonts/` (SIL Open Font License, licence texts beside them), the same files
  as the Draftline site, so no visitor is sent to Google. No cookies.
- `assets/logo.svg` is the app's logo (copied from the Mashbox repository); `assets/img/icon-192.png` is a 192 px
  rendering of it (made with macOS `qlmanage -t -s 192`). `assets/img/` otherwise holds the pictures: stills from
  an invented demo clip exported by Mashbox itself, four screenshots of the editor, and `og.jpg` (1200×630, the
  preview image for links). Where each picture came from, with the commands, is in a separate note that is kept
  outside this repository, because it is for the people who maintain the site and Pages would serve it.
- `assets/img/loop-wash.mp4` is **not used by any page**. It is in the folder in case a loop is wanted; it is not a
  seamless loop (the head jumps when it repeats). Delete it if it is not wanted.
- `assets/apply.js`: the contact form writes an e-mail in the visitor's own mail program (`mailto:`). Nothing is sent
  to or stored by the site. The form is hidden until the script shows it, so without scripts the visitor sees only
  the plain "write to" link. It is for questions, problems and feedback; it no longer asks for access to anything.
- **The only link to another host is the Download link on `download.html`**, to GitHub. It is a plain link: the page
  loads nothing from GitHub. **The one request to another host is GoatCounter (Jacob's decision, 2026-12-04):** every page
  ends with the snippet that loads `gc.zgo.at/count.js` and reports to `mashbox.goatcounter.com`; the footer, `privacy.html`
  ("This website") say so. If the counter is removed, put the "no requests to other sites" sentences back. No other
  analytics, no external fonts, no badges or images from GitHub.
- Caching: GitHub Pages lets browsers keep files for 10 minutes, so every page loads `site.css` and the scripts with
  the same `?v=2026120401`. Change that value in every file (search for `?v=`; the script above lists them) whenever
  the CSS or a script changes.
- `sitemap.xml` lists the five pages without language alternates, with `lastmod` 2026-12-04. Update `lastmod` when a
  page changes.
- Accessibility: one `h1` per page and headings in order; the skip link; a visible focus ring on every control; the
  before/after slider on the keyboard (arrow keys, Shift for bigger steps, Home and End); no sideways scroll at 375 px
  (rechecked 2026-12-04). The Download pieces use only classes and colours that already existed, so the contrast
  measured on 2026-12-02 (at least 4.5:1 in light and dark, lowest 5.48:1) stands. The site has no animation or
  transition, and the stylesheet also switches them off for "reduce motion".
- `GLOSSARY.md` lists the site's wording, taken from the app's own glossary.
- **Licence wording:** "all rights reserved, terms of use included in the download". No licence file here and no
  licence field, and the site never says the source is licensed. The app's `TERMS.txt` is the document.
- Wording: say what the app does, plainly, and say only what testing verified. Voice disguise is never described as
  anonymisation, only as making a speaker harder to recognise; Mute and Bleep are the safe modes. Demo material has
  invented content and pseudonyms. No speed figures, no named graphics cards, nothing about features that are not
  built, never "supported" and never "free". Windows 11 is named (Jacob, 2026-12-04) because that is what was tried;
  no other Windows version, and Intel Macs are named only as not tried. The unsigned-build steps on the download page
  are the usual ones and the page says they have not been checked against the released files; change that sentence
  when someone has checked them.
- Files in this folder are served as they are, including `README.md` and `GLOSSARY.md` (`.nojekyll` is set). Keep
  working notes out of it.
