# Upstream sync log

This checkout is a downstream build of FlClash kept at the public `fukaross/Flclash-branch`. `origin` is that fork,
`upstream` is `chen08209/FlClash`. Each stable upstream release is merged here, then checked and packaged, and
published on the fork. Upstream's workflows publish only from the upstream repository; the fork's release path is
described under v0.9.6 below. Fork commits use the GitHub noreply address; the pre-rewrite repository is kept
privately as `fukaross/Flclash-branch-archive`.

## v0.9.6 (2026-12-17)

- Upstream base: `upstream/main` at dc3f6201, the stable v0.9.6 release commit (2026-12-15), 22 commits past
  3a209900, the merge base with the previous sync (after the v0.9.5 release commit deba70d8).
- Local merge: c61ad12c `chore(sync): merge upstream v0.9.6` on top of d1b3a1d8, the pre-merge tip kept as branch
  `backup/pre-v0.9.6-sync`. All fork commits were rewritten to author/committer
  `Mashiro <149389833+fukaross@users.noreply.github.com>` before publishing; their trees, messages and dates are
  unchanged and upstream commits are untouched. `changelog.json`'s v0.9.2 `omit` IDs point at the rewritten commits.
- Conflicts (3 files):
  - `.agents/architecture.md`: kept upstream's v0.9.6 rewrite and the fork's two edits: the removed startup consent
    bullet and the explicit-`LIBCLANG_PATH` bindgen notes. The bindgen paragraph was tightened to match
    `plugins/rust_api/hook/build.dart`: no compiler returns an empty map, an explicit `LIBCLANG_PATH` is only checked
    for a `libclang.*` library name, and the NDK resource include is added only when a compiler was passed.
  - `lib/common/constant.dart`: took upstream's new constants and kept the fork's removal of `disclaimerVersion`.
  - `pubspec.yaml`: took upstream's v0.9.6 metadata and dependencies; the version was bumped from upstream's
    `0.9.6+2026110401` to `0.9.6+2026121701` with `tool/bump_version.sh minor`.
- Automatic merges: `lib/bootstrap.dart`, `lib/views/disclaimer.dart`, `test/common/dialog_test.dart`,
  `test/models/config_test.dart`, `.agents/rules.md` and `changelog.json` keep both sides. An audit of the fork delta
  found no lost fork edits and no merge blocking defect. `git grep` found no leftover `requestDisclaimerConsent`,
  `disclaimerVersion` or `FLCLASH_ACCEPT_DISCLAIMER` code references; `acceptedDisclaimerVersion` remains only as a
  stored config field for old profiles.
- Submodules: the Go core submodule `core/Clash.Meta` is gone; `concord` is added at
  `1a5fa60285bc2a864a5cd539c55a81f13b31eba0`, and `plugins/prism_ui` moves from `cae9a435` to
  `be311026e8951345a39a9152559aa924fd9dc021`.
- Upstream v0.9.6 highlights: the Go core is replaced by the Rust Concord core (smart groups, faster rule loading,
  built-in TUN); Tailscale sign-in and per-profile upstreams; Surge/Loon/Quantumult X MITM module import; request
  route and timeline inspection with desktop capture filters; traffic usage statistics; proxy group search and
  streaming delay results; editable profile templates; dashboard outbound quality and memory history; refreshed
  Prism navigation and icons; Android VPN and desktop service lifecycle fixes. Breaking: relay groups, Shadowsocks
  ciphers only sing-shadowsocks2 had, and smart-group LightGBM options are skipped with a warning; external
  dashboards no longer get `/restart` or `/upgrade`.
- Toolchain: Flutter 3.50.2 (the version `.github/workflows/build.yaml` pins), Rust 1.100.0 for Concord and the JNI
  glue (rust_api 1.99.0), Go 1.27.3 for the tsnet library (`concord/crates/tsnet/go/go.mod`), NASM 2.16.03,
  Visual Studio 2026 Build Tools with MSVC 14.51, CMake 4.3.1 and Ninja, NDK r28c (28.2.13676358), JDK 17.0.10 and
  Inno Setup 6.7.3.
- Version: `0.9.6+2026121701`, tag `v0.9.6-local.1`. Upstream tags stay where they are, and the packager gets
  `--tag v0.9.6`, so artifact names and `RELEASE_TAG` match upstream's.
- Checks run on this host:
  - `flutter analyze --no-fatal-infos --no-pub`: no issues found.
  - `dart format --output=none --set-exit-if-changed lib test tool plugins`: 1307 files checked, 0 changed.
  - `dart tool/changelog.dart verify`: passes, with the pre-existing non-conventional warning for 62addf7.
  - `flutter test test/common/dialog_test.dart test/models/config_test.dart`: 135 tests passed, including the
    read-only `DisclaimerView` test and the config round trips.
  - `flutter test test/tool`: 132 passed, 4 skipped, 3 failed. The three failures are CRLF-versus-LF comparisons in
    `test/tool/app_identity_test.dart` (macOS `PROJECT_NAME`), `site_palette_test.dart` and `site_shapes_test.dart`;
    the rest, including `flutter_pin_test.dart`, `package_test.dart` and `release_contract_test.dart`, passed.
  - `sha256sum -c FlClash-0.9.6-SHA256SUMS` in `dist/release-v0.9.6`: all 5 entries OK. `apksigner verify` accepts
    all three APKs (Android Debug certificate); `aapt2 dump badging` reports `com.follow.clash.dev`, versionName
    `0.9.6`; every APK carries `libapp.so`, `libconcord.so`, `libconcord_tsnet.so`, `libcore_jni.so`, `librust_api.so`
    and `libflutter.so` for its ABI.
  - `dart tool/package.dart check dist/release-v0.9.6` reports the 25 expected files missing from this host-only
    release: Linux packages, macOS DMGs and Windows arm64 packages. The Windows and Android files it looks up are
    present.
  - Not run here: the full `dart run tool/test.dart`, `tool/check_plugins.sh`, Rust crate tests, Gradle JVM unit
    tests and any device test. The v0.9.5 notes record the Windows-only failures of the full Dart/Go suites; this
    release round did not repeat them.
- Android version codes are split by ABI: arm64 2026123701 (v0.9.5 was 2026123001), armv7 2026122701 (was
  2026122001), amd64 2026125701 (was 2026125001). Each is above the v0.9.5 `.dev` build on the same ABI, so the
  debug-signed release can upgrade in place over it. The APKs, Windows installer and portable zip use the same
  local debug signing key as v0.9.5.
- Release: <https://github.com/fukaross/Flclash-branch/releases/tag/v0.9.6-local.1>, built locally on Windows, so
  it carries Windows and Android packages only.
- Artifacts and their SHA256 (also in `FlClash-0.9.6-SHA256SUMS`):
  - `FlClash-0.9.6-android-arm64.apk` (49,447,167 bytes) 5a77c7e2832f501e186239ed8d3c4516763406572f15a443321f97559730697e
  - `FlClash-0.9.6-android-armv7.apk` (47,156,447 bytes) 9043317d1f8d13fdef08bb8c81a6b2328059c732318e3143ea636c85a925b43e
  - `FlClash-0.9.6-android-amd64.apk` (51,408,187 bytes) acbaffcf97b0228e5785980c75bcb0e7d0723826f89d9486c78ae56e9232fdf1
  - `FlClash-0.9.6-windows-amd64-setup.exe` (37,918,709 bytes) 079cf0f5c37471b2e1cea77555a3f14a9a91e90db39939c9176ead363c197cb8
  - `FlClash-0.9.6-windows-amd64-portable.zip` (57,698,709 bytes) 6f55c2a18604b5f04493d60912642e4b5c98d29ed760b7ccba451428fa086453

### Windows host notes

- A previous sandbox had left Low integrity labels and a stale `Everyone` deny ACE on the workspace, so Rust build
  scripts inherited Low integrity and could not write `%TEMP%`: `lib.exe` failed with LNK1104 creating its temp
  archive and MSBuild with MSB1025. With owner authorization the tree was reset recursively to Medium integrity
  and the stale deny removed. New build outputs now inherit Medium, so the old `concord/target` junction to an
  unlabelled cache is no longer required.
- The local proxy is needed for Flutter engine/Gradle downloads but stalls Cargo; `package-env-096.ps1` keeps it
  for Flutter while Cargo runs offline (`CARGO_NET_OFFLINE=true`). Missing Cargo crates for the Helper, rust_api and
  `android/core/jni` were fetched first with the proxy cleared (`cargo fetch --locked`); `log` 0.4.35 was the last
  missing crate for the JNI glue.
- Android on Windows needed two local toolchain accommodations, both in ignored caches:
  - Bindgen runs the host libclang, so the NDK sysroot, target and resource include were passed through
    forward-slash `BINDGEN_EXTRA_CLANG_ARGS_<target>` values plus `C_INCLUDE_PATH`/`CPATH`. Backslashes are eaten by
    bindgen's argument splitting, and the standalone LLVM 19 DLL has no `InstalledDir` to find `stddef.h`/`stdio.h`.
  - The NDK's extensionless `aarch64-linux-android24-clang`-style entries are shell scripts on this host; Gradle's
    cargoCore and `concord-tsnet` need a PE executable and `startable()` looks for `<name>.exe`. In the ignored NDK
    cache `*-clang` and `*-clang.exe` are now hard links to `clang.exe`/`clang++.exe`; the original scripts are kept
    beside them as `*.sh.orig`.
- `:app:packageRelease` ran out of the default 4 GB Gradle heap while writing the three split APKs (one armv7 APK
  was left incomplete); `kotlin.incremental=false` and `org.gradle.jvmargs=-Xmx8G` were added to
  `android/gradle.properties` for the successful packaging run and reverted afterwards. The first Android attempt
  also lacked the JNI `log` crate offline; `cargo fetch --locked` fixed that before the successful run.
- `concord/assets/ca-certificates.crt` was replaced with the real CA bundle during packaging, and the generated
  plugin registrants/l10n files showed line-ending-only changes; all were restored from git so they are not in the
  release commit. A verified backup of every modified working-tree file made before that restore is kept in the
  ignored `.dart_tool/backup-pre-v0.9.6-commit-20261217-172207/` directory.

### Fork release workflow

The public fork uses the same `.github/workflows/build.yaml` as upstream, with these fork-only branches:

- `version` accepts `vX.Y.Z-local.N` tags and passes the base `vX.Y.Z` to the packager and changelog renderer, so
  local artifacts keep upstream's names and `RELEASE_TAG` values. `IS_STABLE` treats only `-local.` tags as stable;
  `-pre.` tags stay prereleases.
- The `build` matrix (Android, Windows amd64/arm64, Linux amd64/arm64, macOS amd64/arm64) runs for a fork tag only
  when the repository is public; check jobs run on public pushes/tags as upstream intends. The upload job merges
  artifacts, runs `package.dart check`, and creates a release with the changelog body.
- Fork runs skip upstream-only publishing: the release template patch, Homebrew tap, F-Droid repo, Telegram post
  and superseded-prerelease pruning. No fork secrets are configured; when `KEYSTORE` is absent Android signing
  falls back to the debug key and `.dev` application id.
- The fork carries only its own release tags. The Dart check fetches the upstream stable tags v0.8.96 through v0.9.6
  (except the fork's v0.9.2) from `chen08209/FlClash` before running `changelog.dart verify`.
- The v0.9.6-local.1 artifacts above came from the local host build. Its tag was pushed while the repository was
  private, so the tag-driven build/upload path has not yet run; the first online check runs are recorded below.
- The fork cannot trigger upstream's build/upload because those are gated on `concord-net/FlClash`; its checks
  already check `!github.event.repository.private`.
- Online checks: the first dispatch (run 50062742465 on f108b57a) failed at changelog verification because the public
  fork lacked the upstream history tags; 536ffcd5 added the tag-fetch step. Run 50064626445 on 536ffcd5 passed Dart
  (including verify, the full test suite and coverage), Plugins, Rust, Android unit tests, Windows helper test and the
  Linux/Windows/macOS desktop debug builds. Rust core's first attempt failed one `shadow_tls_listeners_serve_concord_clients_past_a_real_handshake`
  e2e test (`early eof`) after 173 passed and 1 failed; the job passed on rerun, so run 50064626445 is green on
  attempt 2. The tag-driven release build/upload path has not run yet.

## Disk footprint

After publishing, the build outputs and scratch files were removed, bringing the checkout from about 30.5 GB to
15.8 GB:

- Removed: `build/` (3.3 GB), the `concord/target` junction and `.dart_tool/ci-096` targets/scratch (10.4 GB,
  including the 1.8 GB Low-integrity target backup), `dist/premerge`, the old `dist/release-v0.9.5`,
  `services/helper/target`, `libclash/`, `.dart_tool/hooks_runner` and `.dart_tool/team`.
- Kept for future builds: `.dart_tool/sdk-cache` (5.4 GB), `.dart_tool/android-sdk` (4.4 GB, with the local NDK
  hard-link repair), `.dart_tool/rustup` (2.8 GB), `.dart_tool/cargo` (0.9 GB), `.dart_tool/flutter_build` (0.9 GB),
  `.dart_tool/build-user` (0.4 GB, holds the debug keystore) and `dist/release-v0.9.6` (0.2 GB).
- A verified backup of the modified working-tree files made before restoring generated files stays in the ignored
  `.dart_tool/backup-pre-v0.9.6-commit-20261217-172207/` directory.
- The release assets downloaded to recreate the public releases remain backed up in the ignored
  `.dart_tool/release-backup/` directory (1.1 GB).

## Local changes kept on top of upstream

- Startup does not require accepting the disclaimer. The read-only Disclaimer page under Tools remains, in
  `lib/bootstrap.dart`, `lib/views/disclaimer.dart` and `lib/common/constant.dart`, and the tests that covered the
  old consent flow are gone.
- Android bindgen finds libclang through an explicit `LIBCLANG_PATH` on Windows, in
  `plugins/rust_api/hook/build.dart`, documented in `.agents/architecture.md`. The fork's `changelog.json` keeps
  its v0.9.2 `omit` entries.
- README.md and README_zh_CN.md no longer carry the obsolete unattended-desktop/`FLCLASH_ACCEPT_DISCLAIMER` note.
- Local release builds have no release keystore, so they are debug signed and use the `.dev` package id. They install
  beside the official app. The Windows installer and APKs share this machine's debug key, so the next build has to
  use the same key to upgrade in place.

## Procedure

1. `git fetch upstream --tags`, `git merge upstream/main`, resolve conflicts, `git submodule update --init --recursive`.
2. Use the Flutter SDK pinned in `.github/workflows/build.yaml`; run `flutter pub get`, and code generation when
   models, providers or the database changed.
3. Run the checks above; remember the Windows-host CRLF failures listed for the tool tests.
4. Set the build number with `tool/bump_version.sh minor`. Package with `dart tool/package.dart windows --env stable
   --tag vX.Y.Z` and the same for `android`; merge with `dart tool/package.dart merge <dirs> --out dist/release-vX.Y.Z`
   and inspect `dart tool/package.dart check` output for the expected platform gaps.
5. Commit the tracked docs/version changes, tag `vX.Y.Z-local.N`, push `main` and the tag to `origin`, and create
   the release with `gh release create --notes-file <rendered release notes>`.
6. On the public fork, a pushed `vX.Y.Z-local.N` tag runs the checks and packages through `build.yaml`; verify the
   first CI-built release before relying on it. Locally, remove `build/`, both Rust target directories and
   intermediate `dist` folders after the release is up, keeping `.dart_tool` caches and `dist/release-vX.Y.Z`.
