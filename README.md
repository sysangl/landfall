# Landfall

An RTS where you land on an alien (?) planet. Build your factory and shore up defences, as the planet's inhabitants dont seem too keen on sharing...

![The main menu of Landfall, with options on the left side](repo_assets/main_menu.png)


I made this game mostly to experiment with world generation and game systems.

# How to run

1. Download the latest version from releases.
2. Run the executable (windows only)


# How to Play
1. Launch the game
2. Press Singplayer
3. Wait for the world to load

![A demonstration of the Scanner Pulse ability](repo_assets/scanner.png)

## Keybinds
B - Toggle between Build and Normal mode<br>
WASD - Move player relative to camera<br>
Middle click drag - Rotate camera<br>
ESC - Pause menu/Close topmost menu<br>
&grave; (grave/backtick) - Game console

### Normal Mode
Click - Interact/Shoot<br>
Q - Scanner Pulse<br>
TAB - Toggle inventory<br>

### Build Mode
Click - Select structure/Build structure


## Mining
1. You can find Small and Large ores or deposits dotted around.
2. In Normal mode, click on the ore to shoot it.
3. Keep shooting until it breaks.
4. Copper should appear in your inventory

## Building 
![Showcase of the Build mode](repo_assets/building.png)
1. Switch to Build mode, default 'B'
2. Select a structure from the bottom left corner
3. Make sure you have enough materials to build the structure. Required materials can be found above the build menu.
4. Click where you want to build the structure
5. Keep the build mode open until you hear a faint 'thump', This means buildng is finished (should take no more than 10 seconds for the big structures, walls should take 1 second)

If you exit building mode, the structure stops building, to resume, enter Build mode and click the partially built structure (make sure no structure is selected)

## Production
![A screenshot of the Production UI](repo_assets/production.png)
1. In Normal mode, click on a fully built Production Structure (such as the Coal Burner)
2. This opens up a screen, click the resources in your inventory (left side)
3. Selecting a resource puts it into a transfer panel on the bottom, adjust how much you want to input.
4. If the resource can be transferred, the button the 'Transfer' button should be available. Press it.

## Power
![A bird's eye view of a power layout, with a Pylon and Radar](repo_assets/power_pylon.png)
1. In the Power tab in the Build Menu, you can find a Power Pylon. Build it anywhere
2. In the Utility Tab, you can find a Radar. To use it, place it within the Orange outline around the power pylon. It should atomatically recieve power and turn on, revealing a greater area around it.


## Database

If you're ever unsure of the materials required to build a structure, or how to obtain a resource, you can check out the Database. It contains all the information about Resources, Structures, Enemies and whatever else you may find.
![The database entry of a Coal Burner](repo_assets/database-structure.png)
![The database entry for Steel](repo_assets/database-resource.png)


## Game console
You can use this console to give yourself items. <br>
Enter <code>give &lt;resource_id&gt; &lt;amount&gt;</code> <br>
The resource ids should autocomplete. <br>
Press enter to enter the command. <br>
CLose the console by pressing &grave; again. <br>