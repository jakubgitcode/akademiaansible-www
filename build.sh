#!/usr/bin/env bash
# Builds a static copy of www.akademiaansible.pl (WordPress on Zenbox) into ./docs (served by GitHub Pages)
# Usage: ./build.sh            (needs the old site to still be online)
set -euo pipefail
cd "$(dirname "$0")"

HOST=www.akademiaansible.pl   # host the old WordPress answered on
CANON=akademiaansible.pl      # public address of the static site (no www)
SITE=https://$HOST
PAGES=(/ /oferta/ /o-mnie/ /polecane/)

rm -rf mirror docs
mkdir -p mirror
printf "$SITE%s\n" "${PAGES[@]}" > mirror/urls.txt

# 1. Mirror pages + assets (CSS, JS, images, fonts referenced from CSS)
(cd mirror && wget --mirror --page-requisites --adjust-extension --convert-links \
  --no-parent -e robots=off --restrict-file-names=windows \
  --domains=$HOST,akademiaansible.pl --wait=0.2 \
  --reject-regex '(wp-json|xmlrpc|feed|wp-login|\?p=|/comments/)' \
  -i urls.txt -o wget.log) || true   # wget exits 8 on any 404; checked below

cp -r "mirror/$HOST" docs
cd docs

# 2. Uploads still referenced by absolute URL (logo, favicon, JS-loaded images)
grep -rhoE "wp-content(\\\\?/)uploads(\\\\?/)[^\"' )<>,]+" --include=*.html --include=*.css . \
  | sed 's#\\/#/#g; s#[?&].*##' | sort -u | while read -r f; do
    [ -f "$f" ] || { mkdir -p "$(dirname "$f")"; wget -q -O "$f" "$SITE/$f" || { rm -f "$f"; echo "WARN: cannot fetch $f (404 on the live site too?)"; }; }
  done

# 3. Rewrite links and strip WordPress-only head tags
for f in $(find . -name '*.html'); do
  page=${f#./}; page=/${page%index.html}
  perl -0pi -e '
    s#(?:https?:)?(\\?/)\1(www\.)?akademiaansible\.pl\1#$1#g;           # absolute and //host -> root-relative
    s#<link rel=["\x27](alternate|https://api\.w\.org/|EditURI|wlwmanifest|shortlink|pingback)["\x27][^>]*/?>\s*##g;
    s#<link rel="canonical" href="[^"]*"#<link rel="canonical" href="https://'"$CANON$page"'"#;
    s#<script[^>]*>\s*window\._wpemojiSettings.*?</script>\s*##s;        # emoji loader (calls wp-includes)
  ' "$f"
done

# 4. GitHub Pages / Cloudflare Pages extras
echo "$CANON" > CNAME
touch .nojekyll

echo "== left-over absolute links:"; grep -rlE 'akademiaansible\.pl/(wp-|xmlrpc|feed)' --include=*.html . || echo none
echo "== files: $(find . -type f | wc -l), size: $(du -sh . | cut -f1)"
