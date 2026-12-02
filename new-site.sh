#!/bin/sh
# ./new-site.sh <client-slug>   ->   sites/<client-slug>/site.conf (+ images/), ready to fill in from the intake.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
slug=${1:?usage: ./new-site.sh <client-slug>   (letters, numbers, dashes)}
case "$slug" in *[!a-z0-9-]*|"") echo "the slug is lowercase letters, numbers and dashes" >&2; exit 1;; esac
dir="$here/sites/$slug"
[ -e "$dir" ] && { echo "$dir already exists" >&2; exit 1; }
mkdir -p "$dir/images"
cp "$here/template/site.conf" "$dir/site.conf"
echo "made $dir/site.conf: fill it in, then ./build.sh sites/$slug"
