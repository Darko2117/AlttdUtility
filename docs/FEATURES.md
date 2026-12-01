# Feature catalog

> Checked 2026-07-06 against the code at `2804dcb`, when it was written

Every feature in AlttdUtility, cross-referenced with its **config toggle**, **command**,
**permission**, **required soft-dependency**, and **source class**. This is assembled from
`common/register/Register.java`, `common/config/Config.java`, and `plugin.yml` — the three
places that must agree for a feature to work.

- **Config toggle:** the `FeatureToggles.<Name>` key (all default `true`). Toggle off to
  disable. Changes apply on `/alttdutilityreload`.
- **Requires:** the optional plugin that must be installed, detected via `APIs.isXxxFound()`.
  "—" means no external plugin needed.
- All permissions are declared in [`plugin.yml`](../src/main/resources/plugin.yml).
- Descriptions are concise summaries; read the class for exact behaviour.

> When editing a feature, keep the class, `Register`, the `Config` toggle list, `plugin.yml`,
> and (if used) `Reload` in sync. See [`../brain/topics/feature-wiring.md`](../brain/topics/feature-wiring.md).

---

## Commands

| Command | Permission | Config toggle | Requires | Class | Description |
| --- | --- | --- | --- | --- | --- |
| `/hat` | `utility.hat` | `Hat` | — | `darko/hat/Hat` | Move held item to/from the helmet slot. |
| `/servermsg` | `utility.servermsg` | `ServerMsgCommand` | — | `darko/servermsg/Servermsg` | Broadcast a message to a player or permission node. |
| `/autofix` | `utility.autofix` | `AutofixCommand` | — | `darko/autofix/AutoFix` | Toggle auto-repair of items. |
| `/blockitempickup` | `utility.blockitempickup` | `ItemPickupCommand` | — | `darko/itemPickup/ItemPickup` | Toggle blocking your own item pickups. |
| `/list` | `utility.list` | `PlayerListCommand` | — | `darko/playerList/PlayerList` | List online players grouped by rank (`ListGroups`). |
| `/crash` | `utility.crash` | `CrashCommand` | — | `darko/crash/Crash` | Force-crash a target player's client. |
| `/searchlogs` | `utility.searchlogs` | `SearchNormalLogsCommand`, `SearchSpecialLogsCommand`, `SearchAdditionalLogsCommand` | — | `darko/logging/LoggingSearch` | Search the plugin's log files (normal/special/additional modes). |
| `/invisitemframes` | `utility.invisitemframes` | `InvisibleItemFramesCommand` | — | `darko/invisibleItemFrame/InvisibleItemFrame` | Make item frames invisible. |
| `/rebootwhitelist` | `utility.rebootwhitelist` | `RebootWhitelist` | — | `darko/rebootWhitelist/RebootWhitelist` | Toggle reboot whitelist (kicks non-whitelisted players). |
| `/sit` | `utility.sit` | `Sit` | — | `darko/sit/Sit` | Sit on blocks/stairs. |
| `/commandonjoin` | `utility.commandonjoin` | `CommandOnJoin` | — | `darko/commandOnJoin/CommandOnJoin` | Queue a command to run when a player next joins. |
| `/ccm` | `utility.ccm` | `CustomCommandMacroCommand` | — | `darko/customCommandMacro/CustomCommandMacroCommand` | Create/edit/remove custom command macros. |
| `/godmode` | `utility.godmode` | `GodModeCommand` | — | `darko/godMode/GodMode` | Toggle invulnerability. |
| `/trapped` | `utility.trapped` | `TrappedCommand` | — | `darko/trapped/Trapped` | Self-rescue: runs a configured teleport command on a cooldown. |
| `/tppunch` | `utility.tppunch` | `TPPunchCommand` | — | `darko/tpPunch/TPPunch` | Teleport the next entity you punch to given coords. |
| `/commandusage` | `utility.commandusage` | `CommandUsageCommand` | — | `darko/logging/commandUsage/CommandUsage` | Report a player's command usage over N days (from logs). |
| `/saveitem` | `utility.saveitem` | `SaveItemCommand` | — | `darko/savedItems/SaveItem` | Save the held item to a stored library with an ID. |
| `/viewsaveditems` | `utility.viewsaveditems` | `ViewSavedItemsCommand` | — | `darko/savedItems/ViewSavedItems` | Browse saved items. |
| `/magnet` | `utility.magnet` | `MagnetCommand` | — | `darko/magnet/Magnet` | Toggle pulling nearby dropped items to you. |
| `/finditem` | `utility.finditem` | `FindItemCommand` | — | `darko/finditem/FindItem` | Locate nearby containers holding a given item. |
| `/balstats` | `utility.balstats` | `BalStatsCommand` | — | `darko/balanceStats/balStats/BalStatsCommand` | Economy/balance statistics. |
| `/kickfrombungee` | `utility.kickfrombungee` | `KickFromBungeeCommand` | — | `destro/kickFromBungee/KickFromBungeeCommand` | Kick a player across the BungeeCord network. |
| `/freezemail` | `utility.freezemail` | `FreezeMail` | WorldGuard (listener) | `teri/FreezeMail/FreezeMail` | Send a mandatory "freeze" message a player must acknowledge. |
| `/alttdutilityreload` | `utility.alttdutilityreload` | *(always on)* | — | `darko/reloadCommand/ReloadCommand` | Re-run `Reload.reload()` (reload config + re-register). |
| `/cooldown` | `utility.cooldown` | `CooldownCommand` | LuckPerms | `darko/cooldown/Cooldown` | Manage per-permission command cooldowns. |
| `/togglescruff` | `utility.togglescruff` | `ToggleScruffCommand` | LuckPerms | `darko/toggleScruff/ToggleScruff` | Toggle a cosmetic ("scruff") permission/state. |
| `/setprefix` | `utility.setprefix` | `SetPrefixCommand` | LuckPerms | `darko/prefixes/SetPrefix` | Set a player's chat prefix. |
| `/removeprefix` | `utility.removeprefix` | `RemovePrefixCommand` | LuckPerms | `darko/prefixes/RemovePrefix` | Remove a player's chat prefix. |
| `/petgodmode` | `utility.petgodmode` | `PetGodModeCommand` | MyPet | `darko/petGodMode/PetGodMode` | Toggle invulnerability for a MyPet pet. |
| `/claimpatrol` | `utility.claimpatrol` | `ClaimPatrolCommand` | GriefPrevention | `darko/claimPatrol/ClaimPatrol` | Teleport-tour a player's claims. |

**Declared but not wired:** `plugin.yml` also declares `prefixhistory` (with a typo,
`premission:`) but no executor is registered for it, and `togglegc` is commented out. See
"Known quirks" in [`../brain/topics/quirks.md`](../brain/topics/quirks.md).

---

## Passive features (listeners)

Registered by `Register.registerEvents()` when their toggle is on and (where noted) the
required plugin is present.

### No external plugin required

| Config toggle | Class | Description |
| --- | --- | --- |
| `BlockOfflinePay` | `darko/offlinePay/onPayCommand` | Block `/pay` to offline players. |
| `SpawnLimiter` | `darko/spawnLimiter/SpawnLimiter` | Limit mob spawns (e.g. iron golems) by radius/time/count (`SpawnLimiter.*`). |
| `DeathMessage` | `darko/deathMessage/DeathMessage` | Show a `/dback` hint on death. |
| `ChatAtPlayers` | `darko/atPlayers/NameInChatNotification` | Notify players when @-mentioned in chat. |
| `InvisibleItemFrames` | `darko/invisibleItemFrame/InvisibleItemFrame` | Passive side of invisible item frames. |
| `RebootWhitelist` | `darko/rebootWhitelist/RebootWhitelist` | Enforce the reboot whitelist. |
| `LavaSponge` | `darko/lavaSponge/LavaSponge` | Sponges absorb nearby lava (claim/region-aware), with particles. |
| `Sit` | `darko/sit/Sit` | Seat handling for `/sit`. |
| `CommandOnJoin` | `darko/commandOnJoin/CommandOnJoin` | Run queued commands on join. |
| `GodModeCommand` | `darko/godMode/GodMode` | God-mode damage cancellation. |
| `TrappedCommand` | `darko/trapped/Trapped` | Backing listener for `/trapped`. |
| `TPPunchCommand` | `darko/tpPunch/TPPunch` | Backing listener for `/tppunch`. |
| `AutofixCommand` | `darko/autofix/AutoFix` | Auto-repair items when enabled. |
| `ItemPickupCommand` | `darko/itemPickup/ItemPickup` | Enforce per-player pickup blocking. |
| `JoinLimiter` | `darko/joinLimiter/JoinLimiter` | Rate-limit repeated rejoins (`JoinLimiter.*`). |
| `BlockedBlocks` | `darko/blockBlockPlace/BlockBlockPlace` | Prevent placing configured blocks (`BlockBlockPlace.BlockedBlocks`). |
| `IllegalItemCheck` | `darko/illegalItemCheck/IllegalItemCheck` | Detect/replace illegal items (`IllegalItemCheck.*`). |
| `CustomCommandMacroCommand` | `darko/customCommandMacro/CustomCommandMacroCommand` | Backing listener for macros. |
| `InvsaveOnPlayerQuit` | `darko/invsaveOnPlayerQuit/InvsaveOnPlayerQuit` | Snapshot inventory on quit. |
| `MagnetCommand` | `darko/magnet/Magnet` | Item-magnet effect when enabled. |
| `CancelItemFrameRotation` | `darko/cancelItemFrameRotation/CancelItemFrameRotation` | Prevent rotating items in item frames. |
| `GlowBerryEffect` | `fairy/GlowBerryEffect` | Glow effect from glow berries (`GlowBerryEffectDuration`). |

### Requires GriefPrevention

| Config toggle | Class | Description |
| --- | --- | --- |
| `UnclaimAnimalWithLead` | `destro/tamedexpire/onEntityInteractWithLead` | Lead-based un-claiming of tamed animals. |
| `BlockRaidsInClaimWithoutAccessTrust` | `destro/claimraids/RaidListener` | Block raids inside claims without access trust. |
| `BlockAnimalDamageInClaimWithoutTrust` | `destro/claimanimals/DamageListener` | Protect claimed animals from untrusted damage. |
| `AllowNamedPublicChests` | `destro/griefprevention/PublicChests` | Allow public access to specially-named chests. |
| `AllowNamedPublicVillagers` | `destro/griefprevention/PublicTraders` | Allow public trading with specially-named villagers. |
| `ProtectTNTArrowDamage` | `destro/griefprevention/TNTProtection` | Protect claims from TNT/arrow damage. |
| `NamedMobClaimDamageProtection` | `darko/namedMobClaimDamage/NamedMobClaimDamage` | Protect specially-named mobs in claims (`NamedMobClaimDamage.Names`). |
| `BlockRavagerDestroyingBlocksInClaim` | `darko/ravagerInClaim/RavagerInClaim` | Stop ravagers breaking blocks in claims. |
| `BlockEggThrowingInClaimsWithoutTrust` | `darko/eggThrowingInClaims/EggThrowingInClaims` | Block throwing eggs in claims without trust. |
| `BlockChorusFruitArrowBreakingInClaim` | `darko/chorusFruitInClaim/ChorusFruitInClaim` | Stop arrows breaking chorus fruit in claims. |
| `BlockWitherBlockAndEntityDamageOutsideClaim` | `darko/witherOutsideClaim/WitherOutsideClaim` | Limit wither damage outside claims. |
| `NumberOfClaimsLimiter` | `darko/numberOfClaimsLimiter/NumberOfClaimsLimiter` | Cap the number of claims a player may own. |

### Requires other plugins

| Config toggle | Class | Requires | Description |
| --- | --- | --- | --- |
| `BlockPetPickupInClaimWithoutContainerTrust` | `destro/petpickup/PetPickupListener` | MyPet | Block picking up pets in claims without container trust. |
| `CrazyCratesKeysLimiter` | `teri/CrazyCratesKeysLimiter/CrazyCratesKeysLimiter` | CrazyCrates | Cap stored crate keys per crate (`CrazyCratesKeysLimiter.*`). |
| `CustomWorldGuardFlags` | `darko/flags/Flags` | WorldGuard | Register + enforce custom WorldGuard flags. |
| `FreezeMail` | `teri/FreezeMail/FreezeMailPlayerListener` | WorldGuard | Freeze players until they acknowledge freeze-mail. |
| `PreventNoPvPFishing` | `destro/pvpFishing/PvPFishing` | PvPManager | Prevent hooking players who have PvP off. |
| `DisablePvpOnLeave` | `darko/disablePvpOnLeave/DisablePvpOnLeave` | PvPManager | Disable a player's PvP flag on leave. |
| `PreventChannelingWhenPvPOff` | `darko/preventChannelingWhenPvPOff/PreventChannelingWhenPvPOff` | PvPManager | Block the Channeling trident when PvP is off. |
| `JoinNotifications` | `darko/joinNotifications/CMIJoinNotifications` | CMI | Custom join/leave notifications via CMI. |
| `GodModeReminder` | `fairy/GodModeReminderCMI` | CMI | Periodically remind players god mode is on (`GodModeReminderDelay`). |
| `DatabaseVillagerShopLog` | `darko/balanceStats/databaseLogs/DatabaseVillagerShopLog` | VillagerShopUI + DB | Log villager-shop transactions to the database. |
| `StorePetOnPVP` | `darko/storepetonpvp/StorePetOnPVP` | PvPManager **and** MyPet | Auto-store a player's pet when PvP is enabled. |

### Always registered when the plugin is present (no toggle)

These loggers auto-register whenever their plugin is detected: `LoggingMyPet` (MyPet),
`LoggingCrazyCrates` (CrazyCrates), `LoggingGriefPrevention` (GriefPrevention),
`LoggingFarmLimiter` (FarmLimiter), `LoggingVillagerShopUI` (VillagerShopUI),
`LoggingPlayerShops` (PlayerShops), `LoggingChatPlugin` (ChatPlugin). `Database` and
`LoggingNoAPI` are always registered.

### Config toggles with no active wiring

These `FeatureToggles` keys are created in config but currently have **no active listener**
(commented out or dependent on a disabled dependency): `BlockChorusFruitArrowBreakingOnPlot`
(PlotSquared dependency is commented out in `pom.xml`), `BlockSignEditIfShop`,
`ToggleGCCommand` (command commented out in `plugin.yml`). Treat them as inert unless you wire
them up.

---

## Logging

The logging subsystem writes tab-delimited daily files under the plugin's data folder
(`logs/`, rotated into `compressed-logs/`, searchable via `/searchlogs`, output to
`search-output/`). Each log type is a `Log` subclass discovered by reflection, and each gets
`Logging.<Name>.Enabled` and `Logging.<Name>.DaysOfLogsToKeep` config keys automatically.

Log types (classes in [`darko/logging/logs/`](../src/main/java/com/darko/main/darko/logging/logs/)):

`ChatWithLocationLog`, `ClaimsCreatedLog`, `ClaimsDeletedLog`, `ClaimsExpiredLog`,
`ClaimsResizedLog`, `CommandsWithLocationLog`, `CratePrizesLog`, `DroppedItemsLog`,
`DroppedItemsOnDeathLog`, `EggsThrownLog`, `FarmLimiterLog`, `IllegalItemsLog`,
`ItemsBrokenLog`, `ItemsDespawnedLog`, `ItemsDestroyedLog`, `ItemsPlacedInItemFramesLog`,
`ItemsTakenOutOfItemFramesLog`, `LeadUsageLog`, `LightningStrikesLog`, `MCMMORepairUseLog`,
`MinecartsDestroyedLog`, `MountingLog`, `MyPetItemPickupLog`, `NicknamesLog`,
`PickedUpItemsLog`, `PlayerLocationLog`, `ShopTransactionsLog`, `SpawnLimiterLog`,
`TridentsLog`, `UIClicksLog`, `VillagerShopUILog`.

`AdditionalLogs` (in config) lets `/searchlogs` also search external log files (e.g. CMI's
money log) by name and path.

---

## Config sections reference

Beyond `FeatureToggles.*` and `Messages.*`, `Config.configSetup()` generates these sections
(defaults in [`common/config/Config.java`](../src/main/java/com/darko/main/common/config/Config.java)):

`LavaSponge`, `CooldownCommandPermissions`, `ListGroups`, `PrefixAvailableGroups`,
`SpawnLimiter`, `Logging.*`, `SearchLogs`, `Database`, `RebootWhitelist`, `NamedMobClaimDamage`,
`AdditionalLogs`, `TimedTips`, `Trapped`, `JoinLimiter`, `BlockBlockPlace`,
`IllegalItemCheckWhitelistedWorlds`, `IllegalItemCheck`, `CrazyCratesKeysLimiter`,
`CustomCommandMacro`, `SavedItems`, `FindItem`, `GlowBerryEffectDuration`, `GodModeReminderDelay`.
