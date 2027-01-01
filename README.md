# Outfitter Reborn (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
![CurseForge Version](https://img.shields.io/curseforge/v/1698220)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-1936%2F1936_passing-green)](docs/automated-tests/RESULTS.md)

![Outfitter Reborn: Your gear, one click or one trigger away](https://media.forgecdn.net/attachments/2505/251/outfitterreborn-showcase-webp.webp)

Ka0s Outfitter Reborn manages your gear. You build named outfits from what you own and put them on with a click, a key or a slash command, or you let the addon change them for you: when you go for a swim, climb on a mount, shift into bear form, swap specs or walk into a particular battleground. It knows which items each outfit needs, tells you when one has gone missing or is sitting in the bank, and can put together the best outfit your bags hold for a stat or a Pawn scale.

It is John Stephen's Outfitter, rebuilt for WoW Midnight and WoW Forever. Version 2.0.0 is a fresh start. Automatic changes now come from a list of built-in triggers instead of scripts, and outfits from earlier versions don't carry over (the [FAQ](#faq) explains). The people who wrote Outfitter and kept it alive are thanked under [Credits](#credits).

Supports Retail and WoW Forever.

## Screenshots

**_Your gear, one click away_**

![Your gear, one click away](https://media.forgecdn.net/attachments/2505/252/outfitterreborn-showcase-01-jpg.jpg)

**_Every outfit, at a glance_**

![Every outfit, at a glance](https://media.forgecdn.net/attachments/2505/253/outfitterreborn-showcase-02-jpg.jpg)

**_Hands-free outfit swaps_**

![Hands-free outfit swaps](https://media.forgecdn.net/attachments/2505/254/outfitterreborn-showcase-03-jpg.jpg)

**_An icon for every outfit_**

![An icon for every outfit](https://media.forgecdn.net/attachments/2505/255/outfitterreborn-showcase-04-jpg.jpg)

**_Outfits on your screen_**

![Outfits on your screen](https://media.forgecdn.net/attachments/2505/256/outfitterreborn-showcase-05-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/257/outfitterreborn-showcase-06-jpg.jpg)

## Usage

### Getting started

Open your character sheet. A new tab sits just after the Equipment Manager tab at its top right (after the tab icons on ChonkyCharacterSheet, and an *Outfits* tab above *Equipment* on EllesmereUI's sheet). Click it to open the outfit window down the sheet's right side. `/or show`, the minimap menu and the *Toggle outfit window* key open the sheet with it, and `/or hide` closes it. The window moves and closes with the sheet, and steps aside in combat. Set keys under Options → Keybindings or on the addon's General → Keybindings tab.

A character's first login gives you outfits to start from: *Normal* (what you had on), *Birthday Suit* (nothing), one per specialization, and a few class outfits for druids, rogues and shamans, such as bear form and stealth. The spec and class outfits have their triggers but no items until you fill them. Your Blizzard equipment sets show up as outfits and stay in step with the Equipment Manager; a row's icon shows whether the outfit is saved there, and clicking it saves or removes it, out of combat. *New outfit* builds one from what you're wearing, from nothing, or as the best set you own for a stat. An outfit that covers every slot is *Complete* and replaces everything you wear. One that covers only some is an *Accessory*; wear any number over your Complete outfit, such as a fishing pole or a town tabard.

### The outfit window

Click an outfit to put it on, or untick the box at its left to take it off. While an outfit is selected, each slot on the sheet gets a checkbox: a tick means the outfit uses the slot and its item is on, a question mark that the item isn't on, and an empty box that the outfit leaves the slot alone. Ticking a box saves whatever is in the slot, an empty slot included, so an outfit can take a piece off too. *All* and *None* set every slot, and anything you equip while the window is open goes into the selected outfit. The window's size and opacity are on Outfit Window → Character sheet. A colored name means an item is missing or banked; hover it to see which. Below your outfits, *Odds 'n ends*, *Warbound until equipped* and *Unopened* list gear no outfit uses; left-click to pick an item up, right-click to use it. A slot's arrow opens the game's flyout with the items you aren't wearing, best first, away from your character; out of combat, picking an item up from its slot opens it too. `/or unequip` with the name of an item you're wearing moves it to your bags.

### The outfit menu

Right-click an outfit, or click its gear, for everything else: rename or delete it, bind it to a *Wear outfit* key, give it a title to switch to, update it to what you have on, rebuild it for one or more stats, change its icon, or put it on the outfit bar. With the bank open, *Bank* deposits or withdraws the outfit, or every other outfit. Item tooltips name the outfits that use them, and with the compare key held they also show your outfits' items for that slot.

From chat, `/or update` saves what you have on into an outfit, named or your worn Complete one. With the bank open, `/or deposit`, `/or depositunique` (only the items no other outfit uses), `/or depositothers`, `/or withdraw` and `/or withdrawothers` move outfits' items the same way. `/or updatetitle` puts your worn outfit's title back on, and `/or deleteall` deletes every outfit on the character once you confirm.

### Triggers

The outfit menu's *Automation* entry holds its trigger, picked from a list grouped as General, Activities, PvP, Questing, your class and Specialization (each client lists only the triggers that work there), and *Trigger settings...* sets what it watches (zones, a buff, a target) and the places it skips. *Turn trigger off* parks it without losing those settings, and *Disable outfit in combat* keeps it quiet while you fight. `/or auto off` stops every trigger until `/or auto on`.

### The outfit bar

The outfit bar puts your outfits on screen as buttons. Turn it on with *Show outfit bar* on the Outfit Bar page, `/or bar show` or the *Toggle outfit bar* key; `/or bar hide` puts it away and `/or bar toggle` flips it. Left-click a button to wear the outfit (again to take an Accessory off) or right-click it for the outfit menu. Drop an item on a button to build a new outfit around it, or Alt-drop it to make it the button's icon. Drag the bar by its header, which holds lock, minimize, settings and close buttons; minimize folds the bar to its header. `/or lock` and `/or unlock` work too. The bar, the outfit window and the dialogs fade in and out; set the speed, or turn it off, on General → Window. *Tool window scale* on the same tab resizes the debug console, the icon browser and the skin picker.

### Minimap button, broker and keys

Left-click the minimap button for the settings; right-click it for a menu that turns the addon or test mode on and off, locks the bar, and opens the window or the skin picker. `/or disable` turns the whole addon off until `/or enable`. On a broker display such as Titan Panel, *Ka0s Outfitter Reborn: Outfits* shows the outfit you have on; left-click it for the window, right-click for the settings. Hover it for a menu of your outfits; click one to wear it (or take an Accessory off), or Shift-, Ctrl- or Alt-click to save what you have on into it.

The ten *Wear outfit* keys put a Complete outfit on, or an Accessory on or off, with an on-screen note you can turn off. Other keys turn automatic changes on and off and update the worn outfit. In chat or a macro, `/or wear`, `/or unwear` and `/or toggle` take an outfit's name, or nothing for your worn Complete outfit, and understand macro conditionals, as in `/or wear [spec:1] Tank; DPS`. `/or missing` (at the bank), `/or zone` and `/or iteminfo` write their lists to the debug console to copy.

### Test mode and skins

`/or test`, also on Master controls and the minimap menu, fills the bar and window with sample outfits under a *Test mode* strip so you can place and style them before you have real ones. Nothing is equipped, and the samples cover every outfit state from worn to banked. With the sheet closed the window stands mid-screen beside the bar. Sample menus change nothing, and closing the window or bar hides it for that session only. `/or test full` shows a list long enough to scroll, `/or test empty` an empty one. Test mode ends when you turn it off, enter combat or reset all settings.

`/or skin` reopens the first-login skin picker: the bar and window preview each skin you look at, and only *Apply* keeps it.

### WoW Forever

On WoW Forever a few things differ:

- The way in is the last side tab on the character frame's right edge, below *Statistics* (in Chonky's tab row when its *Skin Character Tabs* is on). `/or show` and the minimap and broker menus can't open the sheet there, so they ask you to, and the window comes with it. The *Toggle outfit window* key and a left-click on the broker open both.
- Outfits can hold the ranged slot and ammo. A new outfit made from *Current items* takes your worn ammo when *Include worn ammo* is ticked (the default on a hunter, or with a ranged weapon that fires ammo), and the ammo slot's box on the sheet changes that later. Wearing the outfit switches to its ammo out of combat; ammo you no longer carry shows as missing. The ammo slot's arrow lists what your ranged weapon fires; click one to switch. Blizzard's equipment sets don't store ammo.
- Stat rebuilds offer spell damage, healing, attack power, mana per five, hit and defense instead of haste, versatility and mastery.
- The PvP triggers are *PvP Flagged*, *Battleground*, Alterac Valley, Arathi Basin and Warsong Gulch, and *Spirit Regeneration* is Forever's alone. Triggers for things Forever lacks, such as quest vehicles, pet battles, arenas and Tree of Life, are left out, and *Target* matches a player by full name.
- A new install starts on the *WoW Forever* skin.

Everything else is on the addon's page under Settings → AddOns, which `/or` (or `/or config`) opens, and `/or help` (or `/outfitterreborn help`) lists every command.

## How outfit changes work

- What you're wearing is a stack of outfits. One Complete outfit sits at the bottom and Accessories pile on top in the order you put them on. Outfits worn by a shapeshift trigger get a layer of their own. When two outfits want the same slot, the one higher up gets it.
- Taking an outfit off gives you back what the outfits under it want, so leaving a battleground or dropping out of bear form returns the gear you had before. The stack is saved, so a `/reload` keeps it.
- A trigger watches for one thing, such as a mount, a buff, a druid form, a spec, a zone or a swim. When that starts it puts its outfit on, and when it stops it takes the outfit off again. Most triggers only take off an outfit they put on themselves, so gear you chose by hand stays put.
- Battlegrounds and arenas are recognized by their map, not their name, so they work in any language, including the maps Blizzard reissued under a second ID. There is a general Battleground trigger and an Arena trigger, plus one for each map, and the map's own outfit goes on over the general one.
- A change waits for a moment when the game allows it. You can't swap most gear in combat, so a change asked for in combat, or while you're casting or dead, happens as soon as you're free. The game's sound effects are muted during a change unless you turn off *Mute sounds while changing outfits*.
- If something goes wrong partway through a change, the error goes to the debug console and the next change still happens. A trigger that fails says so in chat and stays off until you reload.

## FAQ

| Question | Answer |
|---|---|
| Where did my outfits from 1.0.0 go? | 2.0.0 starts fresh. Outfits, settings and key bindings from earlier versions aren't read. Your Blizzard equipment sets come back as outfits by themselves, and the rest you build again. |
| I had my own script on an outfit. What now? | Scripts are gone. Each of the old built-in scripts became a trigger you pick from a list, with its options in a dialog, and nothing typed by hand runs any more. If no trigger does what yours did, ask for one under [Issues and feature requests](#issues-and-feature-requests). |
| Can I keep the old Outfitter installed as well? | Not enabled. Both would change your gear. The addon warns you once at login if it sees the old one loaded, so disable that one. `/outfitter` still belongs to the old one; this addon answers to `/or` and `/outfitterreborn`. |
| A macro or another addon stopped working with it | The old `Outfitter_*` functions are gone. A `/script Outfitter_WearOutfit(...)` macro becomes `/or wear` with the outfit's name. OutfitterFu, the outfit support in FishingBuddy and ArkInventory, and stat-category plugins all called those functions, and they stay broken until their authors update them. |
| Why does the outfit window vanish in combat? | Its rows hold the buttons that let you cast a spell such as Disenchant on an item in the list, and the game won't let an addon show, hide or move a window holding those during combat. It comes back when combat ends if the sheet is still open. |
| Why can't I drag the outfit window somewhere else? | It's attached to the character sheet and goes wherever the sheet goes. |
| Why are some missing items in color on WoW Forever? | On WoW Forever an outfit's tooltip draws the items you're missing in their quality colors and shows the level each one needs while you're below it. It uses what the game already knows, so an item the game hasn't loaded yet keeps the plain red name. |
| Does it work with Pawn? | Yes. With Pawn or WeightsWatcher installed, your scales are offered as stats when you build or rebuild an outfit for a stat. |
| `/or auto off` turned triggers off on my other characters too | Automatic changes are a setting, and settings belong to a profile. Every character on the shared Default profile shares them. Give a character its own profile on the Profiles page to keep them apart. Outfits always belong to one character, whatever the profile. |
| A trigger didn't take its outfit off after I reloaded | A trigger remembers that it put an outfit on only until you reload or log out. After that it treats the outfit as one you chose and leaves it on. Take it off by hand. |
| What doesn't work any more? | Blizzard removed what some old features relied on: void storage deposit and withdraw, TankPoints, gem details on items, the spellbook icons in the icon picker, tooltips for items in the bank, and the Has Debuff, Low Health, Championing and Around Town triggers. The warband bank isn't read either, so items stored there show as missing. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| The outfit window won't open | In combat it waits until the fight is over, and says so in chat. Otherwise make sure the addon is on with `/or enable`. |
| An outfit won't go on | Gear waits while you're in combat, casting or dead, and goes on once you're free. If the outfit's name is colored, hover it to see which items are missing or in the bank. |
| A trigger never fires | `/or auto` says whether automatic changes are on. Check that the outfit's menu doesn't have *Turn trigger off* ticked, and that its trigger settings aren't keeping it out of where you are (dungeons, battlegrounds, PvP). |
| A battleground or arena outfit doesn't switch | Type `/or zone` inside the instance. It writes the instance type, its map ID and which zone outfits apply there into the debug console (press *Copy* to share it). The map ID is worth including in a report. |
| The outfit bar isn't there | It's off until you tick *Show outfit bar* on the Outfit Bar page or type `/or bar show`. Check *General visibility* on General → Master controls too. If it's off screen, press *Reset position* there. |
| The checkboxes aren't on the character sheet | They only show while the outfit window is open and an outfit is selected. Click an outfit in the window. |
| My keys from the old Outfitter do nothing | The bindings have new names, so set them again in Options → Keybindings → Ka0s Outfitter Reborn. |
| Errors and a broken UI right after an update | Quit the game all the way to the desktop and start it again. The game reads an addon's file list only when it starts, so an update installed with the game running, or over a `/reload`, loads half the new files. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/or debug on` and reproduce the bug.
- Type `/or diagnostics`.
- If the debug window isn't open, open it with `/or debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Please raise them on GitHub rather than in comments, so they're all in one place:
<https://github.com/tusharsaxena/OutfitterReborn/issues>

## Version History

| Version | Date | Highlights |
| --- | --- | --- |
| 2.3.0 | 2027-01-02 | - Added Outfit window scale (0.5 to 2) and Outfit window opacity (20% to 100%) under Outfit Window → Character sheet; the window looks as it did until you move one<br>- Added Tool window scale under General → Window, which sizes the debug console and the copy, performance, icon and skin picker windows without touching the outfit bar<br>- On WoW Forever, the Instance Difficulty trigger's *Equip in 20 player raids* now covers Hyjal Summit<br>- Long outfit and item names in the outfit window now end in an ellipsis instead of wrapping over the rows around them<br>- The debug console now says why an outfit went on, waited or stayed off, and `/or diagnostics` shows your real settings, where it used to list every one as empty |
| 2.2.0 | 2026-12-26 | - Scrolling, selecting and reskinning in the outfit window no longer rebuild the whole list, and hovering the Outfits broker reuses the window's sorted list, so both keep up with a long outfit list<br>- The new outfit dialog's Best for button scores each item once, and the stat optimizer works in short slices of at most 12 ms a frame, so a long search no longer makes the game hitch<br>- Logging in or reloading during combat now waits until the fight ends before setting up outfits and syncing Blizzard equipment sets<br>- On WoW Forever the side tab's outfit icon is drawn whole again, like the Blizzard tabs beside it, while other game icons are trimmed the way the other Ka0s addons trim them |
| 2.1.0 | 2026-12-17 | - On WoW Forever an outfit can hold your ammo, an option per outfit that starts on for hunters and for characters with a bow, gun or crossbow; form and aura triggers match every rank of the spell; and the outfit window key now works while the character sheet is closed<br>- Sorted the trigger list for each client. Talent Tree, now Chosen Specializations, is Retail only, Spirit Regeneration is WoW Forever only, the smallest categories were merged into others and several triggers were renamed; outfits keep their triggers through the move<br>- Added a minimize button to the outfit bar that folds it down to its title band<br>- The outfit window, the outfit bar and the dialogs fade in and out, with the timing (or no fade) set on a new Window tab on the General page<br>- Clicking a filled slot on the character sheet opens its item flyout through Blizzard's own arrow, so the addon no longer calls Blizzard's flyout code |
| 2.0.0 | 2026-12-13 | - Rebuilt as Ka0s Outfitter Reborn in a new `OutfitterReborn` folder that runs on WoW Forever as well as Retail from one download, with a settings page under Settings → AddOns, skins, a minimap button and a debug console<br>- Replaced scripts with more than seventy built-in triggers, each with its own settings dialog<br>- Outfits, settings and key bindings from 1.0.0 no longer carry over, though Blizzard equipment sets come back as outfits; the old `Outfitter_*` functions were removed, so OutfitterFu, FishingBuddy and ArkInventory outfit support and `/script` macros that used them stopped working (macros can use `/or wear`)<br>- Moved the outfit window alongside the character sheet, opened from a matching tab on the stock sheet, EllesmereUI and ChonkyCharacterSheet, and turned the outfit bar into a small window with its own layout options<br>- Added a test mode that fills the outfit bar and window with sample outfits to place and skin, and on Forever an ammo-slot arrow that switches to other ammo in your bags |
| 1.0.0 | 2026-09-16 | - First release as Outfitter Reborn, for Midnight 12.1<br>- Character sheet slot checkboxes are visible again<br>- Equipment updates no longer stop for the session after a secret-value error<br>- Battleground and arena outfits work again, one per map, in any language<br>- New outfits for Silvershard Mines, Temple of Kotmogu, Deepwind Gorge, Seething Shore, Deephaul Ravine, Ashran and every current arena<br>- Removing a Complete outfit falls back to the right outfit<br>- Fixed the Spirit Regen preset, which never compiled, and the Resting preset's category<br>- Retired what the game removed: void storage, TankPoints, gem capture, some preset scripts<br>- Added `/outfitter zone`, and documented four commands that already worked |

## Credits

John Stephen ([mundocani](https://www.curseforge.com/members/mundocani/projects))
designed and wrote [Outfitter](https://www.curseforge.com/wow/addons/outfitter)
between 2006 and 2018 and released it under the MIT license. This fork keeps that
license and his copyright; see `LICENSE`.

aDd1kTeD2Ka0s maintains Ka0s Outfitter Reborn and rebuilt it for WoW Midnight.

The community kept it going in between.
[Nulian](https://www.curseforge.com/members/nulian/projects) did the Dragonflight
work this fork builds on, with Coremeeko2 asking for it loudest, and NokeHarrier,
kionik and UppyDan carried it through the 9.x patches. Bruce Quinton wrote the
pet battle trigger.

The old About panel thanked these people, and they're still thanked here:

- Contributing developers: AoR_Derangement, binul, Bodar, Bruce Quinton, chullah, Dicebar, Dridzt, durandal42, Dussander, Echobravo, elaundar, EmForAce, Irozal, Kal_Zakath13, LaoTseu, MacGregor, Nulian, Silarn, slippycheeze, Smurfy and XMinionX
- Testers: Casard, DanoPDX, Denrax, docthis, elusif, gtmsece, HunterZ, iceeagle, Irdx, Katlefiya, Militis, rasmoe, saltorio, TigaFIN and Whishann
- German translation: Ani, Dessa and Zokrym
- French translation: Ekhurr, Jullye, Negwe and Quetzaco
- Spanish translation: Marosth and Marutak
- Chinese translation: AndyAska and xingdvd
- Russian translation: Delika
- Korean translation: a translator the old credits never named
- Supporters: Asgeirr, Blam, Blessmie, Blitzi, Burnaron, Calind, Chirily, Ciev, Colina, Dankris, Dhaktar, Droodwrmycar, Emmerald, Extropianus, Faizal, Feliany, Fusyion, Haguen, Hellrush, Jiminimonka, Klaxon, Kristi H., Lawrence C., Leara, Maelmoor, Matt R., Maumau, Mythris, Nagem, Nounchok, Richard F., Steikfrit, Teldra, Tharca, Thoresen, Thorgils, Valerya, Xentric, Y C, Zanoroy, Zendex and Zetac
- Friends in the Thorium Brotherhood: Airmid, Fizzlebang, Pistachio, Pitchifus, Tiae and the guild Bloodforged

The addon's icons, and the glyphs an outfit can take in the icon browser, come from three icon sets,
each shipped with its license beside its art:

- **Open Iconic**, by Waybury, MIT license (<https://github.com/iconic/open-iconic>): the settings,
  the outfit window and the outfit bar.
- **Phosphor** (the Fill weight), by Phosphor Icons, MIT license (<https://phosphoricons.com>): the
  mark on an outfit that has a trigger and the outfit menu's gear; the coat hanger stays among the
  glyphs an outfit can take.
- **Game-icons.net**, CC BY 3.0 (<https://game-icons.net>), by Andy Meneely, Aussiesim, Carl Olsen,
  Caro Asercion, Cathelineau, Catsu, DarkZaitzev, Delapouite, Faithtoken, Felbrigg, GeneralAce135,
  Guard13007, HeavenlyDog, Irongamer, John Colburn, John Redman, Kier Heyl, Lorc, Lord Berandas,
  Lucas, Pepijn Poolman, Pierre Leducq, PriorBlue, Quoting, Rihlsul, Sbed, SeregaCthtuf, Skoll,
  Sparker, SpencerDub, Starseeker, Viscious Speed, Willdabeast, Zajkonur and Zeromancer. The marks
  were rasterized to 64×64, their background square removed and recolored white so the game can tint
  them; `AUTHORS.txt` names each mark's author.
