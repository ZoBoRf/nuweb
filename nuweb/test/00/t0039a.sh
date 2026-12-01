#!/bin/sh
#
# $RCSfile: t0039a.sh,v $-- Test test/00/t0039a.sh
#
#
# Test of bold keywords (@_)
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
	echo "FAILED test of bold keywords" 1>&2
	cd $here
	rm -rf $work
	exit 1
}
no_result()
{
	set +x
	echo "NO RESULT for test of bold keywords" 1>&2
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
# test bold keywords
#

cat > test.w <<"EOF"
\documentclass{article}
\begin{document}
@o test.c
@{if @_while@_ x
@}
\end{document}
EOF

cat > test.expected.c <<"EOF"
if while x
EOF

$bin/nuweb test.w
if test $? -ne 0 ; then fail; fi

diff -a --context test.expected.c test.c
if test $? -ne 0 ; then fail; fi

grep -F '\hbox{\sffamily\bfseries while}' test.tex > /dev/null
if test $? -ne 0 ; then fail; fi

# An unpaired @_ must give an error message, not a crash (it used to
# swallow the @} ending the scrap).
cat > test.w <<"EOF"
\documentclass{article}
\begin{document}
@o test.c
@{if @_while x
@}
\end{document}
EOF

$bin/nuweb test.w 2> test.err
r=$?
# nuweb's errors exit with 255 (exit(-1)); 129..254 means killed by a signal.
if test $r -eq 0 -o \( $r -gt 128 -a $r -lt 255 \) ; then cat test.err; fail; fi
grep 'missing @_ after bold keyword' test.err > /dev/null
if test $? -ne 0 ; then cat test.err; fail; fi

#
# Only definite negatives are possible.
# The functionality exercised by this test appears to work,
# no other guarantees are made.
#
pass
