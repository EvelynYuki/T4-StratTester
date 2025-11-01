# WAW-StratTester
A mod for creating, testing, and learning new strategies in Call of Duty: World at War.

## Installing
1. Download [the latest version's zip file](https://gitlab.com/-/project/68905691/uploads/290d5292920a1c36ed7923ac08db256b/WAW-StratTester-2.0.zip).
2. Extract the mods for each map to your mods folder, it is different if you are on Plutonium or Steam. If the mods folder does not exist, create it.
    - Steam: `%localappdata%\Activision\CoDWAW\mods`
    - Plutonium: `%localappdata%\Plutonium\storage\t4\mods`
3. Select the mod for the map you're wanting to strat test and click the `Solo` button, it will automatically load the map.
    - You can change the strat tester settings by going to the ingame `Game Options` menu.

## Features
Not every feature is on every map, such as the zone hud on Nacht Der Untoten.

Some features may require require a map restart.

### General
- 500,000 points on spawn
- Enable / Disable fixed backwards speed
- Destroy all barriers on spawn
- Open doors on spawn (this keeps important doors closed)
- Give setup weapons
- Spawn in with all or no perks

### HUD
- Total Timer
- Round Timer
- Zombies Remaining
- Seconds Per Horde
- Health Bar
- Current Zone (Der Riese Only)

### Round Options
- Set starting round
- Set a round starting delay to navigate to where you need to start the round at game start
- Toggle the behavior of insta-kill rounds

### Map Specific Options
- Option to set the spawn location on Verruckt
- Option to toggle Fixed Waffe on Der Riese
- 

## Building (For Modders)
1. Download and install the [WAW Mod Tools](https://mega.nz/#!5kwyCYYQ!Onn3s3SfJjrombt7b1lUOcFYAtzhg9T_X7c4SvJljbs) and the [UGX v1.1 launcher patch](https://mega.nz/file/N51xjLgI#ZhrvgwGOWnrodG12WlTZRYNiay-aQhOzmMejx9fC_ko)
    - Extract everything to the root of your game folder (extract the launcher patch after), it wont mess with any vanilla files
2. Clone the repo to the root of your game folder
3. Run `compile.py` and select the map you want, it will automatically move the compiled mod to `%LocalAppData%/Plutonium/storage/t4/mods`

## Credits
- Wonder - Asking me to do this in the first place
- JBShady - WAW Remastered/Code references
- 5and5 (and other contributors) - BO1 Strat Tester