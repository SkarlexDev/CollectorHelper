# CollectorHelper

CollectorHelper helps you track and collect merchant items, recipes, appearances, and raid-finder progress. The main interface is a resizable dashboard with collection tools, a character-based Recipe Journal, preferences, and release notes.

[![Join us on Discord](https://img.shields.io/badge/Discord-Join%20the%20community-5865F2?logo=discord&logoColor=white)](https://discord.gg/bPewYaEgnV)

## Features

### Dashboard

- Open the dashboard with `/ch` or `/ch panel`.
- Browse Overview, Collection Tools, Recipe Journal, Preferences, and What's New.
- Resize the dashboard; its dimensions are saved automatically.
- See collection counts for recipes, Auction House items, and tracked raid-finder wings.
- Follow the Latest changes shortcut to release notes for the current addon version.
- Use a consistent shared SKLib theme with clearer typography across the dashboard and merchant controls.

### Merchant helper

When you open a supported merchant, CollectorHelper can hide collectibles you already own and show a companion panel with item costs and collection actions.

- Review remaining gold and currency costs for merchant items.
- Use **Buy all** to purchase eligible items you can afford.
- Toggle whether collected items are hidden.
- Open the tracked Auction House list from **AH track**.
- Expand the Housing controls and set the duplicate purchase count when applicable.
- Collapse or reopen the cost panel with the compact tab beside the merchant tabs.

### Collection preferences

Preferences are available from the dashboard or with `/ch options`. Changes are saved automatically.

- **Hide collected items** controls whether already-owned items are hidden in merchant lists.
- **Soft collection** treats another known source for a transmog appearance as collected when checking merchant variants. It does not unlock appearances or change recipe and Housing tracking.
- **Merchant cost panel** shows or hides the companion merchant panel.
- **Minimap button** shows or hides the launcher. Drag it to reposition; left-click opens the dashboard and right-click opens Preferences.

### Auction House list

Open the tracked-item list with `/ch ah` or from the merchant's **AH track** action. Click an item row to send its item link to chat. To remove an entry, hold **Alt** and click its clear button.

### Recipe Journal

Open the character-based journal with `/ch recipe` or from Collection Tools. Select a character to review tracked profession progress and recipe data. Recipe tracking excludes Fishing and Archaeology. The journal's delete action removes the selected character's stored recipe data.

### Looking For Raid tracking

When you speak with a supported raid NPC, CollectorHelper adds progress to the relevant wing options in the gossip window. Hover over a wing to see its bosses; available encounter progress and collected-wing status are shown alongside the wing name.

The dashboard's **LFR data** page organizes supported raids into rows by expansion, with wing completion summaries and shortcuts to jump between expansions. Use the expansion's **WP** button to navigate to its LFR NPC with CollectorHelper's custom minimap and world-map markers. The active waypoint stays selected when you change zones or maps; direct guidance appears where map coordinates can be translated. This is not terrain-aware pathfinding.

### Version notifications

At login, CollectorHelper announces its version once to your current party or raid and, if you are in one, your guild. It can detect a newer version when another online member using CollectorHelper announces theirs; guild members do not need to be nearby. With no group or guild, in-game version checking is unavailable. At most one update alert is shown per session. Updates must be installed manually from [CurseForge](https://www.curseforge.com/wow/addons/collectorhelper).

## Getting started

1. Type `/ch` to open the dashboard and explore Collection Tools and Preferences.
2. Visit a supported merchant to review collection status, costs, and available actions.
3. Use **AH track** to open the Auction House list and manage items you still need.
4. Open `/ch recipe` to review profession progress by character.
5. Speak with a supported raid NPC to view and update raid-finder wing tracking.

## Slash commands

| Command | Action |
|---|---|
| `/ch` | Toggle the dashboard. |
| `/ch panel` | Toggle the dashboard. |
| `/ch dashboard` | Alias for `/ch panel`. |
| `/ch help` | List available commands. |
| `/ch options` | Open dashboard Preferences. |
| `/ch ah` | Open the tracked Auction House item list. |
| `/ch recipe` | Open the Recipe Journal page. |
| `/ch news` | Open the What's New page. |
