# Bundled FFmpeg 9.1

FFmpeg is licensed under LGPL 2.1 or later. ZXQ Cut runs it as a separate process.
The original source archive is stored in `source/ffmpeg-9.1.tar.xz`; `source.json`
records its official download URL and SHA-256. No source patches are applied.

`build-record.json` ties the checked-in binary to that source, configuration and
build script, and records the compiler, Xcode and dynamic system dependencies.
Build offline on Apple silicon with Xcode and Python 3:

```sh
bash scripts/build-ffmpeg.sh
```

`configure-args.json` contains the exact options. GPL, nonfree and version-3
components are disabled; auto-detection of external libraries is disabled.
Only macOS system frameworks and libraries are dynamically linked.
Compiler and linker flags explicitly target macOS 14.0, matching the app.

Every ZXQ Cut release includes `ffmpeg-9.1-corresponding-source.tar.gz` alongside
the installers. Extract it, change into `ffmpeg-source`, and run the command
above. The archive contains the unmodified full source, build scripts, options
and build record. The original source retains its per-file copyright notices.
Complete FFmpeg license texts are also installed in the app's `Licenses` folder.

The app build verifies source and binary hashes before packaging. Signing the
bundled executable may change its bytes; the build record describes the vendor
binary before application signing. Package verification compares all executable
contents after normalizing the signature and its __LINKEDIT mapping size on
temporary copies. It also verifies the macOS deployment target. Update the source
pin and rebuild together.
