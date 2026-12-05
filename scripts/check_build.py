#!/usr/bin/env python3
"""Check a built site for problems that only show up on GitHub Pages.

- Internal links/images that point to a missing file, including links that
  only work because macOS ignores upper/lower case (GitHub Pages does not).
- Files over GitHub's 100 MB limit.

Usage: check_build.py <built-site-dir> <base-url> [known-issues-file]
The optional file lists link targets (one per line, # for comments) that
are already on the to-do list; they are counted but not reported.
Exits 1 if any other problem is found.
"""
import os
import re
import sys
from html.parser import HTMLParser
from urllib.parse import unquote, urlsplit

MAX_BYTES = 100 * 1024 * 1024


class RefCollector(HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs = []

    def handle_starttag(self, tag, attrs):
        for name, value in attrs:
            if name in ("href", "src") and value:
                self.refs.append(value)


def exists_exact_case(root, rel):
    """True if rel exists under root with exactly this upper/lower case."""
    path = root
    for part in [p for p in rel.split("/") if p]:
        try:
            entries = os.listdir(path)
        except (NotADirectoryError, FileNotFoundError):
            return False
        if part not in entries:
            return False
        path = os.path.join(path, part)
    if os.path.isdir(path):
        return "index.html" in os.listdir(path)
    return True


def main():
    root, base_url = sys.argv[1], sys.argv[2]
    known = set()
    if len(sys.argv) > 3:
        with open(sys.argv[3], encoding="utf-8") as f:
            known = {ln.strip() for ln in f
                     if ln.strip() and not ln.startswith("#")}
    base = urlsplit(base_url)
    base_path = base.path if base.path.endswith("/") else base.path + "/"
    problems = []
    broken = {}  # link target -> pages that use it

    for dirpath, _, files in os.walk(root):
        for name in files:
            full = os.path.join(dirpath, name)
            if os.path.getsize(full) > MAX_BYTES:
                problems.append(f"over 100 MB: {os.path.relpath(full, root)}")
            if not name.endswith(".html"):
                continue
            page_dir = "/" + os.path.relpath(dirpath, root).replace(os.sep, "/")
            page_dir = "/" if page_dir == "/." else page_dir + "/"
            parser = RefCollector()
            with open(full, encoding="utf-8", errors="replace") as f:
                parser.feed(f.read())
            for ref in parser.refs:
                url = urlsplit(ref)
                if url.scheme in ("mailto", "tel", "javascript", "data"):
                    continue
                if url.netloc and url.netloc != base.netloc:
                    continue  # external site
                path = unquote(url.path)
                if not path:
                    continue  # same-page anchor
                if not path.startswith("/"):
                    path = os.path.normpath(page_dir + path)
                if not path.startswith(base_path.rstrip("/")):
                    continue
                rel = path[len(base_path):] if path.startswith(base_path) else ""
                if not exists_exact_case(root, rel):
                    broken.setdefault(ref, set()).add(
                        os.path.relpath(full, root))

    n_known = 0
    for target, pages in sorted(broken.items()):
        if target in known:
            n_known += 1
            continue
        where = next(iter(pages)) if len(pages) == 1 else f"{len(pages)} pages"
        problems.append(f"broken link: {target}  (in {where})")
    for p in problems:
        print("  " + p)
    print(f"check_build: {len(problems)} new problem(s), "
          f"{n_known} known (see todo.md)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
