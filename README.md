<h1 align="center">TV-debloat</h1>

<p align="center">
  <b>Fire TV, Unbloated:</b> an ad-free, Apple TV-style home screen for Amazon Fire TV,<br>
  plus a debloat that turns off Amazon's ads, viewing tracking and shopping junk.
</p>

<p align="center">
  No root &nbsp;·&nbsp; No jailbreak &nbsp;·&nbsp; Nothing that signs you out &nbsp;·&nbsp; Every change is reversible
</p>

<p align="center">
  <a href="https://github.com/vasrago/TV-debloat/releases/latest"><b>Download the latest kit</b></a>
  &nbsp;·&nbsp;
  <a href="kit/README.md">Kit guide</a>
  &nbsp;·&nbsp;
  <a href="kit/docs/SECURITY-AUDIT.md">Security notes</a>
</p>

<table>
  <tr>
    <th width="50%">Before</th>
    <th width="50%">After</th>
  </tr>
  <tr>
    <td><img src="kit/docs/screenshots/before.jpg" alt="Amazon's stock Fire TV home screen"></td>
    <td><img src="kit/docs/screenshots/after_home.jpg" alt="The replacement home screen: a clock and one row of apps"></td>
  </tr>
</table>

## Use it

1. Download `fire-tv-unbloated.zip` from the [latest release](https://github.com/vasrago/TV-debloat/releases/latest) and unzip it.
2. Open the folder in **Claude Code** (`cd fire-tv-unbloated && claude`) and say
   **"Set up my Fire TV with this kit."**
3. Or follow the manual steps in the [kit guide](kit/README.md).

Everything goes over ADB on Wi-Fi. Packages are disabled, never uninstalled, and
`scripts/undo.sh` puts the TV back to stock.

## What's in this repo

| Path | What it is |
|---|---|
| [`kit/`](kit/) | **The shareable kit**, for anyone's Fire TV: generic scripts, the launcher source and a prebuilt APK, and a `CLAUDE.md` playbook so an AI assistant can run it safely. Zipped as each GitHub release. |
| [`reskin/`](reskin/) | The original working copy from the first TV (2026-10-18): the launcher, its `home.conf`, and its undo and reapply scripts. |
| [`DEBLOAT-LOG.md`](DEBLOAT-LOG.md) | Every change made to the first TV, with the command that undoes it. |
| [`undo-everything.sh`](undo-everything.sh) | Reverses everything on the first TV: the debloat and the reskin. |
| [`restore-dns.sh`](restore-dns.sh) | Turns off the AdGuard private DNS if the TV loses internet. |
| [`docs/`](docs/) | One-page before/after PDF. Regenerate with `docs/make-onepager.py docs/screenshots out.pdf`. |
| `before-*.txt`, `after-*.txt` | Package lists and memory snapshots from the first TV. |

## Ground rules

Used throughout, and enforced in the kit's playbook:

- Never factory reset, reboot, force-stop or clear app data.
- Disable, never uninstall.
- Ask before each change, and keep every change undoable.

## Tested on

| Device | Model | Fire OS |
|---|---|---|
| Fire TV 55" 4-Series | AFTTI43 | 7.7 |
| Fire TV Stick (3rd gen) | AFTSSS | 7.7.1.8 |

## Signing key

The launcher's signing key (`*.keystore`) is git-ignored. Keep a backup: Android only accepts
updates signed with the same key.

## Credits

Launcher based on [humblemuzzu/dumbtv](https://github.com/humblemuzzu/dumbtv) (MIT, see
[`kit/launcher/LICENSE`](kit/launcher/LICENSE)).
