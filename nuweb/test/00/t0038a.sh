#!/bin/sh
#
# $RCSfile: t0038a.sh,v $-- Test test/00/t0038a.sh
#
#
# Test of line numbering (@dn @dN @Dn @d+n @d+N)
#
work=${TMPDIR:-/tmp}/$$
PAGER=cat
export PAGER
umask 022
here=`pwd`
if test $? -ne 0 ; then exit 2; fi
SHELL=/bin/sh
export SHELL

bin="$here/${1-.}"

pass()
{
	set +x
	cd $here
	rm -rf $work
	exit 0
}
fail()
{
	set +x
	echo "FAILED test of line numbering" 1>&2
	cd $here
	rm -rf $work
	exit 1
}
no_result()
{
	set +x
	echo "NO RESULT for test of line numbering" 1>&2
	cd $here
	rm -rf $work
	exit 2
}
trap \"no_result\" 1 2 3 15

mkdir $work
if test $? -ne 0 ; then no_result; fi
cd $work
if test $? -ne 0 ; then no_result; fi

#
# test line numbering
#

cat > test.w <<"EOF"
\documentclass{article}
\usepackage{lineno}
\begin{document}
@o test.c
@{@<Restart@>
@<Continue@>
@<Big@>
@<+ Global@>
@<Mixed@>
@}
@dn Restart
@{r1
r2
@}
@dN Continue
@{c1
c2
@}
@Dn Big
@{b1
@}
@s
@d+n Global
@{g1
@}
@d+N Global
@{g2
@}
@S
@dn Mixed
@{m1
@}
@d Mixed
@{m2
@}
\end{document}
EOF

cat > test.expected.c <<"EOF"
r1
r2

c1
c2

b1

g1
g2

m1
m2

EOF

# Line numbering commands in the order of the scraps:
# Restart (@dn: reset), Continue (@dN: no reset), Big (@Dn: reset),
# Global (@d+n: reset, @d+N: no reset), Mixed (@dn: reset, @d: none).
cat > test.expected.lineno <<"EOF"
\resetlinenumber[1]
\begin{internallinenumbers}
\end{internallinenumbers}
\begin{internallinenumbers}
\end{internallinenumbers}
\resetlinenumber[1]
\begin{internallinenumbers}
\end{internallinenumbers}
\resetlinenumber[1]
\begin{internallinenumbers}
\end{internallinenumbers}
\begin{internallinenumbers}
\end{internallinenumbers}
\resetlinenumber[1]
\begin{internallinenumbers}
\end{internallinenumbers}
EOF

# [Add other files here.  Avoid any extra processing such as
# decompression until after demo has run.  If demo fails this script
# can save time by not decompressing. ]

$bin/nuweb test.w 2> test.err
if test $? -ne 0 ; then cat test.err; fail; fi

# The global fragment must be found (@d+n must keep its '+').
if grep never test.err ; then fail; fi

diff -a --context test.expected.c test.c
if test $? -ne 0 ; then fail; fi

grep -E 'resetlinenumber|internallinenumbers' test.tex > test.lineno
diff -a --context test.expected.lineno test.lineno
if test $? -ne 0 ; then fail; fi

# Line numbering must not change the output file: the same web
# without the n/N flags gives the same test.c.
mv test.c test.lineno.c
sed -e 's/^@\([dD]+\{0,1\}\)[nN] /@\1 /' test.w > test.w.new
mv test.w.new test.w
if grep -E '^@[dD]\+?[nN] ' test.w ; then no_result; fi
$bin/nuweb test.w 2> test.err
if test $? -ne 0 ; then cat test.err; fail; fi

diff -a --context test.lineno.c test.c
if test $? -ne 0 ; then fail; fi

# [Add other sub-tests that might be failed here.  If they need files
# created above to be decompressed, decompress them here ; this saves
# time if demo fails or the text-based sub-test fails.]

#
# Only definite negatives are possible.
# The functionality exercised by this test appears to work,
# no other guarantees are made.
#
pass
