# Upstream sync log

This checkout is a private build of FlClash. `origin` is `fukaross/Flclash-branch`, `upstream` is
`chen08209/FlClash`. Each stable upstream release is merged here, then checked and packaged on this Windows host, then
published on the private repository. The upstream workflows publish only from the upstream repository, so they cannot
serve this one.

## v0.9.5 (2026-12-10)

- Upstream base: `upstream/main` at 3a209900, the stable v0.9.5 release commit deba70d8, 241 commits past v0.9.3
  (be847366).
- Local merge: 4200d8e7 `chore(sync): merge upstream v0.9.5` on top of the v0.9.3 sync (41810905, still in history).
- Conflict: `plugins/rust_api/hook/build.dart`. Both sides kept: upstream's `trimmedPathEnvironment` and
  `rustTargetTriple`, and this fork's `_bindgenEnvironment`, which finds the NDK libclang for Android bindgen on
  Windows.
- Submodules: `core/Clash.Meta` 024245dc to fea29264 (mihomo v1.19.34), `plugins/prism_ui` 63450c0a to cae9a435.
- Toolchain: Flutter 3.50.1 (what CI pins), Go 1.27.3, NDK r28c, JDK 17, Inno Setup 6.7.3.
- Version: 0.9.5+2026121001, tag `v0.9.5-local.1`. Upstream tags stay where they are, and the packager gets
  `--tag v0.9.5`, so artifact names and `RELEASE_TAG` match upstream's.
- Checks: `dart format` clean; `flutter analyze --no-fatal-infos` with no issues; `changelog.dart verify` passes;
  `plugins/setup/setup_hooks` analyze and tests pass (46 tests); `tool/check_plugins.sh` passes (5 packages,
  `prism_ui` 437 tests); both Rust crates pass `cargo fmt --check` and `cargo test` (118 `rust_api` tests, 43 Helper
  tests with `windows-service`).
  `dart run tool/test.dart` reports 50 failures, all from tests upstream CI runs only on Linux: allow lists and path
  joins written with forward slashes, CRLF in generated files and submodule sources, macOS and Linux tests without a
  platform guard, the Helper port read through Rust, and one upstream Windows probe count.
  `go vet` passes for the host, Linux and Android tags. `go test` fails twice, on a temp file Windows will not delete
  and on a `SAFE_PATHS` path format. `gofmt -l` lists only files whose working copy uses CRLF.
  `tool/hooks/test.sh` fails 13 checks in `comment_density_test.sh`, whose fixture repositories inherit this host's
  `core.autocrlf`. `tool/strip_check.sh` needs `rsync`, which this host lacks.
- `changelog.json`: v0.9.2 lists f16c8a5 and c4916d0 under `omit`. This fork's v0.9.2 tag sits past them, so `verify`
  would derive entries for a release that already shipped.
- Release: <https://github.com/fukaross/Flclash-branch/releases/tag/v0.9.5-local.1>, built on Windows, so it carries
  Windows and Android packages only. `tool/package.dart check` names the 25 Linux, macOS and Windows arm64 files the
  full upstream matrix would add.
- Artifacts and their SHA256 (also in `FlClash-0.9.5-SHA256SUMS`):
  - `FlClash-0.9.5-android-arm64.apk` f1a2297cf65cdcefb33b03dac4a693ad34614fddb2f90ef19c82df16d3aaf59a
  - `FlClash-0.9.5-android-armv7.apk` 5d7b852113b1397068a4f0cf8b87c78c252261eee114f923230fc0ff7c11a1cd
  - `FlClash-0.9.5-android-amd64.apk` 6c9c368b11cf15b7da3e259754345aa6bd841c1473f8e07b55e5be0acde7e679
  - `FlClash-0.9.5-windows-amd64-setup.exe` 79e9aa1eb31010f64dba06cbe2a7a54c16e65999a0504dfe50c45f6163633cab
  - `FlClash-0.9.5-windows-amd64-portable.zip` 6642d203a11e44554e7a1c9316f0ead4baf0c36ab8f40998470ccc2d5e61eb60
- Windows notes: the Flutter engine artifacts and Gradle dependencies need the local proxy, while `cargo` stalls
  behind it. `build-env.ps1` clears the proxy variables for the hook builds, and the packaging run sets them again.
  Kotlin incremental compilation cannot close its caches on this host, so the packaging run added
  `kotlin.incremental=false` to `android/gradle.properties` for the build and reverted it afterwards.

## Disk footprint

The release left 19.5 GB in the checkout. After publishing, the build outputs and old installers were removed, which
brought it to 11.5 GB:

- Removed `build/`, `services/helper/target/`, `plugins/rust_api/rust/target/`, `.dart_tool/hooks_runner/`,
  `libclash/`, the intermediate `dist/windows/` and `dist/android/` folders, and the v0.9.1 and v0.9.2 release
  folders, about 8.0 GB in total.
- Kept `.dart_tool/sdk-cache/` (5.4 GB, the Flutter 3.50.1 checkout and engine), `.dart_tool/android-sdk/` (2.9 GB,
  SDK and NDK r28c), `.dart_tool/rustup/` and `.dart_tool/cargo/` (1.5 GB, Rust 1.99 and its crate sources),
  `.dart_tool/flutter_build/` (0.6 GB), and `libclang19` with `llvm19`. Outside the checkout, `~/.gradle` (4.0 GB)
  and the pub cache (0.7 GB) stay for the same reason. Re-downloading them was slow the first time.
- `dist/release-v0.9.5/` (284 MB) stays so the installers are at hand without downloading.
- The `backup/pre-v0.9.3-sync` and `backup/pre-v0.9.5-sync` branches are gone. Both commits are ancestors of `main`
  and are on `origin`, so nothing is lost.
- The scratch logs and one-off scripts the earlier sync left in `.dart_tool` were removed. `.dart_tool/build-env.ps1`
  stays because the packaging steps source it for the PATH, `USERPROFILE`, `JAVA_HOME`, and the cleared proxy
  variables.

## Local changes kept on top of upstream

- Startup does not require accepting the disclaimer. The read-only Disclaimer page under Tools remains, in
  `lib/bootstrap.dart`, `lib/views/disclaimer.dart` and `lib/common/constant.dart`, and the tests that covered the
  old consent flow are gone.
- Android bindgen finds libclang through an explicit `LIBCLANG_PATH` on Windows, in
  `plugins/rust_api/hook/build.dart`, documented in `.agents/architecture.md` and `.agents/rules.md`.
- Local release builds have no release keystore, so they are debug signed and use the `.dev` package id. They install
  beside the official app. The Windows installer and the APKs share this machine's debug key, so the next build has to
  use the same key to upgrade in place.

## Procedure

1. `git fetch upstream --tags`, `git merge upstream/main`, resolve conflicts, `git submodule update --init --recursive`.
2. Use the Flutter SDK in `.dart_tool/sdk-cache/flutter` at the version `.github/workflows/build.yaml` pins. Run
   `flutter pub get`, and code generation when models, providers or the database changed.
3. Run the checks above. The Windows-host failures listed here are expected.
4. Set the build number with `tool/bump_version.sh minor`. Package with
   `dart tool/package.dart windows --env stable --tag vX.Y.Z` and the same for `android`. Merge with
   `dart tool/package.dart merge <dirs> --out dist/release-vX.Y.Z` and check with
   `dart tool/package.dart check dist/release-vX.Y.Z`.
5. Commit, tag `vX.Y.Z-local.N`, push `main` and the tag to `origin`, and create the release with `gh release create`
   from the merged `dist` directory.
6. Remove `build/`, both Rust `target/` directories and the intermediate `dist` folders once the release is up. Keep
   `.dart_tool` and `dist/release-vX.Y.Z`.
