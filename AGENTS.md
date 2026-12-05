# Notes for AI agents

Peter Kinget's personal website, https://peterkinget.github.io (Hugo,
PaperMod theme). See `WORKFLOW.md` for layout and the human routine,
`todo.md` for open items.

## Layout

Start sessions in `~/GitHub/peterkinget-website/` (its `CLAUDE.md` links here).

- `edit/` — repo `hugo-website`, the source. Content in `content/`, files in
  `static/`, local template overrides in `layouts/`, theme in `themes/PaperMod/`.
  `docs/` is the test build, served at https://peterkinget.github.io/hugo-website/.
- `publish/` — repo `peterkinget.github.io`, the built live site.
- `bin/hugo` — pinned Hugo 0.143.1. Always use it (`../bin/hugo` from `edit/`).
  Current Hugo (0.171) fails on this theme; upgrading is a to-do item.

## Rules

- Plan and ask before acting; the owner wants to be careful.
- Commit locally, but ask before `git push` in `edit/`.
- **Never commit or push in `publish/`** unless the owner explicitly asks in
  that session: pushing it changes the live site.
- Build only through `./publish.sh` (it pins the base URL, time zone and
  checks). Do not run `hugo build` without `--destination`: `config.yml` has
  `publishDir: docs` with the test-site base URL.
- Preview with `../bin/hugo server -M` (render to memory). Without `-M` the
  server writes localhost URLs into `docs/`.
- File names are case-sensitive on GitHub but not on macOS. Never create a
  file whose name differs only in case from an existing one (`TODO.md` vs
  `todo.md`): on the Mac it silently overwrites.
- Owner's shell is zsh with `noclobber`, and `rm` asks for confirmation;
  use `/bin/rm` in scripts.

## Checks

- `scripts/check_build.py` (run by `publish.sh`): broken internal links,
  case mismatches, files over 100 MB. Known issues: `scripts/known_issues.txt`.
- `./check_live.sh [test]`: every sitemap page and home-page asset loads.

---

## MIGRATION OUT OF ICLOUD (remove this section when done)

Started 2026-12-05. Old iCloud folders (do not edit):
`~/BOX/Websites/GitHub/hugo-website-2025` and `.../peterkinget.github.io`.

Done: both repos cloned and compared (nothing missing; `todo/` PDFs moved to
iCloud `BOX/Websites/website_todo`); Hugo 0.143.1 pinned; rebuild identical
to live except the footer year (now fixed range 2022–2026); scripts and docs
added.

Remaining:
1. Run `./publish.sh`; expect only footer/.nojekyll/.DS_Store changes in
   `publish/` and a refilled `docs/` (its 180 files were removed by the old
   routine's `mv docs/* ...` in commit 207f7ba).
2. With the owner's OK: push `edit/`, check the test site rebuilds
   (its last Pages build has been stuck since 2025-08-05).
3. With the owner's OK: push `publish/`, run `./check_live.sh`.
4. Delete branch `updating_atlas_post` on GitHub if merged into `main`.
5. Rename both iCloud folders to `*_ARCHIVE_do_not_edit`.
6. Set up the Mac mini per `WORKFLOW.md`.
