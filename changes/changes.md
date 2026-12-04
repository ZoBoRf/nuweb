# Changes made by Roman Bartke

Changes on the `frob` branch compared to nuweb 1.64 (Simon Wright).
The branch started from 1.60; the upstream changes of 1.61 to 1.64 are
included. The version string is now **1.64-frob.3**.

## Different marker for the first and all subsequent scraps of a macro.

Macro definitions with multiple scraps are followed by "\,\rangle\equiv" on the first one and by "\,\rangle\,\mathrel+\equiv" on all subsequent ones.

![Additional Markers](images/additional-marker.png)

The same applies to output files: `$\,\equiv$` on the first scrap,
`$\,\mathrel+\equiv$` on all subsequent ones.

Note: the decision uses the scrap labels from the `.aux` file. On a first
run (before LaTeX has run) every scrap gets `$\,\equiv$`; run nuweb again
after LaTeX, as usual.

## Line numbering of fragments (`@dn`, `@dN`)

Fragment definitions can be typeset with line numbers, using the LaTeX
[`lineno`](https://ctan.org/pkg/lineno) package:

| Command | Meaning |
|---|---|
| `@dn name` / `@Dn name` | Like `@d` / `@D`, with line numbers starting at 1. |
| `@dN name` / `@DN name` | Like `@d` / `@D`, line numbers continue from the previous numbered scrap. |
| `@d+n name`, `@d+N name` | The same for global fragments (`@d+`). |

The document must load the package: `\usepackage{lineno}`.
Each numbered scrap is wrapped in an `internallinenumbers` environment;
`@dn` resets the counter with `\resetlinenumber[1]`, `@dN` does not.
Only the typeset document is affected, not the output files.
Documented in the user guide (section "The Major Commands") and the man page.

`nuweb.w` itself uses this: `@dn`/`@dN` for the code of the feature and
`@Dn` for the long scrap "Format a user index entry".

## Spacing after scraps: `\NWendSep`

The vertical space at the end of each scrap (formerly a fixed
`\vspace{4ex}`) is now the command `\NWendSep`, defined with
`\providecommand{\NWendSep}{\vspace{4ex}}` at the beginning of the `.tex`
file. To change it, redefine it in the preamble (like the other `\NW...`
macros), e.g.

```latex
\renewcommand{\NWendSep}{\vspace{2ex}}
```

## Joining lines in output files: `@\`

`@\` at the end of a scrap line joins the line with the next one in
output files: the line break (and anything between `@\` and it) is not
written. The woven scrap is unchanged, only the `@\` disappears.

This is for documents whose fragment bodies start with a line break
(`@{` followed by a new line, so a numbered scrap shows an empty line 1).
A scrap that lists such fragments one per line would put an extra empty
line before each expansion; with `@\` the fragments follow each other
directly:

```
@O prog.mud
@{@<First@>@\
@<Second@>@\
@<Third@>
@}
```

Made for *ZILCH: The Program*
(https://github.com/ZoBoRf/ZILCH-The-Program), whose tangled source must
match the original file line by line. `#line` directives (`-#`) after a
joined line are off by one. Test: `test/00/t0040a.sh`.
New in 1.64-frob.2.

## Extra identifier characters: `-C chars`

Nuweb finds the identifiers declared with `@|` wherever their spelling
occurs in a scrap and rejects a match that looks like part of a longer
token. Only letters, digits and `_` counted as identifier characters,
and `-` as an operator character. In a language like MDL or Lisp, where
`-`, `?` or `!` belong to names, a declared `PRINT` was therefore
"used" in every `PRINT-VOCAB`, `TYPE` in `TYPE?`, and so on: bogus
entries in the "Uses" lists and the identifier index.

The new command-line option `-C chars` makes the given characters
identifier characters (and no longer operator characters):

```
nuweb -C-?! prog.w
```

The value may also be the next argument (`-C -?!`). The default is
unchanged. Made for *ZILCH: The Program* (MDL). Test:
`test/00/t0041a.sh`. New in 1.64-frob.3.

## Smaller changes

- Usage message is printed by a function `show_usage()` and includes the
  version: `Nuweb Version 1.64-frob.3. A Simple Literate Programming Tool.`
- Clearer warning if setting the locale fails:
  `setlocale(LC_CTYPE,"...") failed`.
- Man page (`nuweb.1`, generated from `nuweb.w`) documents `@dn`/`@Dn`;
  `manpage/` contains rendered versions (PDF, ANSI text) made on Windows.
- Visual Studio 2019 solution in `nuweb/vs/`.
- Vim syntax files in `nuweb/vim/`.
- User guide and man page: `@O`/`@D`/`@Q` (scraps that may break across
  pages) and the global `@D+`/`@q+`/`@Q+` explained instead of
  "Likewise"; `@-` rewritten, `@*` (mark identifiers as used) documented,
  cross-references for the two meanings of `@s` and `@f`; typos fixed.
- Man page completed: fragment uses and parameters, other commands
  inside scraps, `@r`, `@v`, identifiers (`@|`, `@*`), sections
  (`@s`, `@S`, global fragments, `@+`, `@-`, `@m+`, `@u+`), common error
  messages, BUGS and SEE ALSO; proper NAME line for `whatis`; `-l` moved
  from the per-file to the command-line options (also in the usage
  message).
- Block comments (`@c`) documented (user guide and man page); `@_` is
  documented as a scrap-only command (it is ignored in the text).
- `manpage/go.sh`: renders `nuweb.1` to PDF and text with groff on Linux
  (needs `groff`; on Windows use WSL or MSYS2). It replaces the old
  Windows route (`go.cmd`, tr2latex, `troffman.sty`), which was removed.

## Fixes and portability (2026)

Patches by Horst H. von Brand (GitHub issues
[#1](https://github.com/ZoBoRf/nuweb/issues/1) and
[#2](https://github.com/ZoBoRf/nuweb/issues/2)):

- Builds with GCC ≥ 10 (`-fno-common` default): global variables are now
  declared `extern` in `global.h` and defined once.
- Unused variables and a no-op `fprintf` removed.
- `nuweb/nuweb` (the binary) added to `.gitignore`.
- Man page: missing line breaks between options, roff markup fixes,
  `-l` (listings package) documented.

Further fixes:

- Out-of-bounds read in `prev_char()` when looking back into the previous
  slab (`SLAB_SIZE - k` instead of `SLAB_SIZE + k`), reported in issue #1.
- `@d+` lost its `+` since the line numbering parser was added, so global
  fragments were defined as local ones ("never defined" / "never referenced").
- An unpaired `@_` in a scrap swallowed the `@}` ending the scrap and
  crashed nuweb (double free; also in upstream 1.60). Now it stops with
  "missing @_ after bold keyword".
- Portable `strdup` instead of MSVC's `_strdup` (mapped for MSVC only).
- Makefile: tangles with `$(NUWEB)` (default `./nuweb`; on Windows
  `make NUWEB=./nuweb.exe`) instead of a hard-coded `./nuweb.exe`.

## Upstream 1.61 to 1.64 included (2026)

Simon Wright's releases after 1.60 (SourceForge, `git.code.sf.net/p/nuweb/code`)
are ported into `nuweb/`:

- More scraps: `SCRAP` blocks hold 1024 entries instead of 256 (upstream bug #29,
  1.62).
- The Aho-Corasick identifier search indexes with `unsigned char`
  (`root[256]`), so identifiers with non-ASCII characters no longer index out
  of bounds.
- `extra_scraps` and `blockBuff` defined once (link errors with newer
  compilers, 1.61; partly done here before).
- User guide: `-x`, `-h`, `-r` documented; authors list updated.
- Makefile: `clean` also removes `.aux`, `.brf`, `.out`, `.toc`;
  `veryclean` builds on `clean`; `latex` runs between the two tangles of
  `%.tex`; `tar` puts the PDFs into the archive and strips macOS extended
  attributes.
- README: upstream's change notes for 1.61 to 1.64.

## Tests

- Test expectations updated to the output changes above
  ([#3](https://github.com/ZoBoRf/nuweb/issues/3)).
- `make check` runs with any POSIX `sh` (was bash-only) and exits non-zero
  on failures. Tests that need `latex`/`pdflatex` report "no result"
  instead of failing when LaTeX is not installed.
- New test `t0038a`: line numbering (`@dn`, `@dN`, `@Dn`, `@d+n`, `@d+N`,
  mixed flags) and that it does not change the output files.
- New test `t0039a`: bold keywords and the unpaired `@_` error.
- Result: 37 tests, 0 failed (with LaTeX).
