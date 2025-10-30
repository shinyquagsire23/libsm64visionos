# libsm64visionos

## Building

Pull submodules with:
```
git submodule update --init --recursive --remote
```

Then build libsm64.framework using
```
build_and_repack.sh
```

Then copy baserom.us.z64 to `libsm64visionos/baserom.us.z64` and build with Xcode
