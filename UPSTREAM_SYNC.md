# Upstream sync log

This checkout is a private build of FlClash. `origin` is `fukaross/Flclash-branch`; `upstream` is
`chen08209/FlClash`. Each stable upstream release is merged here, checked locally, packaged locally, and published on
the private repository, because the upstream workflows only publish from the upstream repository.

## v0.9.5 (2026-12-10)

- Upstream base: `upstream/main` at 3a209900 (stable v0.9.5, commit deba70d8), 241 commits past v0.9.3 (be847366).
- Local merge: 4200d8e7 `chore(sync): merge upstream v0.9.5`, on top of the v0.9.3 sync (41810905); the pre-sync state
  is kept on `backup/pre-v0.9.5-sync`.
- Conflict: `plugins/rust_api/hook/build.dart`, resolved by keeping both sides: upstream's `trimmedPathEnvironment`
  and `rustTargetTriple`, and this fork's `_bindgenEnvironment`, which locates the NDK's libclang for Android bindgen on
  Windows.
- Submodules: `core/Clash.Meta` 024245dc to fea29264 (mihomo v1.19.34); `plugins/prism_ui` 63450c0a to cae9a435.
- Toolchain: Flutter 3.50.1 (the version CI pins), Go 1.27.3, NDK r28c, JDK 17, Inno Setup 6.7.3.
- Version: 0.9.5+2026121001. Release tag `v0.9.5-local.1`: upstream tags are never moved, and the packager is given
  `--tag v0.9.5` so artifact names and `RELEASE_TAG` stay upstream's.
- Checks: `dart format` clean; `flutter analyze --no-fatal-infos` reports no issues; `dart run tool/changelog.dart
  verify` passes; `dart analyze` and `dart test` in `plugins/setup/setup_hooks` pass (46 tests); `tool/check_plugins.sh`
  passes (5 packages analyzed, `prism_ui` 437 tests); both Rust crates pass `cargo fmt --check` and `cargo test` (118
  `rust_api` tests, 43 Helper tests with `windows-service`). `dart run tool/test.dart` reports 50 failures, all of them
  host limitations that upstream CI never runs on Windows: forward-slash allow lists and path joins, CRLF against
  generated files and submodule sources, macOS and Linux tests without a platform guard, the Helper port read through
  the Rust library, and an upstream Windows-only probe count. Go wrapper `go vet` passes for the host, Linux and
  Android tags; the two `go test` failures are a Windows temp-file lock and a `SAFE_PATHS` path format, and `gofmt -l`
  only lists files whose working-copy line endings are CRLF. `tool/hooks/test.sh` fails only in
  `comment_density_test.sh` (13 checks): its fixture repositories inherit this host's `core.autocrlf` and keep
  CRLF-converted leftovers. `tool/strip_check.sh` cannot run here because `rsync` is missing.
- `changelog.json`: v0.9.2 lists f16c8a5 and c4916d0 under `omit`, because this fork's v0.9.2 tag was moved past them
  and `verify` would otherwise derive entries for a release that already shipped.
- Release: <https://github.com/fukaross/Flclash-branch/releases/tag/v0.9.5-local.1>. Built on Windows, so it carries
  only the Windows and Android packages; `tool/package.dart check` names every Linux, macOS and Windows arm64 file the
  full upstream matrix would add.
- Artifacts and their SHA256 (also in `FlClash-0.9.5-SHA256SUMS`):
  - `FlClash-0.9.5-android-arm64.apk` f1a2297cf65cdcefb33b03dac4a693ad34614fddb2f90ef19c82df16d3aaf59a
  - `FlClash-0.9.5-android-armv7.apk` 5d7b852113b1397068a4f0cf8b87c78c252261eee114f923230fc0ff7c11a1cd
  - `FlClash-0.9.5-android-amd64.apk` 6c9c368b11cf15b7da3e259754345aa6bd841c1473f8e07b55e5be0acde7e679
  - `FlClash-0.9.5-windows-amd64-setup.exe` 79e9aa1eb31010f64dba06cbe2a7a54c16e65999a0504dfe50c45f6163633cab
  - `FlClash-0.9.5-windows-amd64-portable.zip` 6642d203a11e44554e7a1c9316f0ead4baf0c36ab8f40998470ccc2d5e61eb60
- Windows notes: the Flutter engine artifacts and Gradle dependencies need the local proxy, while `cargo` stalls
  behind it (`build-env.ps1` clears the proxy variables for the hook builds, and the packaging run sets them again);
  Kotlin incremental compilation cannot close its caches on this host, so the packaging run added
  `kotlin.incremental=false` to `android/gradle.properties` for the build and reverted it afterwards.

## Local changes kept on top of upstream

- Startup no longer requires accepting the disclaimer; the read-only Disclaimer page under Tools remains
  (`lib/bootstrap.dart`, `lib/views/disclaimer.dart`, `lib/common/constant.dart`, and the tests that covered the old
  consent flow).
- Android bindgen finds libclang through an explicit `LIBCLANG_PATH` on Windows (`plugins/rust_api/hook/build.dart`),
  documented in `.agents/architecture.md` and `.agents/rules.md`.
- Local release builds carry no release keystore, so they are debug-signed with the `.dev` package id and install
  beside the official app. The Windows installer and the APKs share the machine's debug key, so the same key must
  sign the next build for in-place upgrades.

## Procedure

1. `git fetch upstream --tags`, `git merge upstream/main`, resolve conflicts, `git submodule update --init --recursive`.
2. Use the Flutter SDK in `.dart_tool/sdk-cache/flutter` at the version `.github/workflows/build.yaml` pins; run
   `flutter pub get`, and code generation when models, providers or the database changed.
3. Run the checks above; the Windows-host failures listed here are expected.
4. Set the build number (`tool/bump_version.sh minor`), then `dart tool/package.dart windows --env stable --tag vX.Y.Z`,
   the same for `android`, then `dart tool/package.dart merge <dirs> --out dist/release-vX.Y.Z` and
   `dart tool/package.dart check dist/release-vX.Y.Z`.
5. Commit, tag `vX.Y.Z-local.N`, push `main` and the tag to `origin`, and create the release with `gh release create`
   from the merged `dist` directory.
