#!/usr/bin/env bash
# test.sh
# Checks that these scripts convert the unformatted file to the expected formatted result.
# Copyright 2015 Square, Inc

set -o nounset
set -o errexit

function runTest() {
    formatted_example="Testing Support/$1FormattedExample$2"
    unformatted_example="Testing Support/$1UnformattedExample$2"
    formatted_in_place="Testing Support/$1FormattedInPlace$2"

    difference=$(./format-objc-file-dry-run.sh "$unformatted_example" | diff -q "$formatted_example" - | wc -l)
    if [ "$difference" -gt 0 ]; then
        echo -e "Tests fail. Run\n\t diff <(./format-objc-file-dry-run.sh '$unformatted_example') '$formatted_example' \nto see why."
        exit $difference
    fi

    # Test that the formatted version does not need further formatting
    difference=$(./format-objc-file-dry-run.sh "$formatted_example" | diff -q "$formatted_example" - | wc -l)
    if [ "$difference" -gt 0 ]; then
        echo -e "Tests fail. Run\n\t diff <(./format-objc-file-dry-run.sh '$formatted_example') '$formatted_example' \nto see why."
        exit $difference
    fi

    # Test that the in-place behavior does not differ from stdout
    cp "$unformatted_example" "$formatted_in_place"
    ./format-objc-file.sh "$formatted_in_place"
    difference=$(./format-objc-file-dry-run.sh "$unformatted_example" | diff -q "$formatted_in_place" - | wc -l)
    if [ "$difference" -gt 0 ]; then
        echo -e "Tests fail. Run\n\t diff <(./format-objc-file-dry.sh '$unformatted_example') '$formatted_in_place' \nto see why."
        echo "Then, remove the temporary file '$formatted_in_place'"
        exit $difference
    fi
    rm "$formatted_in_place"
}

function runXcprojTest() {
    formatted_example="Testing Support/FormattedExample.xcproj"
    unformatted_example="Testing Support/UnformattedExample.xcproj"
    invalid_example="Testing Support/InvalidExample.xcproj"
    formatted_in_place="Testing Support/FormattedInPlace.xcproj"

    if ! ./format-xcproj-file.sh --dry-run "$unformatted_example" | cmp -s "$formatted_example" -; then
        echo -e "Tests fail. Run\n\t diff <(./format-xcproj-file.sh --dry-run '$unformatted_example') '$formatted_example' \nto see why."
        exit 1
    fi

    # Test that the formatted version does not need further formatting
    if ! ./format-xcproj-file.sh --dry-run "$formatted_example" | cmp -s "$formatted_example" -; then
        echo -e "Tests fail. Run\n\t diff <(./format-xcproj-file.sh --dry-run '$formatted_example') '$formatted_example' \nto see why."
        exit 1
    fi

    # Test that the in-place behavior does not differ from stdout
    cp "$unformatted_example" "$formatted_in_place"
    ./format-xcproj-file.sh "$formatted_in_place"
    if ! cmp -s "$formatted_example" "$formatted_in_place"; then
        echo -e "Tests fail. Run\n\t diff '$formatted_example' '$formatted_in_place' \nto see why."
        echo "Then, remove the temporary file '$formatted_in_place'"
        exit 1
    fi
    rm "$formatted_in_place"

    # Test that a project xcprojformatter can't read fails instead of counting as formatted
    if ./format-xcproj-file.sh --dry-run "$invalid_example" >/dev/null 2>&1; then
        echo "Tests fail. '$invalid_example' should not format."
        exit 1
    fi
}

runTest "" ".m"
runTest "ExemptViaPragma" ".m"
runTest "ExemptViaComment" ".m"
runTest "Unicode" ".m"
runTest "ImportOnlyHeader" ".h"
runTest "QuotesInFirstLine" ".m"
runXcprojTest

echo "Tests pass"
