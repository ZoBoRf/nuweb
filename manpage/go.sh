#!/bin/sh
# Render the man page (Linux; replaces go.cmd and go-ansi.cmd).
#
#   nuweb.1       copy of ../nuweb/nuweb.1 (tangled from nuweb.w)
#   nuweb.1.pdf   groff -Tpdf
#   nuweb.1.ansi  plain text with overstrike bold (groff -Tascii)
#
# Needs the Debian package "groff" (groff-base alone has no PDF device).
set -e
cd "$(dirname "$0")"

if ! groff -Tpdf -man /dev/null >/dev/null 2>&1; then
  echo "go.sh: groff cannot write PDF; install it: sudo apt install groff" >&2
  exit 1
fi

cp ../nuweb/nuweb.1 nuweb.1
groff -man -ww -Tpdf nuweb.1 > nuweb.1.pdf
groff -man -ww -Tascii nuweb.1 > nuweb.1.ansi
echo "go.sh: nuweb.1.pdf and nuweb.1.ansi updated"
