#! /bin/bash

BUILD_TYPE="Release"

trap 'echo "Build interrupted"; exit 1' INT

# Exit immediately if any command returns a non-zero status
set -e

pushd android
./gradlew clean
./gradlew react-brownfield:bundle${BUILD_TYPE}Aar

echo '✅ AAR built successfully: android/react-brownfield/build/outputs/aar/react-brownfield-${BUILD_TYPE,,}.aar'

./gradlew publishToMavenLocal

echo '✅ AAR published ${BUILD_TYPE} to mavenLocal: com.callstack.react:react-brownfield'