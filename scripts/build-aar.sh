#! /bin/bash

# Exit immediately if any command returns a non-zero status
set -e

trap 'echo "Build interrupted"; exit 1' INT

pushd android
./gradlew clean
./gradlew react-brownfield:bundleReleaseAar
./gradlew react-brownfield:bundleDebugAar

echo "✅ AARs built successfully: android/react-brownfield/build/outputs/aar/"

 ./gradlew publishToMavenLocal

echo "✅ AARs published $BUILD_TYPE to mavenLocal: com.callstack.react:react-brownfield"
