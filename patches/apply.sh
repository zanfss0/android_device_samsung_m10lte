#!/bin/bash
#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#
# Apply the patches this tree needs to other projects. Run it from the root of
# the Android tree after "repo sync". Patches already in the log are skipped.

set -e

PATCHES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ ! -d build/make ] || [ ! -d kernel ]; then
    echo "Run this from the Android root" >&2
    exit 1
fi

apply() {
    local project="$1" patch subject
    for patch in "$PATCHES/$2"/*.patch; do
        subject="$(git mailinfo /dev/null /dev/null < "$patch" | sed -n 's/^Subject: //p')"
        if git -C "$project" log -50 --format=%s | grep -qxF "$subject"; then
            echo "skip  $project: $subject"
        else
            echo "apply $project: $subject"
            git -C "$project" am --3way -q "$patch" || { git -C "$project" am --abort; exit 1; }
        fi
    done
}

apply build/make build_make
apply kernel/samsung/exynos7870 kernel_samsung_exynos7870
apply kernel/samsung/exynos7870/KernelSU kernel_samsung_exynos7870_KernelSU
apply device/samsung/universal7870-common device_samsung_universal7870-common
apply vendor/samsung/universal7870-common vendor_samsung_universal7870-common
