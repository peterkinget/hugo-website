# To-do list (not published)

Shared list for the owner and AI agents. Hugo only publishes `content/`,
so this file is not on the website.

## Reference material

Saved web pages for future posts live in iCloud, not in git:
`~/Library/Mobile Documents/com~apple~CloudDocs/BOX/Websites/website_todo/`

`todo` in this folder is a local link to it (ignored by git). On a new Mac:

```
ln -s "$HOME/Library/Mobile Documents/com~apple~CloudDocs/BOX/Websites/website_todo" todo
```

## Content

- [ ] Update the biography (`content/biography/index.md`) for the new role:
      MTS at Prometheus Industries, Inc. (San Francisco, CA), on leave from
      Columbia. Both bio versions say "currently is the Bernard J. Lechner
      Professor" (around lines 26 and 93).
- add spectrum from Baradwaj
- add spectrum MOSbius
- add EnHants
- [ ] Posts based on the material in `todo/` (may overlap with the items above):
  - Columbia Engineering: "Technology from Columbia Engineering Powering
    Collaborative Breakthroughs" (files 2_, 3_, 4_, and the undated
    "Columbia University in the City of New York.pdf")
  - IEEE Spectrum: "LHC's New Chip Tackles Radiation Challenges"
    (check overlap with the existing CERN/LHC/ATLAS post)
  - IEEE Spectrum: "Nanoscale Chip Design Enables Future 'Internet of Things'"

## Fixes (found 2026-12-05; listed in `scripts/known_issues.txt`)

- [ ] Favicons missing on every page (`favicon.ico`, `favicon-16x16.png`,
      `favicon-32x32.png`, `apple-touch-icon.png` return 404). Add them to
      `static/`, or point `params.assets` in `config.yml` at existing images.
- [ ] `why_analog` links to `images/kinget_connecting_bits_to_life_2011.pdf`,
      which is not in the repo (404 on the live site). Add the PDF to
      `static/why_analog/images/` or remove the link.

## Housekeeping

- [x] Move out of iCloud (done 2026-12-05).
- [ ] Set up the Mac mini per `WORKFLOW.md`.
- [ ] Update the PaperMod theme so the site builds with current Hugo
      (0.171 fails: `.org` content blocked, theme templates too old).
      Until then use the pinned Hugo 0.143.1 in `../bin/hugo`.
- [ ] Later, optional: let GitHub Actions build and publish on push
      (start from the unused `dot_github/workflows/hugo.yml`).
