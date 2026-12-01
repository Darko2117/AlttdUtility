---
read-when: Before adding, changing or removing a feature, a command, a permission, a config toggle, a config value or a player message.
relates-to:
  - src/main/java/com/darko/main/common/register/Register.java
  - src/main/java/com/darko/main/common/config/Config.java
  - src/main/java/com/darko/main/common/reload/Reload.java
  - src/main/resources/plugin.yml
  - src/main/resources/config.yml
checked: 2026-12-01 21:24:04
---
# How a feature is wired

The pattern every feature follows, and the places that must agree. Taken over on 2026-12-01 from the old `AGENTS.md` ("The feature pattern", "Config conventions", "Directory / package layout", "Where to look first", "Agent conventions") and the old `CLAUDE.md` ("The one thing to remember"), written from 2026-07-06 with no line saying when they were checked. The old guide said to read it whole before any change, because this spread is what trips people and models up most.

## The pattern

A feature is a class under `com.darko.main.<author>.<featureName>` that is a `Listener`, a `CommandExecutor`, or both. A boolean `FeatureToggles.<Name>` in the config switches it on (default `true`). When it depends on another plugin, an `APIs.isXxxFound()` check guards it (`brain/topics/lifecycle-and-reload.md`).

## Rule: a feature is wired in five places, and all five must agree
From the old `CLAUDE.md` and `AGENTS.md`. When a feature is added or changed, keep these in step, and after changing a feature's wiring, check that they agree:

1. the feature class in `com.darko.main.<author>.<featureName>`;
2. `src/main/java/com/darko/main/common/register/Register.java` (listener and/or command registration);
3. the `toggles` list in `src/main/java/com/darko/main/common/config/Config.java`;
4. `src/main/resources/plugin.yml` (the command and its permission);
5. `src/main/java/com/darko/main/common/reload/Reload.java`, only if the feature needs initialising on reload.

The feature reference `docs/FEATURES.md` lists each feature with these, so it changes with them (`brain/topics/feature-catalog.md`).

## How-to: add a new feature

1. **Create the class** under `src/main/java/com/darko/main/darko/<featureName>/`, implementing `Listener` and/or `CommandExecutor`, and `TabCompleter` if it needs tab completion.
2. **Respect the toggle.** A command returns early when its toggle is off, as `Hat` does (`src/main/java/com/darko/main/darko/hat/Hat.java`): `if (!getConfig().getBoolean("FeatureToggles.Hat")) return true;`. A listener is instead simply not registered when its toggle is off (step 3).
3. **Register it** in `Register.java`:
   - a listener with `registerEvents(new Xxx())` inside `registerEvents()`, inside the matching `APIs.isYyyFound()` block if it needs a soft-dependency;
   - a command with `getCommand("name").setExecutor(new Xxx())` inside `registerCommands()`, and `setTabCompleter(...)` if it has one.
4. **Declare the toggle** by adding its name to the `toggles` list in `Config.java`, so that it is created in the config with the default `true`.
5. **Declare the command and its permission** in `plugin.yml`, under `commands:`.
6. **Add any config values** the feature reads, as `if (!config.contains(...)) config.set(...)` blocks in `Config.configSetup()`.
7. **Add reload or init hooks** in `Reload.reload()` if the feature needs (re)initialising.
8. **A new soft-dependency plugin?** Add it to `softdepend` in `plugin.yml`, add its detection to `APIs`, and add the dependency to `pom.xml`.

## Config conventions

The packaged `src/main/resources/config.yml` is on purpose almost empty: an ASCII-art banner. The real config is generated and repaired at runtime by `Config.configSetup()`. On every load it adds any missing key with its default and logs `... not found in the config, creating it now`. **The source of truth for config defaults is `Config.java`, not `config.yml`.**

Player-facing messages live under `Messages.*`. They are defined in the `Messages` enum inside `Config.java` and sent with `Methods.sendConfigMessage(sender, "Messages.Xxx")`. Colour codes use `&`.

## The author packages are not groupings by function

The sub-packages `com.darko.main.darko`, `destro`, `teri` and `fairy` are per-author contributor namespaces. `darko` (also "Daki") is the primary author, with about 100 files; `destro`, `teri` and `fairy` are other contributors. A feature's purpose cannot be told from the package it lives in: find features by name, in `docs/FEATURES.md`. Shared infrastructure is in `com.darko.main.common`.

## Where to look first

| Task | Start here |
| --- | --- |
| Add or adjust a command or listener | `common/register/Register.java` and the feature's package |
| Add or change a config value or a player message | `common/config/Config.java` |
| Change the startup or reload order | `common/reload/Reload.java` |
| Add a logged event | a new subclass in `darko/logging/logs/`, then fire it from a listener (`brain/topics/logging.md`) |
| Detect a new dependency plugin | `common/API/APIs.java` |
| Which features, toggles, commands and permissions exist | `docs/FEATURES.md` |
