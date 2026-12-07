# References

| Source | What it's authoritative for |
| --- | --- |
| https://github.com/Melbourne-Instruments/roto_control | Upstream scripts and API PDFs. Releases land as large single commits. |
| https://github.com/daveotero/roto_control | This fork. |
| https://steinbergmedia.github.io/midiremote_api_doc/ | Steinberg's MIDI Remote API: objects, bindings, the Script Console, folder layout. Cubase may also keep the API's type definitions under `Driver Scripts\.api` on STUDIO1 (not yet checked). |
| `docs/ROTO-CONTROL_SYSEX_API_v1.6.pdf` | ROTO's SysEx and MIDI CC protocol (public). Doesn't cover the Cubase-only firmware additions; the script's comments are the best record of those. |
| `src/bitwig/.../Roto-Control.pdf` | A ROTO-CONTROL user guide (Bitwig edition). |
| STUDIO1, Cubase lower zone > Remote tab > Script Console | Live log of the deployed script. |
