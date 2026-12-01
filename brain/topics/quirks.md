---
read-when: Before "fixing" anything that looks wrong in `pom.xml` or `plugin.yml`, or wiring up a toggle or command that does nothing.
relates-to:
  - pom.xml
  - src/main/resources/plugin.yml
  - src/main/java/com/darko/main/common/config/Config.java
  - src/main/java/com/darko/main/common/register/Register.java
checked: 2026-12-01 21:24:04
---
# Known quirks

Things that look wrong and are left as they are, because some are load-bearing and the rest are harmless. Taken over on 2026-12-01 from the old `AGENTS.md` ("Known quirks"), written from 2026-07-06, and from the old `docs/open-questions.md`, checked on 2026-11-18 against `AGENTS.md`. Each quirk was seen again in the files named on 2026-12-01.

## The quirks

- **`pom.xml`:** the `groupId` is the literal string `groupId`, and the maven-shade `ManifestResourceTransformer`'s `mainClass` is `com.example.MainClass`. Both are placeholders and harmless for a Bukkit plugin: Bukkit loads the class named by `main` in `plugin.yml`, not the JAR's manifest.
- **`plugin.yml`:** `version: 6.9 hehe`.
- **`plugin.yml`:** the `prefixhistory` command block has a typo (`premission:` instead of `permission:`), and no executor for it is registered in `Register.java`, so it is a dead entry.
- **`plugin.yml`:** `togglegc` is commented out, although its code exists (`src/main/java/com/darko/main/darko/toggleGC/ToggleGC.java`).
- **`META-INF/`** at the top of the repository is an empty, stray folder. Git does not track it.
- **The shipped `config.yml`** is only a banner. Feature defaults are in `Config.java` (`brain/topics/feature-wiring.md`, "Config conventions").

## Finding: three config toggles switch nothing on

Seen in `docs/FEATURES.md` ("Config toggles with no active wiring", checked 2026-07-06 against the code at `2804dcb`) and again in the code on 2026-12-01. `Config.java` creates these `FeatureToggles` keys, but no active listener reads them:

- `BlockChorusFruitArrowBreakingOnPlot`: its class, `darko/chorusFruitOnPlot/ChorusFruitOnPlot.java`, is commented out whole, and so is its import in `Register.java`. `pom.xml` has the `PlotSquared-Core` dependency commented out, while `PlotSquared-Bukkit` stays, with Core excluded.
- `BlockSignEditIfShop`: named only in `Config.java`.
- `ToggleGCCommand`: read by `ToggleGC.java`, whose command is commented out in `plugin.yml`.

Treat them as inert unless they are wired up.

## Open question: clean up the quirks?
Open since 2026-07-06, waiting on the user's word; the user left it open on 2026-12-01. Whether to fix the quirks above in `pom.xml` and `plugin.yml`: the literal `groupId` and `com.example.MainClass`, the `version: 6.9 hehe`, the `prefixhistory` block's typo and missing executor, and the commented-out `togglegc`. None is fixed yet, because some are load-bearing or harmless, and the plugin runs on a live server.
