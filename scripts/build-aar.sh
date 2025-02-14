#! /bin/bash

trap 'echo "Build interrupted"; exit 1' INT

# Exit immediately if any command returns a non-zero status
set -e

pushd android
./gradlew clean
./gradlew modules:bundleReleaseAar

echo '✅ AAR bundled successfully: android/modules/build/outputs/aar/modules-release.aar'

./gradlew publishToMavenLocal

echo '✅ AAR published to mavenLocal'