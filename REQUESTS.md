# Requests

Dave's wishlist for the ROTO-CONTROL's Cubase integration, mostly MIX mode. Each entry says where it can be built: **script** (we can do it in this fork), **firmware** (only Melbourne Instruments can; collect it for them) or **both**. Track focus is MIX mode's single-channel view, opened with FUNC.

Status values: `idea` (not yet looked into), `investigated` (facts known, not started), `in progress`, `done`, `asked upstream` (sent to Melbourne Instruments), `parked`.

## Guiding idea

Write better, more natural automation, with many parameters reachable at once: pages of 8 knobs with 8 buttons under them, laid out the same way every time ("layers of 8").

## R1. Send on/off on the buttons in track focus (primary goal)

- **Ask:** in track focus, each button turns on or off the send whose level is on the knob above it, and its LED shows whether the send is on.
- **Today:** the knobs set send levels; the buttons do nothing.
- **Where:** both. Firmware first: tested 2026-12-07 on firmware 4.0.0 with Cubase 16, the ROTO sends nothing when these buttons are pressed (see `STATE.md`). After a firmware fix, the script side is small: bind each button to the send's on/off (`SendSlot.mOn` in Steinberg's API, confirmed 2026-12-07) and send its LED state.
- **Status:** investigated; needs Melbourne Instruments.
- **Interim idea (script only):** in the 8-track mixer view with the knobs set to a send, a button mode where each button turns that send on or off for its track. The firmware draws the button label, so it would read LISTEN (the mode it would take over).

## R2. Track focus pages in clean layers of 8

- **Ask:** page 1 is volume, pan and the channel's pre-section. Sends start on page 2 in fixed slots: send N is always the same knob (sends 1–8 on page 2, 9–16 on page 3, as Cubase 16 has 16 per channel), and a slot with no destination stays blank.
- **Decided 2026-12-07 (Dave):** fixed slots; pre-section controls on page 1. Proposed page 1, not yet confirmed by Dave: Volume, Pan, Gain, Phase, LC On, LC Freq, HC On, HC Freq. While the buttons are dead in track focus, the on/off switches (phase, low cut on, high cut on) have to be 2-position knobs. Once buttons work (R1), they move to the buttons under their knobs and the slopes can take their knobs. Steinberg's API exposes all of them on the selected channel's `mPreFilter` (`mGain`, `mPhaseSwitch`, `mLowCutOn`/`Freq`/`Slope`, `mHighCutOn`/`Freq`/`Slope`, `mBypass`).
- **Today:** page 1 is volume, pan, and the first 6 sends; later pages hold 8 sends each, so 16 sends make 3 pages (6 + 8 + 2). Only sends that have a destination are shown, packed together, so a send's knob position shifts when routing changes. The page layout is drawn by the firmware.
- **Where:** probably both; a script-only version might work and needs a test:
  - The script tells the firmware how many sends there are and their names. It could report 6 placeholder entries first, so the real sends start on page 2 and fill pages 2 and 3 exactly (3 pages, as today). Placeholders could be blank, or named for pre-section controls with the knobs bound to them. Unknown: how the firmware draws a nameless or non-send entry (value display, colours, knob detents).
  - Showing every send slot in a fixed position, routed or not, is a script change.
  - A firmware option for "sends start on page 2", or a script-defined page 1, would be the clean version.
- **Status:** idea; next step is a script test of placeholders.

- **Note:** PLUGIN mode already has the channel EQ with the pre-section's low cut and high cut (frequency, slope, on) and phase. Input gain isn't in that default map.

## R3. Cue send page in track focus

- **Ask:** a page for the channel's cue sends (Control Room cue mixes): levels, and probably pans, on the knobs, on/off on the buttons.
- **Today:** the script doesn't touch cue sends.
- **Where:** both. Script: the API exposes them (`mCueSends`: per cue `mOn`, `mPrePost`, `mLevel`, `mPan`; up to 4 cues, `getMaxControlRoomCueChannels`), so 4 levels + 4 pans fill a page's 8 knobs exactly. Firmware: it would be a 4th track focus page after R2's layout; unknown whether the firmware allows more than 3 pages. Cue on/off needs R1's firmware fix.
- **Status:** idea.

## R4. Insert pages in track focus, with bypass on the buttons

- **Ask:** a page for the channel's insert slots, with each button bypassing or enabling its insert. Nothing in particular on the knobs.
- **Today:** PLUGIN mode lists the track's channel EQ, channel strip modules, instrument and inserts, and ROTO has an on/off screen there for switching them. Track focus has nothing for inserts.
- **Where:** both. Needs R1's firmware fix (buttons in track focus) and more track focus pages (R3).
- **Status:** idea. Worth checking whether PLUGIN mode's on/off screen already covers the need.

## For Melbourne Instruments

Firmware changes the requests above need, to send together once settled:

1. In track focus, the buttons send their CCs and show LED states sent by the script (R1, R3, R4).
2. A way for the script to define track focus pages: what page 1 holds after volume and pan, or simply that sends start on page 2 (R2).
3. More track focus pages, beyond the 3 that 16 sends need (R3, R4).
