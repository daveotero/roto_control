# Project

## Purpose

Make the ROTO-CONTROL's Cubase integration fit Dave's studio work, starting with gaps in Melbourne Instruments' Cubase script, and offer the generally useful changes back upstream.

## Scope

- In: the Cubase MIDI Remote script (`src/cubase/`), its deployment to STUDIO1, and write-ups of firmware-side requests for Melbourne Instruments.
- Out: the other DAWs' scripts, and the ROTO firmware (closed source).

## Constraints

- Upstream takes contributions informally at best: the repo has no README or CONTRIBUTING, two outside PRs were closed without comment, and its one issue (July 2026) has no reply. Treat a PR as an offer; an issue or support ticket with a link to the fork may work better.
- License is unclear for the Cubase files: the repo root has `COPYING.MIT`, but each Cubase file says "All Rights Reserved". Fine for local use; ask Melbourne Instruments before publishing anything beyond this fork.
- The script relies on "Cubase firmware" features (dated November 2026 in its comments) that aren't in the public SysEx API v1.6 PDF. Keep ROTO's firmware current on STUDIO1.
