# Combat Tracker

A lightweight World of Warcraft addon that tracks combat statistics and provides detailed fight analysis.

## Description

Combat Tracker monitors your combat encounters and records detailed statistics for each fight. It tracks damage dealt, healing done, deaths, kills, and combat duration, giving you insight into your combat performance throughout your play session.

## Features

- 🎯 **Real-time Combat Detection**: Instantly notifies when entering or leaving combat
- 📊 **Detailed Combat Statistics**: Tracks damage, healing, kills, deaths, and duration for each fight
- 📈 **Session Analytics**: View aggregate statistics across all fights in your session
- 💬 **Chat Notifications**: Clean, color-coded messages in your chat window
- ⌨️ **Slash Commands**: Easy access to session statistics via `/ct` commands
- 🎮 **Multi-Version Support**: Compatible with both Retail and Classic WoW
- ⚡ **Lightweight**: Minimal performance impact with efficient event handling

## Installation

### Manual Installation

1. Download the latest release
2. Extract the `CombatTracker` folder
3. Place it in your WoW AddOns directory:
   - **Retail**: `World of Warcraft\_retail_\Interface\AddOns\`
   - **Classic**: `World of Warcraft\_classic_\Interface\AddOns\`
   - **WoW Forever**: `World of Warcraft\_forever_\Interface\AddOns\`
4. Restart WoW or reload your UI (`/reload`)

The addon includes `CombatTracker_Forever.toc` so the `_forever_` client selects
its dedicated interface declaration while sharing the same Lua files.

## Usage

### Automatic Fight Tracking

The addon works automatically once installed. After each combat encounter, you'll see a summary:

- **On Login/Reload**: `[Combat Tracker] Addon files loaded.`
- **Combat Start**: `[Combat Tracker] Combat started`
- **Combat End**: Individual fight statistics including duration, damage, healing, deaths, and kills

### Slash Commands

- `/ct` - Display available commands
- `/ct sessionstats` - Show aggregate statistics for all fights in the current session

### Combat Statistics Tracked

Each fight records:
- **Duration**: How long the combat lasted (in seconds)
- **Damage**: Total damage you dealt during the fight
- **Healing**: Total healing you performed during the fight
- **Deaths**: Number of times you died
- **Kills**: Number of enemies you killed

### Session Summary

Use `/ct sessionstats` to view:
- Total number of fights
- Cumulative totals for damage, healing, deaths, and kills
- Average damage, healing, and duration per fight

## Compatibility

- **Retail WoW**: Interface 120001 (The War Within)
- **Classic WoW**: Interface 11508
- **WoW Forever**: Interface 16001

## Development

### File Structure

```
CombatTracker/
├── Core.lua           # Core initialization and logging functions
├── Events.lua         # Event registration and handling
├── Combat.lua         # Combat tracking and statistics logic
├── Commands.lua       # Slash command handling
├── CombatTracker.toc          # Retail and Classic metadata
└── CombatTracker_Forever.toc  # WoW Forever metadata
```

### Events Used

- `ADDON_LOADED` - Fires when the addon is loaded
- `PLAYER_REGEN_DISABLED` - Fires when entering combat
- `PLAYER_REGEN_ENABLED` - Fires when leaving combat
- `COMBAT_LOG_EVENT_UNFILTERED` - Fires for all combat log events (used to track damage, healing, deaths, and kills)

### Automated Tests

The addon targets Lua 5.1. The test suite uses a small dependency-free runner and
mocked World of Warcraft globals, so it does not require a game client.

From the repository root, check syntax and run the focused suite:

```sh
find CombatTracker tests -name '*.lua' -exec luac5.1 -p {} \;
lua5.1 tests/run.lua
```

To run the same syntax checks and test suite in a lightweight, isolated Alpine
Linux environment, install Docker Desktop and use the PowerShell runner:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\run-tests.ps1
```

The runner builds the repository's `Dockerfile`, installs only the Alpine
`lua5.1` package, and reports the test result to the terminal. No host Lua
installation or project dependencies are required.

On systems where the Lua 5.1 binaries are named `luac` and `lua`, substitute
those names. Tests also run automatically in GitHub Actions for pushes and pull
requests.

### Manual In-Game Matrix

Automated tests cannot verify game-client event delivery or display behavior.
Before a release, run these checks in every supported client:

| Scenario | Expected result |
|---|---|
| Load or reload the addon | `[Combat Tracker] Addon files loaded.` appears once |
| Enter and leave combat | One fight is created and its summary reports a non-negative duration |
| Cast damaging and healing spells | The player-attributed totals change by the controlled amounts |
| Die and end combat | The completed fight reports the player death |
| Land a player-sourced kill | The completed fight increments its kill total |
| Run `/ct sessionstats` before and after a fight | The empty state is reported first, then completed-fight totals are shown |

Record the WoW client and interface version with each result. Repeat the matrix
for each Retail and Classic version claimed in `CombatTracker.toc`.

### Architecture

The addon uses a modular architecture:
- **Core.lua**: Defines the main `CombatTracker` table, session data structure, and logging functions (`LogMessage`, `LogCurrentFight`, `LogSessionStats`, `LogSummary`)
- **Events.lua**: Registers WoW events and routes them to appropriate handler functions
- **Combat.lua**: Implements combat logic including `StartCombat`, `EndCombat`, and `HandleCombatLogEvent`
- **Commands.lua**: Defines slash commands for user interaction

## Future Enhancements

Potential features for future versions:
- SavedVariables for persistent data across sessions
- Configurable notification styles
- More detailed combat log analysis (specific abilities, targets)
- Export functionality for fight data
- Graphical UI for statistics viewing

## Author

**Beforeguard**

## Version

1.0.0

## License

Feel free to modify and distribute this addon as needed.

---

*For bugs, suggestions, or contributions, please open an issue or pull request on the repository.*
