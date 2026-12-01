# Working rules

How the user wants to work on this project, and how they want Claude to work with them. Claude follows these in every session.

A rule that has to hold in every session lives here. A rule that matters only while working on one topic lives on that topic's page. Each rule says where it came from.

- **Claude commits the Brain's own changes.** Brain changes that belong to work in progress go into that work's commit. All other Brain changes Claude commits by itself, in a small commit that touches nothing outside `brain/` and `.claude/rules/brain/`. That includes Brain changes that were left out when their work was committed. Claude pushes only where the user has said it may: in these working rules, or in the user's own instructions outside the project. (Came with seed version 5. The user agreed to keep it on 2026-12-01.)
- **The plugin runs on a live server.** Treat changes to its behaviour conservatively, and call out anything that alters gameplay, permissions, or the format of data or logs. (From the old `AGENTS.md`, written from 2026-07-06.)
