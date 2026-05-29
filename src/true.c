/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * true intentionally ignores every operand, including option-looking
 * strings, and always returns successful status.
 */
int
main(argc, argv)
int argc;
char **argv;
{
	(void)argc;
	(void)argv;
	return 0;
}
