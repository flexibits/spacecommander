#!/usr/bin/env bash
# format-xcproj-file.sh
# Formats an Xcode project.xcproj file with Xcode's xcprojformatter, replacing it without a backup.

set -o errexit
set -o nounset
set -o pipefail

export CDPATH=""
DRY_RUN=0
FILE=""

function help() {
	echo "$0 - formats an Xcode project.xcproj file"
	echo " "
	echo "$0 [options] file"
	echo " "
	echo "options:"
	echo "-h, --help         show brief help"
	echo "-d, --dry-run      output formatted file to STDOUT, instead of modifying it"
}

while test $# -gt 0; do
	case "$1" in
	-h | --help)
		help
		exit 0
		;;
	-d | --dry-run)
		DRY_RUN=1
		shift
		;;
	*)
		if [ -n "$FILE" ]; then
			echo "May only provide a single file"
			help
			exit 1
		fi
		FILE="$1"
		shift
		;;
	esac
done

if [ ! -n "$FILE" ]; then
	echo "Must provide a file to format"
	help
	exit 1
fi

if ! xcrun --find xcprojformatter >/dev/null 2>&1; then
	echo "Couldn't find xcprojformatter, unable to format $FILE. It comes with Xcode 27.2 or later; select that Xcode with xcode-select." >&2
	exit 1
fi

function format_xcproj_file_dry_run() {
	errorFile="$(mktemp)"
	status=0
	# The file goes in on standard input, so it doesn't have to be named project.xcproj.
	xcrun xcprojformatter <"$1" 2>"$errorFile" || status=$?
	if [ $status -ne 0 ]; then
		# Keep the error and drop the usage text that xcprojformatter prints after its "----" line.
		sed '/^----/,$d' "$errorFile" | sed '/^$/d' | sed "s|^|$1: |" >&2
	fi
	rm -f "$errorFile"
	return $status
}

function format_xcproj_file() {
	tempFile="$(mktemp)"
	status=0
	format_xcproj_file_dry_run "$1" >"$tempFile" || status=$?
	if [ $status -eq 0 ]; then
		# Write through the existing file to keep its permissions.
		cat "$tempFile" >"$1"
		rm -f "$tempFile"
	else
		rm -f "$tempFile"
		exit $status
	fi
}

if [ $DRY_RUN -eq 0 ]; then
	format_xcproj_file "$FILE"
else
	format_xcproj_file_dry_run "$FILE"
fi
