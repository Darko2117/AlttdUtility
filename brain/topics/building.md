---
read-when: Before building the plugin, changing `pom.xml` or `lib/`, or claiming that a change works.
relates-to:
  - pom.xml
  - lib/
checked: 2026-12-01 21:24:04
---
# Building and testing

How the plugin is built, and what counts as testing it. Taken over on 2026-12-01 from the old `AGENTS.md` ("Build / run / test", "Agent conventions") and the old `CLAUDE.md` ("Quick reference"), both written from 2026-07-06 with no line saying when they were checked, and read against `pom.xml` and `lib/` the same day. `README.md`'s "Building" and "Installing" hold the steps for the plugin's users; this page keeps what they do not say.

## The build

`mvn clean package` builds the shaded plugin JAR, `target/AlttdUtility.jar`. A bare `mvn` does the same, because `clean package` is the POM's `defaultGoal` (`pom.xml`). The code compiles for Java 17 (`maven.compiler.source` and `target` in `pom.xml`); a newer JDK works as long as it still accepts `--source/--target 17`. The plugin targets Paper API 1.21.7.

Lombok runs as an annotation processor (`@Getter`/`@Setter`) and is required. An editor needs the Lombok plugin to resolve the generated getters and setters.

## Rule: never remove the jars in `lib/` or the `system`-scoped dependencies
From the old `AGENTS.md`. Most dependencies resolve from the Maven repositories in `pom.xml`, but six are local, `system`-scoped jars in `lib/`: `MyPet`, `CMI`, `CrazyCrates`, `mcMMO`, `FarmLimiter` and `PlayerShops`. They are in no remote repository, so the build breaks without them.

`lib/` also holds `LiteFlags.jar`, which neither `pom.xml` nor the code names (seen on 2026-12-01). Keep it all the same: why it is there is not known.

## Rule: there are no tests, so never claim that tests pass
From the old `AGENTS.md` and `CLAUDE.md`. The project has no automated tests and no test framework. A change is verified by building it with `mvn clean package`; there is nothing else to run. Testing the behaviour means dropping the JAR into a Paper 1.21.7 server's `plugins/` folder, which needs a running Paper server.
