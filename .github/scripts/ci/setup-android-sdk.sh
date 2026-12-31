#!/usr/bin/env bash
# Set up the Android SDK environment on GitHub-hosted runners and install the
# packages passed as arguments (e.g. "ndk;30.0.16248370" "build-tools;37.0.0").
#
# GitHub's ubuntu-latest images ship the SDK under /usr/local/lib/android/sdk
# with cmdline-tools/<version>/bin/sdkmanager (not always "latest"), and the
# deprecated "tools" package no longer exists, so android-actions/setup-android
# fails. This helper finds sdkmanager wherever it lives and adds the usual SDK
# directories to PATH.
set -euo pipefail

sdk_root="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
sdk_root="${sdk_root%/}"

sdkmanager=""
for candidate in \
	"${sdk_root}/cmdline-tools/latest/bin/sdkmanager" \
	"${sdk_root}"/cmdline-tools/*/bin/sdkmanager; do
	if [ -x "$candidate" ]; then
		sdkmanager="$candidate"
		break
	fi
done
if [ -z "$sdkmanager" ] && command -v sdkmanager >/dev/null 2>&1; then
	sdkmanager="$(command -v sdkmanager)"
fi
if [ -z "$sdkmanager" ]; then
	echo "setup-android-sdk.sh: sdkmanager not found under ${sdk_root}" >&2
	exit 1
fi

if [ -n "${GITHUB_ENV:-}" ]; then
	{
		echo "ANDROID_HOME=${sdk_root}"
		echo "ANDROID_SDK_ROOT=${sdk_root}"
	} >>"$GITHUB_ENV"
fi
if [ -n "${GITHUB_PATH:-}" ]; then
	{
		echo "${sdk_root}/cmdline-tools/latest/bin"
		echo "${sdk_root}/platform-tools"
		echo "${sdk_root}/build-tools/37.0.0"
	} >>"$GITHUB_PATH"
fi

export ANDROID_HOME="$sdk_root"
export ANDROID_SDK_ROOT="$sdk_root"

if [ "$#" -gt 0 ]; then
	yes | "$sdkmanager" --licenses >/dev/null 2>&1 || true
	"$sdkmanager" --install "$@"
fi

echo "Android SDK ready at ${sdk_root} (sdkmanager: ${sdkmanager})"
