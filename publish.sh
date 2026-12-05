#!/bin/zsh
# Build the website and stage it for publishing. Never commits or pushes.
#
#   1. builds the real site (https://peterkinget.github.io/) and checks it
#   2. copies it into ../publish (the peterkinget.github.io repo)
#   3. builds the test site (https://peterkinget.github.io/hugo-website/) into docs/
#   4. shows what changed
#
# Then, see WORKFLOW.md: commit+push edit/ (updates the test site), check it,
# commit+push ../publish (goes live), run ./check_live.sh.
set -euo pipefail

EDIT=${0:A:h}
ROOT=${EDIT:h}
HUGO=$ROOT/bin/hugo
PUBLISH=$ROOT/publish
LIVE_URL=https://peterkinget.github.io/
TEST_URL=https://peterkinget.github.io/hugo-website/

# Dates show as EDT/EST like earlier builds, whatever this Mac's time zone
export TZ=America/New_York

[[ -x $HUGO ]] || { print "Missing $HUGO (pinned Hugo 0.143.1, see WORKFLOW.md)"; exit 1; }
[[ -d $PUBLISH/.git ]] || { print "Missing $PUBLISH (clone of peterkinget.github.io)"; exit 1; }
cd $EDIT

TMP=$(mktemp -d)
trap '/bin/rm -rf $TMP' EXIT

print "== 1. Building the real site"
$HUGO build --quiet --baseURL $LIVE_URL --destination $TMP/site
python3 scripts/check_build.py $TMP/site $LIVE_URL scripts/known_issues.txt || {
  print "\nNew problems found (listed above). Nothing was copied."; exit 1; }

print "\n== 2. Copying into ../publish"
# Keep publish's git data and repo settings; remove pages that no longer exist
rsync -a --delete --exclude .git --exclude .gitattributes --exclude .nojekyll \
  $TMP/site/ $PUBLISH/
# Tell GitHub Pages to serve files as-is (no Jekyll processing)
touch $PUBLISH/.nojekyll

print "\n== 3. Building the test site into docs/"
$HUGO build --quiet --baseURL $TEST_URL --destination docs --cleanDestinationDir

print "\n== 4. What changed"
print -r -- "-- ../publish (the live site):"
git -C $PUBLISH status --short | head -20
print "   $(git -C $PUBLISH status --short | wc -l | tr -d ' ') file(s) changed"
print -r -- "-- edit/ (source and test site):"
git status --short | grep -v '^.. docs/' | head -20
print "   docs/: $(git status --short --untracked-files=all docs | wc -l | tr -d ' ') file(s) changed"
print "\nNext: review, then follow WORKFLOW.md to commit and push."
