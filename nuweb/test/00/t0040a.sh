#!/bin/sh
#
# $RCSfile: t0040a.sh,v $-- Test test/00/t0040a.sh
#
#
# Test of line joining (@\)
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
	echo "FAILED test of line joining" 1>&2
	cd $here
	rm -rf $work
	exit 1
}
no_result()
{
	set +x
	echo "NO RESULT for test of line joining" 1>&2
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
# test line joining: fragment bodies start with a line break, so without
# @\ each invocation line would add an extra empty line
#

cat > test.w <<"EOF"
\documentclass{article}
\begin{document}
@o test.c
@{head
@<A@>@\
@<B@>@\   ignored
@<A@>
tail
@}
@d A
@{
a1
  a2
@}
@d B
@{
b1
@}
\end{document}
EOF

cat > test.expected.c <<"EOF"
head

a1
  a2

b1

a1
  a2

tail
EOF

$bin/nuweb test.w
if test $? -ne 0 ; then fail; fi

diff -a --context test.expected.c test.c
if test $? -ne 0 ; then fail; fi

# The woven scrap keeps one invocation per line: A is invoked on two
# lines and defined once.
n=`grep -c 'itshape A}' test.tex`
if test "$n" -ne 3 ; then fail; fi

#
# Only definite negatives are possible.
# The functionality exercised by this test appears to work,
# no other guarantees are made.
#
pass
