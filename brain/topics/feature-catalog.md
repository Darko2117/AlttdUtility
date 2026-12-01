---
read-when: Before looking up which features, commands, permissions, toggles or log types exist, and after changing any feature's wiring.
relates-to:
  - docs/FEATURES.md
  - src/main/java/com/darko/main/common/register/Register.java
  - src/main/java/com/darko/main/common/config/Config.java
  - src/main/resources/plugin.yml
checked: 2026-12-01 21:26:47
---
# The feature reference, `docs/FEATURES.md`

`docs/FEATURES.md` is the product's feature reference, which `README.md` offers the plugin's users. It is not part of the Brain and stays where it is (the user, 2026-12-01). It lists every feature with its config toggle, command, permission, required soft-dependency and class, the passive listeners, the log types and the config sections, assembled from `Register.java`, `Config.java` and `plugin.yml`.

## Rule: update `docs/FEATURES.md` whenever a feature's wiring changes
The user, 2026-12-01. When a feature, command, permission, toggle, soft-dependency or log type is added, changed or removed (`brain/topics/feature-wiring.md`), the catalog changes in the same piece of work.

## Rule: its `> Checked` line is its own convention
From the old `CLAUDE.md`, kept for this document on 2026-12-01. The line under its title holds one thing: when the whole file was last checked against the code, and at which commit. An edit, a move or a fixed link leaves it alone, because git records those. Re-check the whole file and bump the line only after reading it against `Register.java`, `Config.java` and `plugin.yml`.
