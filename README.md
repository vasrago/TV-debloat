# TV-debloat

Debloat and reskin notes for an Amazon Fire TV 55" 4-Series (AFTTI43, Fire OS 7.7.1.7),
done over ADB with no root and nothing that signs streaming apps out.

- `kit/` — shareable version for anyone's Fire TV (generic scripts + a `CLAUDE.md` playbook so
  an AI assistant can run it safely). Zipped as a GitHub release.
- `DEBLOAT-LOG.md` — every change, with the command that undoes it.
- `undo-everything.sh` — reverses everything: the debloat and the reskin.
- `docs/Fire-TV-Unbloated.pdf` — one-page before/after summary (regenerate with `docs/make-onepager.py docs/screenshots out.pdf`).
- `restore-dns.sh` — turns off the AdGuard private DNS if the TV loses internet.
- `reskin/` — the Apple TV-style home screen (2026-10-18):
  - `launcher/` — dumbtv home, modified: dock at the bottom, 5 whole tiles that scroll a
    tile at a time, faint chevrons, Inputs pill, Other Apps page, bigger clock.
  - `home.conf` — its settings (copy of the file on the TV).
  - `undo-launcher.sh` — gives the Home button back to Amazon's launcher.
  - `undo-update-block.sh` — lets Fire OS update itself automatically again.
  - `reapply.sh` — puts the reskin and the debloat back if an update switches them off.
  - `SECURITY-AUDIT.md` — what was checked before anything was installed.

Ground rules used throughout: never factory reset, reboot, force-stop or clear app data.

The launcher's signing key (`reskin/launcher/release.keystore`) is git-ignored. Keep a
backup: Android only accepts updates signed with the same key.

Launcher based on [humblemuzzu/dumbtv](https://github.com/humblemuzzu/dumbtv) (MIT, see
`reskin/launcher/LICENSE`).
