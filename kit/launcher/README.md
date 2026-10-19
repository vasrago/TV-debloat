# The home screen

A modified copy of **dumbtv home** ([humblemuzzu/dumbtv](https://github.com/humblemuzzu/dumbtv),
MIT, see `LICENSE`, based on commit 38bc6d2). About 1,750 lines of plain Java and Android views.
No libraries, **no permissions, no internet access**.

Changes from upstream: the dock sits at the bottom; tiles are sized so exactly 5 whole tiles fit
and the row scrolls one whole tile at a time; faint chevrons show when more apps are off-screen;
an Inputs pill (styled dropdown) replaces the HDMI row; an Other Apps tile opens a full-page grid
of hidden apps; bigger clock and date; logos scaled without stretching.

## How the Home button works
Fire OS won't let you pick a different launcher. `Guard.java` is an accessibility service that
only listens for window changes (it can't read screen content: `canRetrieveWindowContent=false`).
When Amazon's home screen appears, it covers it and opens this one, via an alarm that needs
`alarm_manager_constants min_futurity=0`. `scripts/install-home.sh` sets that up.

## Build
`./build.sh` needs JDK 17 (`brew install openjdk@17`) and the Android SDK command-line tools with
`platforms;android-28` and `build-tools;34.0.0` (set `ANDROID_HOME` if not in Homebrew's spot).
No Gradle. It creates `release.keystore` on first build. **Keep that file**: Android only accepts
updates signed with the same key. Never share or commit it.

`prebuilt/dumbtv-home.apk` is a build of this exact source, for people without the SDK.
Building it yourself is the more trustworthy option.
