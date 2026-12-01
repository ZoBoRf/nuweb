#!/bin/sh
# Render the man page with groff.
# On Windows run it in WSL (apt install groff) or MSYS2 (pacman -S groff).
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
# Reproducible PDF: use the date of the .TH line instead of the current
# time, so nuweb.1.pdf only changes when the man page does.
d=$(sed -n 's/^\.TH [^ ]* [^ ]* "\([0-9-]*\)".*/\1/p' nuweb.1)
[ -n "$d" ] && SOURCE_DATE_EPOCH=$(date -u -d "$d" +%s) && export SOURCE_DATE_EPOCH
groff -man -ww -Tpdf nuweb.1 > nuweb.1.pdf
groff -man -ww -Tascii nuweb.1 > nuweb.1.ansi
echo "go.sh: nuweb.1.pdf and nuweb.1.ansi updated"
