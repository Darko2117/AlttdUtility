# The Brain

This folder is the project's Brain. It holds what was learned while the project was built and cannot be read from the project itself: why things are the way they are, what was tried, what was decided, what went wrong, what is still open, and how the user wants to work.

It is plain text. It can be read in any text editor, with no tools.

## Where to start

- [core/project.md](core/project.md) says what the project is for and where it stands.
- [core/working-rules.md](core/working-rules.md) says how the user wants to work, and how they want Claude to work with them.
- [map.md](map.md) lists every page, with a line saying when to read it.
- [core/hard-rules.md](core/hard-rules.md) says how the Brain itself works.
- [core/routine.md](core/routine.md) says what Claude does in every session.
- [handbook.md](handbook.md) says how the Brain is kept.

In these files, "the user" is the person Claude works with on this project.

## How it is kept

Claude maintains the Brain while working on the project. It reads the core at the start of every session, reads other pages when the work calls for them, and writes down whatever is worth keeping the moment it comes up. Claude's own memory is switched off for this project by a setting in `.claude/settings.json`, so the Brain is the only memory.

The knowledge is on the pages under `topics/`, one topic per page. When the project and the Brain disagree, the project is right and the Brain gets fixed. The script `brain/tools/brain.sh` checks that the Brain's parts are in step with each other and with the project.

## Where it came from

Grown from seed version 5 on 2026-12-01, and brought up to version 6 on 2026-12-01.
