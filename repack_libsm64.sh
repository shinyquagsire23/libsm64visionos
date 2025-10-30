#!/bin/bash
set -e
BUILDDIR="libsm64/dist"
HEADERPATH="libsm64/dist/include/libsm64.h"
target_framework="libsm64.framework"
target_lib="libsm64.framework/libsm64"
rm -rf libsm64repack libsm64.xcframework || true
for plat in ios maccatalyst xros xrsimulator
do
	mkdir -p libsm64repack/$plat/$target_framework/Headers
	cp tools/framework_template/$plat/Info.plist libsm64repack/$plat/$target_framework
	cp "$HEADERPATH" libsm64repack/$plat/$target_framework/Headers
done
cp "$BUILDDIR/libsm64.dylib" libsm64repack/ios/$target_lib

install_name_tool -id "@rpath/$target_lib" libsm64repack/ios/$target_lib

xcrun vtool -arch arm64 -set-build-version maccatalyst 17.0 17.0 -replace -output libsm64repack/maccatalyst/$target_lib libsm64repack/ios/$target_lib
xcrun vtool -arch arm64 -set-build-version visionos 1.0 1.0 -replace -output libsm64repack/xros/$target_lib libsm64repack/ios/$target_lib
xcrun vtool -arch arm64 -set-build-version visionossim 1.0 1.0 -replace -output libsm64repack/xrsimulator/$target_lib libsm64repack/ios/$target_lib

rm -rf libsm64.xcframework
rm -rf libsm64visionos/libsm64.xcframework

xcodebuild -create-xcframework \
	-framework libsm64repack/ios/$target_framework \
	-framework libsm64repack/maccatalyst/$target_framework \
	-framework libsm64repack/xros/$target_framework \
	-framework libsm64repack/xrsimulator/$target_framework \
	-output libsm64visionos/libsm64.xcframework

rm -rf libsm64repack
