#!/bin/sh
#
# $RCSfile: t0041a.sh,v $-- Test test/00/t0041a.sh
#
#
# Test of extra identifier characters (-C)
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
	echo "FAILED test of extra identifier characters" 1>&2
	cd $here
	rm -rf $work
	exit 1
}
no_result()
{
	set +x
	echo "NO RESULT for test of extra identifier characters" 1>&2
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
# test -C: a declared identifier must not be "used" inside a longer
# token that contains one of the extra identifier characters
#

cat > test.w <<"EOF"
\documentclass{article}
\begin{document}
@o test.mud
@{<DEFINE PRINT (X) .X>
<DEFINE TYPE (X) .X>
@| PRINT TYPE @}
@d Other
@{<PRINT-VOCAB> <TYPE? .X> <MY-TYPE 1> <PRINT ,Y>
@}
@o test.mud
@{@<Other@>
@}
\end{document}
EOF

# Without -C, PRINT and TYPE are both "used" in Other (TYPE only
# inside TYPE? and MY-TYPE).
$bin/nuweb -o test.w
if test $? -ne 0 ; then fail; fi
grep 'NWtxtIdentsUsed.nobreak' test.tex | grep 'verb@PRINT@' | grep 'verb@TYPE@' >/dev/null
if test $? -ne 0 ; then fail; fi

# With -C-?, only the real use <PRINT ,Y> remains.
$bin/nuweb -o -C-? test.w
if test $? -ne 0 ; then fail; fi
grep 'NWtxtIdentsUsed.nobreak' test.tex | grep 'verb@PRINT@' >/dev/null
if test $? -ne 0 ; then fail; fi
grep 'NWtxtIdentsUsed.nobreak' test.tex | grep 'verb@TYPE@' >/dev/null
if test $? -eq 0 ; then fail; fi

# The value may also be the next argument, even if it starts with -.
$bin/nuweb -o -C -? test.w
if test $? -ne 0 ; then fail; fi
grep 'NWtxtIdentsUsed.nobreak' test.tex | grep 'verb@TYPE@' >/dev/null
if test $? -eq 0 ; then fail; fi

#
# Only definite negatives are possible.
# The functionality exercised by this test appears to work,
# no other guarantees are made.
#
pass
