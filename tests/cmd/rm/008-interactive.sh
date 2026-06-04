#!/bin/sh

PISH_TEST_NAME=rm-interactive
. "$PISH_TEST_LIB"

prompt_for()
{
	_esc=$(printf '%s' "$1" | sed "s/'/'\\\\''/g")
	printf "rm: remove '%s'? " "$_esc"
}

make_file "$tmp/f" "f
"
want_text "$tmp/yes" "y
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/yes" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i removes file on affirmative answer"
else
	not_ok "rm -i removes file on affirmative answer"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/no" "n
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/no" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i keeps file on negative answer"
else
	not_ok "rm -i keeps file on negative answer"
fi

make_file "$tmp/f" "f
"
: >"$tmp/empty"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/empty" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i keeps file on EOF"
else
	not_ok "rm -i keeps file on EOF"
fi

make_file "$tmp/a" "a
"
make_file "$tmp/b" "b
"
want_text "$tmp/yn" "y
n
"
{
	prompt_for "$tmp/a"
	prompt_for "$tmp/b"
} >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/a" "$tmp/b" <"$tmp/yn" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/a" && test -f "$tmp/b" \
    && test ! -s "$tmp/out" && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i applies answer per operand"
else
	not_ok "rm -i applies answer per operand"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/no" "n
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -fi "$tmp/f" <"$tmp/no" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -fi interactive wins when -i is last in cluster"
else
	not_ok "rm -fi interactive wins when -i is last in cluster"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/no" "n
"
"$PISH_ROOT/bin/rm" -if "$tmp/f" <"$tmp/no" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/f" && test ! -s "$tmp/out" \
    && test ! -s "$tmp/err"; then
	ok "rm -if force wins when -f is last in cluster"
else
	not_ok "rm -if force wins when -f is last in cluster"
fi

mkdir "$tmp/d"
want_text "$tmp/yes" "y
"
prompt_for "$tmp/d" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/d" <"$tmp/yes" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/d" && test ! -s "$tmp/out" \
    && grep -q 'is a directory' "$tmp/err"; then
	case `cat "$tmp/err"` in
	"rm: remove '$tmp/d'? "*) ok "rm -i still rejects directory after prompt" ;;
	*) not_ok "rm -i still rejects directory after prompt" ;;
	esac
else
	not_ok "rm -i still rejects directory after prompt"
fi

want_text "$tmp/yes" "y
"
prompt_for "$tmp/missing" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/missing" <"$tmp/yes" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test ! -s "$tmp/out" && test -s "$tmp/err"; then
	case `cat "$tmp/err"` in
	*"rm: remove '$tmp/missing'?"*"remove"*)
		ok "rm -i reports missing file after affirmative prompt"
		;;
	*)
		not_ok "rm -i reports missing file after affirmative prompt"
		;;
	esac
else
	not_ok "rm -i reports missing file after affirmative prompt"
fi

make_file "$tmp/a'quote" "q
"
want_text "$tmp/yes" "y
"
prompt_for "$tmp/a'quote" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/a'quote" <"$tmp/yes" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/a'quote" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i prompt escapes single quote in operand"
else
	not_ok "rm -i prompt escapes single quote in operand"
fi

make_file "$tmp/f" "f
"
python3 -c "import sys; sys.stdout.buffer.write(b'y'*4096+b'\n')" >"$tmp/longyes"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/longyes" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i rejects overlong affirmative-looking line"
else
	not_ok "rm -i rejects overlong affirmative-looking line"
fi

make_file "$tmp/a" "a
"
make_file "$tmp/b" "b
"
python3 -c "import sys; sys.stdout.buffer.write(b'y'*4096+b'\ny\n')" >"$tmp/longthenyes"
{
	prompt_for "$tmp/a"
	prompt_for "$tmp/b"
} >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/a" "$tmp/b" <"$tmp/longthenyes" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/a" && test ! -e "$tmp/b" \
    && test ! -s "$tmp/out" && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i overlong line does not steal next operand answer"
else
	not_ok "rm -i overlong line does not steal next operand answer"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/no" "n
"
"$PISH_ROOT/bin/rm" -i -f "$tmp/f" <"$tmp/no" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/f" && test ! -s "$tmp/out" \
    && test ! -s "$tmp/err"; then
	ok "rm -i -f separate flags force wins"
else
	not_ok "rm -i -f separate flags force wins"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/no" "n
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -f -i "$tmp/f" <"$tmp/no" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -f -i separate flags interactive wins"
else
	not_ok "rm -f -i separate flags interactive wins"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/yesword" "yes
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/yesword" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i removes on yes answer"
else
	not_ok "rm -i removes on yes answer"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/yellow" "yellow
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/yellow" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i removes when first non-space char is y"
else
	not_ok "rm -i removes when first non-space char is y"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/blank" "   
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/blank" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i keeps file on whitespace-only answer"
else
	not_ok "rm -i keeps file on whitespace-only answer"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/spacey" "  Y
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/spacey" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i removes on leading whitespace then Y"
else
	not_ok "rm -i removes on leading whitespace then Y"
fi

make_file "$tmp/f" "f
"
want_text "$tmp/ny" "ny
"
prompt_for "$tmp/f" >"$tmp/want_prompt"
"$PISH_ROOT/bin/rm" -i "$tmp/f" <"$tmp/ny" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/f" && test ! -s "$tmp/out" \
    && cmp -s "$tmp/err" "$tmp/want_prompt"; then
	ok "rm -i keeps file when first non-space char is not y"
else
	not_ok "rm -i keeps file when first non-space char is not y"
fi

finish
