# The home screen

A modified copy of **dumbtv home** ([humblemuzzu/dumbtv](https://github.com/humblemuzzu/dumbtv),
MIT, see `LICENSE`, based on commit 38bc6d2). About 1,900 lines of plain Java and Android views.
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

Since 1.1 the swap is checked, not assumed: it stays pending until this home screen has actually
resumed and is retried up to three times (after 0.4, 1.2 and 2.8 s) while it has not. Only another
app's activity coming to the front calls it off; a dialog, toast or screensaver window no longer
does. After a power-on the helper also swaps once without waiting for an event, in case Amazon's
home was already showing when the helper connected. `boot=leave` in `home.conf` turns that off
(for a TV set that should power on to an HDMI input).

## Build
`./build.sh` needs JDK 17 (`brew install openjdk@17`) and the Android SDK command-line tools with
`platforms;android-28` and `build-tools;34.0.0` (set `ANDROID_HOME` if not in Homebrew's spot).
No Gradle. It creates `release.keystore` on first build. **Keep that file**: Android only accepts
updates signed with the same key. Never share or commit it.

`prebuilt/dumbtv-home.apk` is a build of this exact source, for people without the SDK.
Building it yourself is the more trustworthy option.
