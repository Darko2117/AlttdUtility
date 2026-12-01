---
read-when: Before changing the plugin's startup, shutdown or reload, the soft-dependency checks, repeating tasks, the database or the WorldGuard flags.
relates-to:
  - src/main/java/com/darko/main/AlttdUtility.java
  - src/main/java/com/darko/main/common/
  - src/main/java/com/darko/main/darko/flags/
checked: 2026-12-01 21:24:04
---
# Lifecycle, reload and the shared helpers

How the plugin starts, reloads and stops, and the shared pieces every feature leans on. Taken over on 2026-12-01 from the old `AGENTS.md` ("Architecture & lifecycle", "Subsystems worth knowing"), written from 2026-07-06 with no line saying when it was checked. Its main claims were read against the code at `2804dcb` on 2026-12-01, and one was corrected (the users of the database).

## Startup and shutdown

The entry point is `AlttdUtility`, which extends `JavaPlugin` (`src/main/java/com/darko/main/AlttdUtility.java`).

- `onLoad()` sets the static singleton `instance`, connects the WorldGuard API and, when WorldGuard is found, registers the custom WorldGuard flags (`darko/flags/Flags`). Flag registration **must** happen in `onLoad()`.
- `onEnable()` calls `Reload.reload(ReloadType.ON_ENABLE)`.
- `onDisable()` sets `Logging.isShuttingDown = true` and blocks the main thread until the background log writer has drained its queue (`brain/topics/logging.md`).

## Rule: `Reload.reload()` must stay idempotent, and its order matters

Everything is orchestrated by `Reload.reload()` (`src/main/java/com/darko/main/common/reload/Reload.java`). It runs on enable **and** on the `/alttdutilityreload` command, so running it twice must be safe. The order is documented by inline comments in that file. Roughly:

1. `Methods.checkConfig()` loads the config safely and disables the plugin if the config is malformed. This guards against silently wiping the server's config.
2. `Config.configSetup()` generates and repairs the config (`brain/topics/feature-wiring.md`, "Config conventions").
3. `BukkitTasksCache.cancelRunningTasks()` cancels the repeating tasks scheduled before, ahead of anything that schedules them again.
4. Logging is set up and its files are rotated (`Logging.*`).
5. `APIs.APIConnect()` detects which soft-dependency plugins are present.
6. `Register.registerEvents()`, then `Register.registerCommands()`, wire listeners and commands by the config toggles **and** by which APIs were found. `registerEvents()` starts with `HandlerList.unregisterAll(...)`, so a reload registers everything again cleanly.
7. Each feature that needs it is (re)initialised: `SavedItem`, `Trapped`, `SpawnLimiter`, `TimedTips`, `IllegalItemCheck`, `BlockBlockPlace`, `Magnet`, `AprilFools`, `GodModeReminderCMI`, `Database`, and others.

## The shared helpers

- `AlttdUtility.getInstance()`: the plugin singleton, used everywhere.
- `AlttdUtility.getInstance().getConfig()`: the one `FileConfiguration`. Features read their own settings from it directly, by string path.
- `common/API/APIs`: static `isXxxFound()` booleans, one per soft-dependency.
- `common/Methods`: shared static helpers (sending a config message, date strings, (de)serialising an `ItemStack`, compressing and uncompressing files, location to and from a string).
- `common/BukkitTasksCache`: the register of repeating `BukkitTask`s.

## Rule: gate every soft-dependency behind its `APIs.isXxxFound()` check
From the old `AGENTS.md`. Every other plugin the features use is an optional soft-dependency. Code that touches one runs only after its `APIs.isXxxFound()` check, or the plugin risks a `NoClassDefFoundError` on a server where that plugin is not installed.

## Rule: register every repeating task in `BukkitTasksCache`
From the old `AGENTS.md`. `reload` can cancel only the tasks registered there (`BukkitTasksCache.addTask`); one left out keeps running beside its new copy after each reload.

## The database

`common/database/Database` is an optional MySQL/JDBC connection, set by the `Database.*` config keys. It connects asynchronously and creates its own tables on connect. When the connection fails, `connection` stays `null`, and every feature that uses it must check for that.

Its users, by a search of the code on 2026-12-01: `AutoFix`, `BalStatsCommand`, `CommandOnJoin`, `CustomCommandMacroCommand`, `DatabaseMoneyLog`, `DatabaseVillagerShopLog`, `FreezeMail` and `FreezeMailPlayerListener`, `GodMode`, `ItemPickup`, `Magnet` and `PetGodMode`. The old `AGENTS.md` also named SavedItems, which keeps its items in the config instead.

## The WorldGuard flags

`darko/flags/Flags` registers the plugin's custom WorldGuard flags. It is set up in `onLoad()` (see above).
