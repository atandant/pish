/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * false intentionally ignores every operand, including option-looking
 * strings, and always returns unsuccessful status.
 */
int
main(argc, argv)
int argc;
char **argv;
{
	(void)argc;
	(void)argv;
	return 1;
}
