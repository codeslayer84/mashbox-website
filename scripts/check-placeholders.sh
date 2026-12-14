#!/bin/bash
# Lists every place where the two placeholders still stand, checks that each page uses them the same way, and
# prints the command that replaces them in one go. Changes nothing.
#
#   scripts/check-placeholders.sh            list and check; exit 1 only if something is inconsistent
#   scripts/check-placeholders.sh --final    the same, and exit 1 while any placeholder is left (use before publishing)
#
# BASE-URL        the site's address, no trailing slash (https://OWNER.github.io/REPOSITORY); replaced 2026-12-04
# CONTACT-ADDRESS the e-mail address for the contact form and questions (replaced 2026-12-04; the placeholder is kept for the record)
#
# The documentation (README.md, GLOSSARY.md) and this script are left out of the lists: they talk about the
# placeholders and are not meant to be replaced. Works with the macOS bash 3.2 and BSD grep/sed.

cd "$(dirname "$0")/.." || exit 2
FINAL=0; [ "$1" = "--final" ] && FINAL=1
PAGES="index.html how-it-works.html privacy.html about.html access.html roadmap.html"
problems=0
fail() { echo "  PROBLEM: $1"; problems=$((problems + 1)); }

scan() { # $1 = placeholder; prints file:line: text for every occurrence outside the documentation
  grep -rnI --exclude-dir=.git --exclude-dir=scripts --exclude=README.md --exclude=GLOSSARY.md -- "$1" . \
    | sed 's|^\./||' | cut -c1-170
}

count_in() { # $1 = placeholder, $2 = file
  grep -c -- "$1" "$2" 2>/dev/null
}

for ph in BASE-URL CONTACT-ADDRESS; do
  echo "== $ph =="
  hits=$(scan "$ph")
  if [ -z "$hits" ]; then echo "  (none left)"; else echo "$hits" | sed 's/^/  /'; fi
  echo "  files: $(echo "$hits" | grep -c . | tr -d ' ') line(s) in $(echo "$hits" | cut -d: -f1 | sort -u | grep -c . | tr -d ' ') file(s)"
  echo
done

echo "== Is each placeholder used the way the pages expect? =="
# BASE-URL: canonical, og:url and og:image on each page (3 lines), one <loc> line per page in the sitemap, 5 links in 404.html.
# These counts hold both before the replacement (the literal placeholder) and after it (the base address), because
# they are counted by the tag that carries the address, not by the placeholder text.
for p in $PAGES; do
  c=$(grep -c '<link rel="canonical" href="[^"]*">' "$p"); [ "$c" = 1 ] || fail "$p: $c canonical link(s), expected 1"
  u=$(grep -c '<meta property="og:url" content="[^"]*">' "$p"); [ "$u" = 1 ] || fail "$p: $u og:url tag(s), expected 1"
  i=$(grep -c '<meta property="og:image" content="[^"]*">' "$p"); [ "$i" = 1 ] || fail "$p: $i og:image tag(s), expected 1"
  canon=$(sed -n 's|.*<link rel="canonical" href="\([^"]*\)">.*|\1|p' "$p")
  ogurl=$(sed -n 's|.*<meta property="og:url" content="\([^"]*\)">.*|\1|p' "$p")
  ogimg=$(sed -n 's|.*<meta property="og:image" content="\([^"]*\)">.*|\1|p' "$p")
  [ "$canon" = "$ogurl" ] || fail "$p: canonical ($canon) and og:url ($ogurl) differ"
  base=${ogimg%/assets/img/og.jpg}
  [ "$ogimg" != "$base" ] || fail "$p: og:image ($ogimg) does not end in /assets/img/og.jpg"
  case "$canon" in "$base"/*) ;; *) fail "$p: canonical ($canon) does not start with the og:image's base ($base)";; esac
  [ -n "$base" ] && bases="$bases
$base"
  echo "  $p: canonical $canon, og:image $ogimg"
done
nb=$(echo "$bases" | grep -c . | tr -d ' '); uniq_bases=$(echo "$bases" | grep . | sort -u | grep -c . | tr -d ' ')
[ "$uniq_bases" = 1 ] || fail "the pages use $uniq_bases different base addresses"
base=$(echo "$bases" | grep . | sort -u | head -1)

npages=$(echo $PAGES | wc -w | tr -d ' ')
locs=$(grep -c '<loc>' sitemap.xml); [ "$locs" = "$npages" ] || fail "sitemap.xml has $locs <loc> lines, expected $npages"
for p in $PAGES; do
  want=$(sed -n 's|.*<link rel="canonical" href="\([^"]*\)">.*|\1|p' "$p")
  grep -q "<loc>$want</loc>" sitemap.xml || fail "sitemap.xml has no <loc> equal to $p's canonical ($want)"
done
echo "  sitemap.xml: $locs <loc> lines, each equal to a page's canonical link"

n404=$(grep -c "\(href\|src\)=\"$base/" 404.html)
[ "$n404" = 5 ] || fail "404.html has $n404 link(s) built on the base address, expected 5 (icon, stylesheet, script, image, front page)"
rel404=$(grep -c '\(href\|src\)="\(assets/\|index.html\)' 404.html)
[ "$rel404" = 0 ] || fail "404.html still has $rel404 relative link(s)"
echo "  404.html: $n404 absolute link(s), no relative ones"

# CONTACT-ADDRESS: the apply-mail link (href and text) on index and about, and the question link on privacy, access and roadmap.
addr=""
for p in index.html about.html privacy.html access.html roadmap.html; do
  m=$(sed -n 's|.*href="mailto:\([^"]*\)".*|\1|p' "$p" | sort -u)
  t=$(grep -c "mailto:" "$p")
  [ "$(echo "$m" | grep -c .)" = 1 ] || fail "$p: mail links point at different addresses: $(echo "$m" | tr '\n' ' ')"
  addr="$addr
$m"
  echo "  $p: mailto $m"
done
[ "$(echo "$addr" | grep . | sort -u | grep -c .)" = 1 ] || fail "the pages use different contact addresses"
grep -q 'id="apply-mail"' index.html && grep -q 'id="apply-mail"' about.html || fail "index.html and about.html must each have the link with id apply-mail (assets/apply.js reads the address from it)"

echo
echo "== The same links in every page's header and footer? =="
for p in $PAGES; do
  for target in how-it-works.html privacy.html about.html roadmap.html access.html 'index.html#apply'; do
    n=$(grep -c "href=\"$target\"" "$p")
    [ "$n" -ge 2 ] || fail "$p: $n link(s) to $target, expected one in the header and one in the footer"
  done
done
echo "  checked $npages pages"

echo
echo "== One ?v= value on every stylesheet and script? =="
vs=$(grep -ho '?v=[0-9A-Za-z]*' *.html | sort | uniq -c)
echo "$vs" | sed 's/^/  /'
[ "$(echo "$vs" | grep -c .)" = 1 ] || fail "more than one ?v= value in use"

echo
left=$( (scan BASE-URL; scan CONTACT-ADDRESS) | grep -c . | tr -d ' ')
if [ "$left" != 0 ]; then
  echo "To replace them in one go (macOS sed; fill in the two values first, then run the checks again):"
  echo "  grep -rlI --exclude-dir=.git --exclude-dir=scripts --exclude=README.md --exclude=GLOSSARY.md BASE-URL . | xargs sed -i '' 's|BASE-URL|https://OWNER.github.io/REPOSITORY|g'"
  echo "  grep -rlI --exclude-dir=.git --exclude-dir=scripts --exclude=README.md --exclude=GLOSSARY.md CONTACT-ADDRESS . | xargs sed -i '' 's|CONTACT-ADDRESS|someone@example.org|g'"
  echo "(The front page's canonical must end in a single slash after the replacement: $base/ )"
fi
if [ "$problems" != 0 ]; then echo "$problems problem(s) found."; exit 1; fi
echo "Consistent: every page uses the placeholders in the same places."
if [ "$FINAL" = 1 ] && [ "$left" != 0 ]; then echo "--final: $left placeholder line(s) left."; exit 1; fi
exit 0
