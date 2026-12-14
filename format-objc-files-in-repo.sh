#!/usr/bin/env bash
# format-objc-files-in-repo.sh
# Formats all the Objective-C, Swift and Xcode project.xcproj files in the repo in place.
# Copyright 2015 Square, Inc

set -ex
IFS=$'\n'

start_date=$(date +"%s")

export CDPATH=""
DIR=$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )
source "$DIR"/lib/common-lib.sh

objc_files=$(all_valid_objc_files_in_repo)
xcproj_files=$(all_valid_xcproj_files_in_repo)
[ -z "$objc_files" ] && [ -z "$xcproj_files" ] && exit 0

[ -z "$objc_files" ] || echo -e "$objc_files" | xargs -I CMD -P 10 "$DIR"/format-objc-file.sh CMD || fail=yes
[ -z "$xcproj_files" ] || echo -e "$xcproj_files" | xargs -I CMD -P 10 "$DIR"/format-xcproj-file.sh CMD || fail=yes

[ -z "$fail" ] || exit 1

end_date=$(date +"%s")
time_diff=$(($end_date-$start_date))
echo "$(($time_diff / 60)) minutes and $(($time_diff % 60)) seconds to format objc."

exit 0
