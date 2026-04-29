#!/usr/bin/env -S uv run --env-file .env -- bash
# shellcheck shell=bash

if [ ! -d "$SRC" ]; then
    echo "missing SRC: $SRC" >&2
    exit 1
fi

if [ ! -f "$KEY" ]; then
    echo "missing KEY: $KEY" >&2
    exit 1
fi

mkdir -p "$DEST"

find "$SRC" -type f \( -path "*/cur/*" -o -path "*/new/*" \) -print0 |
while IFS= read -r -d "" f; do
    rel="${f#"$SRC"/}"
    domain="${rel%%/*}"
    rest="${rel#*/}"
    user="${rest%%/*}"
    rest="${rest#*/}"
    box="Inbox"
    name="$(basename "$f")"

    case "$rest" in
        .*/*)
            box="${rest%%/cur/*}"
            box="${box%%/new/*}"
            box="${box#.}"
            box="${box//./\/}"
            box="${box//\\2e/.}"
            ;;
    esac

    outdir="$DEST/$domain/$user/$box"
    out="$outdir/$name.eml"
    mkdir -p "$outdir"

    if [ "$(head -c 7 "$f")" = "CRYPTED" ]; then
        uv run python dcrypt-decrypt.py -k "$KEY" -f "$f" |
            uv run python decompress-dovecot-lz4.py > "$out"
    elif [ "$(head -c 11 "$f")" = "Dovecot-LZ4" ]; then
        uv run python decompress-dovecot-lz4.py "$f" > "$out"
    else
        cp -p "$f" "$out"
    fi

    touch -r "$f" "$out"
    printf "%s\n" "$out"
done
