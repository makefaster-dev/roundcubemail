#!/bin/sh

# Generate precompressed (.gz and .br) siblings for compressible static assets,
# so public_html/static.php can serve them with Content-Encoding instead of
# sending identity responses. Run it after the CSS/JS assets are built.
#
# A sibling is only kept when it is actually smaller than the original file.

PWD_PATH=$(dirname "$0")/..

cd "$PWD_PATH" || exit 1

find skins plugins program/js program/resources installer public_html \
    -type f \( -name '*.css' -o -name '*.js' -o -name '*.svg' -o -name '*.ico' -o -name '*.json' -o -name '*.html' \) \
    2>/dev/null | while read -r file; do
    gzip -9 -c "$file" > "$file.gz.tmp" && mv "$file.gz.tmp" "$file.gz"
    if [ ! -s "$file.gz" ] || [ "$(wc -c < "$file.gz")" -ge "$(wc -c < "$file")" ]; then
        rm -f "$file.gz"
    fi

    if command -v brotli > /dev/null 2>&1; then
        brotli -f -q 11 -o "$file.br" "$file" 2>/dev/null
        if [ ! -s "$file.br" ] || [ "$(wc -c < "$file.br")" -ge "$(wc -c < "$file")" ]; then
            rm -f "$file.br"
        fi
    fi
done

echo "Done."
