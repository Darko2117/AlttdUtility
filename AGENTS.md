# AGENTS.md

Guide for AI agents (and humans) working in this repository. This is the **canonical**
project guide. `CLAUDE.md` imports this file; `README.md` is the human landing page;
`docs/FEATURES.md` is the full catalog of every feature, toggle, command and permission.

Read this whole file before making changes — the "wire a feature in several places"
pattern below is the main thing that trips people (and models) up.

---

## What this project is

- A **Spigot/Paper Minecraft plugin** named **AlttdUtility** — a grab-bag of ~70 mostly
  independent utilities/features built for the *Altitude* ("Alttd") Minecraft server.
- **Java 17** (`maven.compiler.source/target = 17`), built with **Maven**.
- Targets **Paper API 1.21.7** (`api-version: 1.21.7`).
- Produces a single shaded JAR: **`target/AlttdUtility.jar`**.
- Main class: **`com.darko.main.AlttdUtility`**.
- Most features integrate with other server plugins (GriefPrevention, WorldGuard,
  LuckPerms, MyPet, CrazyCrates, mcMMO, FarmLimiter, PvPManager, CMI, VillagerShopUI,
  ProtocolLib, and an internal ChatPlugin/PlayerShops). **All are optional soft-dependencies.**

## Build / run / test

- **Build:** `mvn clean package` (the POM's `defaultGoal` is already `clean package`, so a
  bare `mvn` works too). Output is `target/AlttdUtility.jar`.
- **JDK:** compiles against source/target 17. A newer JDK works as long as it still accepts
  `--source/--target 17`.
- **Dependencies:** most resolve from the Maven repositories listed in `pom.xml`. **Six are
  local, `system`-scoped jars in `lib/`** (`MyPet`, `CMI`, `CrazyCrates`, `mcMMO`,
  `FarmLimiter`, `PlayerShops`). Do **not** delete `lib/` — the build needs those jars, and
  they are not in any remote repo.
- **Lombok** is used as an annotation processor (`@Getter`/`@Setter`). Your editor needs the
  Lombok plugin to resolve the generated getters/setters.
- **Tests:** there are **no automated tests** and no test framework configured. "Testing"
  means building the JAR and dropping it into a Paper 1.21.7 server's `plugins/` folder.
  Do not claim tests pass — there are none to run.

## Architecture & lifecycle — read this first

Entry point: `AlttdUtility` extends `JavaPlugin` ([src](src/main/java/com/darko/main/AlttdUtility.java)):

- `onLoad()` — sets the static singleton `instance`, connects the WorldGuard API, and
  registers custom WorldGuard flags. Flag registration **must** happen in `onLoad()`.
- `onEnable()` — calls `Reload.reload(ReloadType.ON_ENABLE)`.
- `onDisable()` — sets `Logging.isShuttingDown = true` and blocks the main thread until the
  async log-writer thread has drained its queue.

**Everything is orchestrated by `common/reload/Reload.reload()`**
([src](src/main/java/com/darko/main/common/reload/Reload.java)). It runs on enable **and**
on the `/alttdutilityreload` command, so it must stay idempotent. Order matters and is
documented with inline comments. Rough sequence:

1. `Methods.checkConfig()` — safely load the config; disable the plugin if it is malformed
   (this guards against silently wiping the user's config).
2. `Config.configSetup()` — self-healing config generation (see below).
3. `BukkitTasksCache.cancelRunningTasks()` — cancel previously scheduled repeating tasks
   before anything re-schedules them.
4. Logging init + rotation (`Logging.*`).
5. `APIs.APIConnect()` — detect which soft-dependency plugins are present.
6. `Register.registerEvents()` then `Register.registerCommands()` — wire listeners and
   commands based on config toggles **and** which APIs were found. `registerEvents()` starts
   with `HandlerList.unregisterAll(...)` so a reload re-registers cleanly.
7. Per-feature (re)initialisation: `SavedItem`, `Trapped`, `SpawnLimiter`, `TimedTips`,
   `IllegalItemCheck`, `BlockBlockPlace`, `Magnet`, `AprilFools`, `GodModeReminderCMI`,
   `Database`, etc.

Global helpers you will use constantly:

- `AlttdUtility.getInstance()` — the plugin singleton, used everywhere.
- `AlttdUtility.getInstance().getConfig()` — the single `FileConfiguration`; features read
  their own settings from it directly by string path.
- `common/API/APIs` — static `isXxxFound()` booleans. **Always gate soft-dependency code
  behind these** or you risk `NoClassDefFoundError` when that plugin isn't installed.
- `common/Methods` — shared static helpers (send config message, date strings,
  (de)serialize `ItemStack`, zip/gzip files, location↔string).
- `common/BukkitTasksCache` — register every repeating `BukkitTask` here so `reload` can
  cancel it.

## The feature pattern — how features are wired

A "feature" is a class under `com.darko.main.<author>.<featureName>` that is a `Listener`, a
`CommandExecutor`, or both. It is switched on by a boolean `FeatureToggles.<Name>` in the
config (default `true`) and, if it depends on another plugin, guarded by an
`APIs.isXxxFound()` check.

Adding or changing a feature usually means editing **several** files. This spread is the #1
source of friction — follow the checklist exactly.

### Checklist: add a new feature

1. **Create the class** under `src/main/java/com/darko/main/darko/<featureName>/` implementing
   `Listener` and/or `CommandExecutor` (+ `TabCompleter` if it needs tab completion).
2. **Respect the toggle.** For commands, return early if the toggle is off — see
   [`Hat.java`](src/main/java/com/darko/main/darko/hat/Hat.java):
   `if (!getConfig().getBoolean("FeatureToggles.Hat")) return true;`. Listeners are instead
   simply not registered when their toggle is off (step 3).
3. **Register it** in [`common/register/Register.java`](src/main/java/com/darko/main/common/register/Register.java):
   - Listeners → `registerEvents(new Xxx())` inside `registerEvents()`, placed inside the
     matching `APIs.isYyyFound()` block if it needs a soft-dependency.
   - Commands → `getCommand("name").setExecutor(new Xxx())` inside `registerCommands()`
     (add `setTabCompleter(...)` too if applicable).
4. **Declare the toggle** by adding its name to the `toggles` list in
   [`common/config/Config.java`](src/main/java/com/darko/main/common/config/Config.java) so it
   is created in the config with default `true`.
5. **Declare the command + permission** in
   [`src/main/resources/plugin.yml`](src/main/resources/plugin.yml) under `commands:`.
6. **Add any config values** the feature reads via `if (!config.contains(...)) config.set(...)`
   blocks in `Config.configSetup()`.
7. **Add reload/init hooks** in `Reload.reload()` if the feature needs (re)initialisation.
8. **New soft-dependency plugin?** Add it to `plugin.yml` `softdepend`, add detection in
   `APIs`, and add the dependency to `pom.xml`.

### Config conventions

- The packaged `src/main/resources/config.yml` is intentionally **almost empty** (just an
  ASCII-art banner). The real config is **generated and repaired at runtime** by
  `Config.configSetup()`: on every load it adds any missing keys with defaults and logs
  `... not found in the config, creating it now`. **The source of truth for config defaults is
  `Config.java`, not `config.yml`.**
- User-facing messages live under `Messages.*`, defined in the `Config.Messages` enum and sent
  with `Methods.sendConfigMessage(sender, "Messages.Xxx")`. Colour codes use `&`.

## Subsystems worth knowing

- **Logging** (`darko/logging`) — a home-grown file logger.
  - Each log type is a `Log` subclass in
    [`logging/logs/`](src/main/java/com/darko/main/darko/logging/logs/) that declares its
    columns via an ordered `LinkedHashMap` (see
    [`DroppedItemsLog.java`](src/main/java/com/darko/main/darko/logging/logs/DroppedItemsLog.java)).
  - Log types are discovered by **reflection** (`org.reflections` scans
    `com.darko.main.darko.logging.logs`), so **just creating a new `Log` subclass registers
    it**; `Config` then auto-creates its `Logging.<Name>.Enabled` / `.DaysOfLogsToKeep` keys.
  - Fire a log with:
    `XxxLog log = new XxxLog(); log.addArgumentValue(a); log.addArgumentValue(b); Logging.addToLogWriteQueue(log);`
  - Writing runs on a dedicated background thread. Files are per-day, gzip-compressed once the
    day rolls over, and deleted after N days. `/searchlogs` searches them.
- **Database** (`common/database/Database`) — optional **MySQL/JDBC** connection under the
  `Database.*` config keys. Connects asynchronously; on failure `connection` stays `null` and
  features must check for that. It creates its own tables on connect. Used by
  CustomCommandMacro, CommandOnJoin, FreezeMail, GodMode, SavedItems, VillagerShopLog, etc.
- **Flags** (`darko/flags`) — registers custom WorldGuard flags; set up in `onLoad()`.

## Directory / package layout

- `com.darko.main` — root package; the `AlttdUtility` main class.
- `com.darko.main.common` — shared infrastructure: `API/`, `config/`, `database/`, `register/`,
  `reload/`, plus `Methods`, `BukkitTasksCache`, `ConsoleColors`.
- `com.darko.main.{darko,destro,teri,fairy}` — the features themselves.
  **⚠ These sub-package names are per-author (contributor namespaces), NOT functional groupings.**
  `darko` (a.k.a. "Daki") is the primary author (~100 files); `destro`, `teri`, `fairy` are
  other contributors. Do not infer a feature's purpose from which of these it lives in — locate
  features by name (use `docs/FEATURES.md`).
- `src/main/resources/plugin.yml` — Bukkit plugin descriptor: name, main class, api-version,
  `softdepend`, and every command + its permission.
- `lib/` — local system-scoped dependency jars (see Build section).

## Conventions actually used here (match these, don't "modernize" unprompted)

- 4-space indentation, generous blank lines, braces on the same line.
- Heavy use of `static` methods and static state; features reach global state via
  `AlttdUtility.getInstance()`.
- Boxed primitives (`Integer`, `Boolean`, `Double`) are used even for locals and loop
  counters. Match the surrounding style rather than "fixing" it.
- Soft-dependency types are referenced directly but only ever reached **after** an
  `APIs.isXxxFound()` guard.
- `throwable.printStackTrace()` is the prevailing error-handling style.
- No dependency injection or framework beyond Bukkit + Lombok.

## Known quirks (don't blindly "fix" — some are load-bearing or intentional)

- `pom.xml` `groupId` is the literal string `groupId`, and the maven-shade
  `ManifestResourceTransformer` `mainClass` is `com.example.MainClass`. Both are placeholders
  and are **harmless** for a Bukkit plugin — Bukkit loads the class named in `plugin.yml`'s
  `main`, not the JAR manifest.
- `plugin.yml`: `version: 6.9 hehe`; the `prefixhistory` command block has a typo
  (`premission:` instead of `permission:`) and is **not** wired to any executor in `Register`
  (dead entry); `togglegc` is commented out although `ToggleGC` code exists.
- `META-INF/` at the repo root is empty/stray.
- The shipped `config.yml` is only a banner — do not look there for feature defaults.

## Where to look first for a given task

| Task | Start here |
| --- | --- |
| Add/adjust a command or listener | `common/register/Register.java` + the feature package |
| Add/change a config value or a user message | `common/config/Config.java` |
| Change startup / reload order | `common/reload/Reload.java` |
| Add a logged event | new subclass in `darko/logging/logs/`, then fire it from a listener |
| Detect a new dependency plugin | `common/API/APIs.java` |
| "What features / toggles / commands / permissions exist?" | [`docs/FEATURES.md`](docs/FEATURES.md) |

## Agent conventions for this repo

- **Never remove `lib/` jars or the `system`-scoped dependencies** — the build breaks without them.
- **Do not translate boxed primitives to primitives**, rename the author packages, or "flatten"
  the config-toggle pattern unless explicitly asked; those touch a lot of code and change behaviour.
- After changing feature wiring, sanity-check that all **five** places agree: the class,
  `Register`, `Config` toggle list, `plugin.yml`, and (if used) `Reload`.
- Prefer `mvn clean package` to verify a change compiles. There is nothing else to run.
- This plugin runs on a live server; treat behavioural changes conservatively and call out
  anything that alters gameplay, permissions, or data/logging formats.
