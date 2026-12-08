# State

## Summary

Fork `daveotero/roto_control` exists, cloned on FlatlineServer at `C:\Users\daveotero\localdev\roto_control` (`origin` = fork, `upstream` = Melbourne-Instruments). `studio` branch holds the deploy tooling and these files. The deploy loop to STUDIO1 works. No feature changes yet. `diag/focus-switch-log` was a throwaway diagnostic (done; can be deleted).

## Deployment

- STUDIO1 runs Cubase 16 (upgraded from 15 on 2026-12-07). Cubase keeps one unversioned `Documents\Steinberg\Cubase\MIDI Remote` folder, so 15 and 16 load the same script copy. The script is replaced in place, not installed as a second script; the fallback is `-Restore` or copying a backup folder back.
- On STUDIO1 the script is installed at `C:\Users\dave\OneDrive\Documents\Steinberg\Cubase\MIDI Remote\Driver Scripts\Local\melbourne_instruments\roto_control` (Documents is in OneDrive, so deployed files also sync there). The setup script's backups of the official copy are in `C:\Users\dave\OneDrive\Documents\ROTO-CONTROL script backups\`.
- That folder is shared as `\\STUDIO1\ROTO-Cubase`, writable only by the local account `STUDIO1\rotodeploy` (no sign-in rights, hidden). Its password is stored on FlatlineServer in daveotero's Credential Manager (`cmdkey /list:STUDIO1`).
- `.deploy-backups/baseline/` holds the official upstream release as installed on STUDIO1 (identical to upstream commit 8919a35's files, LF line endings).
- The deploy writes LF line endings, matching upstream and the installer. The Windows checkout has CRLF (core.autocrlf), so don't compare raw file hashes with the checkout.
- Currently deployed: `studio` (release mode), byte-identical to the official install. Dave reloads in Cubase when convenient.
- ROTO firmware on STUDIO1: 4.0.0 (f4aa959), the current release (2026-11-26, Roto-Setup 4.0.0).

## Known about the script

- Track focus (FUNC) view: knobs are bound to volume, pan and send levels (`applyFocusSends`, sub-pages `subPagesFocusSend`). The switches have no host binding in that view.
- Switch presses can be read in any mode from the input-only custom variables `Plugin Button Input N` (`PLUGIN_BUTTON_INPUT_VARS`), as LISTEN mode does. That's the likely route for send on/off too.
- Send slots come from `selChannel.mSends.getByIndex(s)`; level is `mLevel`. The API's send slot also has an on/off value (to confirm in Steinberg's API reference).
- Logging: `utils.log(msg, utils.LOG_BASIC)` shows in the Script Console in release mode; `LOG_VERBOSE` needs `deploy-cubase.ps1 -Dev`.
- The script references dev-only probe files (`da_probe.js` etc.) that upstream didn't publish. They're behind `false` flags, so the script runs without them.

## Findings

- 2026-12-07 switch test (`diag/focus-switch-log`, firmware 4.0.0, Cubase 16): in MIX track focus (FUNC), pressing the switches under the send knobs sent no CCs to the script (no `DIAG` lines; the script was connected and logging). The firmware ignores the switches in that view, so send on/off there needs a firmware change. Not checked: whether the firmware sends some SysEx instead (the script drops unknown SysEx silently); unlikely.

## Open questions

- Would Melbourne Instruments add switch output (and LED control) in track focus? See `NEXT.md`.