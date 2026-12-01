# AlttdUtility

A Spigot/Paper Minecraft plugin for the **Altitude ("Alttd")** server — a single plugin
bundling ~70 mostly independent utility features (commands, protections, limiters, loggers,
and integrations with other server plugins).

- **Platform:** Paper 1.21.7 (`api-version: 1.21.7`)
- **Language:** Java 17
- **Build tool:** Maven
- **Main class:** `com.darko.main.AlttdUtility`

> **Working on this repo with an AI agent?** Start with the project's Brain, [`brain/`](brain/README.md), whose
> [`map`](brain/map.md) leads to the architecture, the feature-wiring pattern, conventions, and known quirks, and
> [`docs/FEATURES.md`](docs/FEATURES.md) (the full feature/command/permission catalog).
> [`CLAUDE.md`](CLAUDE.md) loads the Brain for Claude Code; [`AGENTS.md`](AGENTS.md) points other AI tools at it.

## Building

```bash
mvn clean package
```

The shaded plugin JAR is written to `target/AlttdUtility.jar`.

Notes:

- Requires a JDK that accepts `--source/--target 17`.
- Most dependencies come from the Maven repositories declared in `pom.xml`. **Six are local,
  `system`-scoped jars in [`lib/`](lib/)** (`MyPet`, `CMI`, `CrazyCrates`, `mcMMO`,
  `FarmLimiter`, `PlayerShops`) — keep that folder; the build needs them.
- Lombok is used as an annotation processor; install the Lombok plugin in your IDE.

## Installing

1. Build (above) or grab `target/AlttdUtility.jar`.
2. Drop it into your Paper 1.21.7 server's `plugins/` folder.
3. Start the server once — the plugin **generates its own `config.yml`** on first load
   (see below) and prints which optional plugins it detected.
4. Optionally install any of the soft-dependency plugins to unlock the features that use them
   (GriefPrevention, WorldGuard, LuckPerms, MyPet, CrazyCrates, mcMMO, FarmLimiter, PvPManager,
   CMI, VillagerShopUI, ProtocolLib).

## Configuration

The bundled `src/main/resources/config.yml` is just a banner — the real configuration is
**generated and self-healed at runtime**: on every load the plugin adds any missing keys with
sensible defaults. Highlights:

- `FeatureToggles.*` — turn each feature on/off (all default to `true`).
- `Messages.*` — every player-facing message (supports `&` colour codes).
- `Logging.<Name>.Enabled` / `.DaysOfLogsToKeep` — per-log-type controls.
- `Database.*` — optional MySQL connection used by some features.
- Plus per-feature sections (`LavaSponge`, `SpawnLimiter`, `JoinLimiter`, `Trapped`,
  `IllegalItemCheck`, `CrazyCratesKeysLimiter`, `TimedTips`, `FindItem`, …).

Apply config changes without restarting with `/alttdutilityreload`.

The full, up-to-date list of features, their config toggles, commands and permissions is in
[`docs/FEATURES.md`](docs/FEATURES.md).

## Project layout

```
src/main/java/com/darko/main/
├── AlttdUtility.java          # plugin entry point (onLoad/onEnable/onDisable)
├── common/                    # shared infrastructure
│   ├── API/APIs.java          # soft-dependency detection (isXxxFound())
│   ├── config/Config.java     # runtime config generation + Messages enum
│   ├── database/Database.java # optional MySQL/JDBC
│   ├── register/Register.java # wires listeners + commands
│   ├── reload/Reload.java     # startup/reload orchestration
│   └── Methods.java           # shared static helpers
└── darko|destro|teri|fairy/   # the features (sub-packages are per-author, not by function)
src/main/resources/
├── plugin.yml                 # Bukkit descriptor: commands, permissions, softdepend
└── config.yml                 # banner only; defaults live in Config.java
lib/                           # local system-scoped dependency jars
```

For the architecture, lifecycle, and the exact steps to add a feature, see
[`brain/topics/lifecycle-and-reload.md`](brain/topics/lifecycle-and-reload.md) and [`brain/topics/feature-wiring.md`](brain/topics/feature-wiring.md).

## Contributing

There is no formal test suite; validate changes by building with `mvn clean package` and testing
on a Paper 1.21.7 server. Please keep the five wiring points (class, `Register`, `Config` toggle,
`plugin.yml`, `Reload`) in sync when adding or changing features, and match the existing code
style described in [`brain/topics/code-style.md`](brain/topics/code-style.md).
