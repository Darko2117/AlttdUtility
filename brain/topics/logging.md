---
read-when: Before adding a log type, firing a log, or changing how logs are written, rotated or searched.
relates-to:
  - src/main/java/com/darko/main/darko/logging/
checked: 2026-12-01 21:24:04
---
# The logging subsystem

The plugin's home-grown file logger (`src/main/java/com/darko/main/darko/logging/`). Taken over on 2026-12-01 from the old `AGENTS.md` ("Subsystems worth knowing"), written from 2026-07-06 with no line saying when it was checked. The list of log types, the folders and the config keys are in `docs/FEATURES.md`, "Logging".

## How a log type is made

Each log type is a `Log` subclass in `darko/logging/logs/`, which declares its columns in an ordered `LinkedHashMap` (see `src/main/java/com/darko/main/darko/logging/logs/DroppedItemsLog.java`).

Log types are discovered by **reflection**: `org.reflections` scans `com.darko.main.darko.logging.logs` (`Logging.java`). So **creating a new `Log` subclass is all it takes to register it**, and `Config` then creates its `Logging.<Name>.Enabled` and `.DaysOfLogsToKeep` keys by itself.

## How-to: fire a log

```java
XxxLog log = new XxxLog();
log.addArgumentValue(a);
log.addArgumentValue(b);
Logging.addToLogWriteQueue(log);
```

## How the files are written

Writing runs on a dedicated background thread. The files are one per day, gzip-compressed once the day rolls over, and deleted after the configured number of days. `/searchlogs` searches them. On shutdown, `onDisable()` waits for this thread to drain its queue (`brain/topics/lifecycle-and-reload.md`).
