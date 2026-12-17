#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s IMAGE\n' "$0" >&2
    exit 2
fi

image=$1

run_nkf() {
    "${DOCKER:-docker}" run --rm --network none --read-only --cap-drop ALL \
        --security-opt no-new-privileges -i "$image" "$@"
}

default_version=$(run_nkf)
explicit_version=$(run_nkf --version)
case $default_version in
    'Network Kanji Filter Version '*) ;;
    *) printf 'Unexpected default version output: %s\n' "$default_version" >&2; exit 1 ;;
esac
if [ "$default_version" != "$explicit_version" ]; then
    printf '%s\n' 'Default command and --version disagree.' >&2
    exit 1
fi
printf '%s\n' "$explicit_version"

# Append a marker so command substitution preserves the converted newline.
expected=$(printf '\346\227\245\346\234\254\350\252\236\n.')
actual=$(printf '\223\372\226\173\214\352\n' | run_nkf -Sw && printf '.')
if [ "$actual" != "$expected" ]; then
    printf '%s\n' 'Shift_JIS to UTF-8 conversion did not match the expected bytes.' >&2
    exit 1
fi
printf '%s\n' 'Shift_JIS to UTF-8 conversion passed.'
