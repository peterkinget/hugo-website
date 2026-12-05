#!/bin/zsh
# Check the live site after publishing: every page in the sitemap, and every
# stylesheet, script and image on the home page, must load.
# Usage: ./check_live.sh            (checks https://peterkinget.github.io/)
#        ./check_live.sh test       (checks the test site .../hugo-website/)
set -uo pipefail

ORIGIN=https://peterkinget.github.io
URL=$ORIGIN/
[[ ${1:-} == test ]] && URL=$ORIGIN/hugo-website/

fail=0
check() {
  local code=$(curl -s -o /dev/null -w '%{http_code}' -L "$1")
  if [[ $code != 200 ]]; then print "  $code  $1"; fail=$((fail+1)); fi
}

print "Checking $URL"
pages=(${(f)"$(curl -s ${URL}sitemap.xml | grep -o '<loc>[^<]*</loc>' | sed 's/<[^>]*>//g')"})
for p in $pages; do check $p; done

assets=(${(f)"$(curl -s $URL | grep -o -E '(href|src)="[^"]*\.(css|js|png|jpg|jpeg|svg)"' \
  | sed -E 's/^(href|src)="//; s/"$//' | grep -v favicon | grep -v apple-touch-icon \
  | sed -E "s|^/|$ORIGIN/|" | grep "^$ORIGIN/" | sort -u)"})
for a in $assets; do check $a; done

print "${#pages} pages, ${#assets} assets checked, $fail failed"
print "(favicons skipped: known issue, see todo.md)"
exit $(( fail > 0 ))
