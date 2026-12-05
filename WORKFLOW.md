# Workflow: editing and publishing peterkinget.github.io

## Layout

```
~/GitHub/peterkinget-website/     (plain folder, not in git; start Claude here)
├── CLAUDE.md -> edit/AGENTS.md
├── bin/hugo     pinned Hugo 0.143.1 (not in git; see "New Mac" below)
├── edit/        repo hugo-website: the source (this repo)
└── publish/     repo peterkinget.github.io: the built site; pushing it = live
```

| Site | URL | Served from |
|---|---|---|
| Live | https://peterkinget.github.io/ | `publish/`, branch `main` |
| Test | https://peterkinget.github.io/hugo-website/ | `edit/docs/`, branch `main` |

Both repos live outside iCloud; GitHub keeps the Macs in sync.

## Every work session

```
cd ~/GitHub/peterkinget-website
git -C edit pull ; git -C publish pull
```

## Edit and preview

Edit under `edit/content/` (pages, posts) and `edit/static/` (images, PDFs).
Preview locally, with drafts:

```
cd ~/GitHub/peterkinget-website/edit
../bin/hugo server -M -D       # open http://localhost:1313/hugo-website/ ; Ctrl-C to stop
```

Always keep `-M` (render to memory): without it the server writes its
localhost version into `docs/`, the test site. If that happens, `./publish.sh`
rebuilds `docs/` correctly.

File and folder names are case-sensitive on GitHub but not on the Mac:
`Photo.JPG` and `photo.jpg` are the same file locally, different online.

## Publish

1. Build, check and stage both sites (nothing is committed or pushed):
   ```
   ./publish.sh
   ```
   It stops if it finds new broken links or files over 100 MB.
   Known issues are listed in `scripts/known_issues.txt` and `todo.md`.

2. Save the source and update the test site:
   ```
   git add -A
   git commit -m "short description"
   git push
   ```
   After a minute or two, check the test site:
   ```
   ./check_live.sh test
   ```
   and look at https://peterkinget.github.io/hugo-website/ in the browser.

3. Go live:
   ```
   git -C ../publish add -A
   git -C ../publish commit -m "short description"
   git -C ../publish push
   ```
   Wait for the deployment, then check:
   ```
   gh run list --repo peterkinget/peterkinget.github.io --limit 1
   ./check_live.sh
   ```

## Roll back the live site

```
cd ~/GitHub/peterkinget-website/publish
git log --oneline -5           # find the bad commit
git revert <commit>            # creates a commit that undoes it
git push
```

## Copyright year

The footer shows `params.copyrightYears` from `config.yml` (e.g. "2022–2026").
Update the end year when content changes in a new year.

## New Mac

```
mkdir -p ~/GitHub/peterkinget-website && cd ~/GitHub/peterkinget-website
git clone git@github.com:peterkinget/hugo-website.git edit
git clone git@github.com:peterkinget/peterkinget.github.io.git publish
ln -s edit/AGENTS.md CLAUDE.md

# Pinned Hugo 0.143.1 (current Hugo cannot build this theme yet)
mkdir -p bin /tmp/hugo-dl && cd /tmp/hugo-dl
gh release download v0.143.1 --repo gohugoio/hugo \
  --pattern 'hugo_0.143.1_darwin-universal.tar.gz' --pattern 'hugo_0.143.1_checksums.txt'
grep 'hugo_0.143.1_darwin-universal.tar.gz' hugo_0.143.1_checksums.txt | shasum -a 256 -c -
tar -xzf hugo_0.143.1_darwin-universal.tar.gz -C ~/GitHub/peterkinget-website/bin hugo
~/GitHub/peterkinget-website/bin/hugo version

# Link to the reference material in iCloud (see todo.md)
cd ~/GitHub/peterkinget-website/edit
ln -s "$HOME/Library/Mobile Documents/com~apple~CloudDocs/BOX/Websites/website_todo" todo
```

Needs an ssh key registered with GitHub (`ssh -T git@github.com`) and `gh`.
