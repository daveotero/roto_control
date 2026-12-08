# ROTO-CONTROL fork: Agent Instructions

Dave's fork of Melbourne Instruments' ROTO-CONTROL DAW scripts, used to improve the Cubase integration for his studio (STUDIO1) and, where it fits, to offer changes back upstream.

## Context routing

Read only what the task needs, and skip files already in context:

- `PROJECT.md`: purpose, scope and constraints. Read it when the project is unfamiliar.
- `STATE.md` and `NEXT.md`: current status and the work queue. Read them when resuming work or prioritizing.
- `REQUESTS.md`: Dave's wishlist, each item marked script, firmware or both, with status. Read it before working on a feature; update an item's status and findings as work happens.
- `REFERENCES.md`: upstream repo, Steinberg's MIDI Remote API docs, ROTO's API PDFs.

## Branches

- `main` mirrors `upstream/main` (Melbourne-Instruments/roto_control). Never commit to it; update it with `git fetch upstream` and a fast-forward.
- Feature branches start from `upstream/main` and change only the scripts (`src/`). They're what a PR upstream would contain, so they carry no tooling or agent files.
- `studio` is what runs at the studio: these agent files, `tools/`, and merges of the feature branches Dave is using. Deploy from here.

## Studio loop

The Cubase machine is STUDIO1, not this server. `tools/deploy-cubase.ps1` copies `src/cubase/*.js` to `\\STUDIO1\ROTO-Cubase` (STUDIO1's `Documents\Steinberg\Cubase\MIDI Remote\Driver Scripts\Local\...` folder for this script), backing up what was there to `.deploy-backups/` first. Then Dave clicks Reload Scripts in Cubase (lower zone, Remote tab). `-Dev` deploys with verbose logging to Cubase's Script Console, `-Status` compares, `-Restore` puts the official copy back. `tools/studio1-setup.ps1` is the one-time setup run on STUDIO1.

- Deploy only when Dave is ready to test, and tell him what changed and what to try. He may be mid-session with a client: a broken script takes his controller down.
- Cubase output (Script Console) is only visible on STUDIO1; ask Dave for it rather than guessing.
- Deploy from whichever branch is checked out; `-Status` and `DEPLOYED.txt` say what's live. After a diagnostic or experiment, redeploy `studio` so STUDIO1 isn't left on a throwaway branch.

## Safety boundaries

- Ask before opening PRs or issues upstream, or posting anything to Melbourne Instruments. These are public and speak for Dave.
- Pushing `studio` and feature branches to `origin` (Dave's fork) is fine.
- Keep `.deploy-backups/baseline/` (the official copy from STUDIO1): it's the way back if a deploy breaks the controller.
- The firmware is closed. Behavior the firmware owns (what screens draw, whether a switch sends MIDI in a view) can't be fixed here; collect it in `REQUESTS.md` (For Melbourne Instruments).

## Working here

- The scripts are Cubase MIDI Remote API (ES5 JavaScript). Match upstream's style: long explanatory comments with dated captures. Keep diffs small so they can go upstream.
- Make the smallest change that does what was asked.

## Keeping project files current

Before ending substantial work, update the files whose truth changed. The next agent reads them cold, so keep them short and current:

- `STATE.md` describes the present. Rewrite outdated lines in place instead of adding dated sections, and keep it under about 1,000 words.
- `NEXT.md`: remove finished items and add what comes next.
- Match length to content: no filler sections, repeated summaries or boilerplate. Trivial reads need no update.
