# State

## Summary

Fork `daveotero/roto_control` exists, cloned on FlatlineServer at `C:\Users\daveotero\localdev\roto_control` (`origin` = fork, `upstream` = Melbourne-Instruments). `studio` branch holds the deploy tooling and these files. No script changes yet.

## Deployment

- On STUDIO1 the script is installed at `C:\Users\dave\OneDrive\Documents\Steinberg\Cubase\MIDI Remote\Driver Scripts\Local\melbourne_instruments\roto_control` (Documents is in OneDrive, so deployed files also sync there). The official copy is backed up under `C:\Users\dave\OneDrive\Documents\ROTO-CONTROL script backups\`.
- `tools/studio1-setup.ps1` first run (2026-12-07) stopped at account creation (description too long, fixed). The `ROTO-Cubase` share and `rotodeploy` account don't exist until it's rerun.
- The server's credential for STUDIO1 is not stored yet (`cmdkey /add:STUDIO1 /user:STUDIO1\rotodeploy`).
- `tools/deploy-cubase.ps1` written, not yet run against STUDIO1.
- STUDIO1 resolves over Tailscale (100.71.161.77) and answers on SMB 445. It refused share listing to the server's own account (expected).

## Known about the script

- Track focus (FUNC) view: knobs are bound to volume, pan and send levels (`applyFocusSends`, sub-pages `subPagesFocusSend`). The switches have no binding in that view.
- Send slots come from `selChannel.mSends.getByIndex(s)`; level is `mLevel`. The API's send slot also has an on/off value (to confirm in Steinberg's API reference) for the send-toggle feature.
- Logging: `utils.js` `RELEASE` controls the verbose log; `deploy-cubase.ps1 -Dev` turns it off in the deployed copy only.
- The script references dev-only probe files (`da_probe.js` etc.) that upstream didn't publish. They're behind `false` flags, so the script runs without them.

## Open questions

- Does ROTO's firmware send the switch CCs (20–27, MIDI channel 16) in the track focus view, and does it light the switch LEDs there? Decides whether send on/off is a script change or a firmware request. Test with a MIDI monitor on STUDIO1.
- Where the ROTO installer put the Cubase script on STUDIO1 (the setup script reports it).
