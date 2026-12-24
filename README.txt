MAMBA EDITOR
Mamba Studios

Replay editor for GTA VI (Xbox version 1.0.2.1).

INSTALL
1. Close the game.
2. Open "Install Mamba Editor.bat". A window opens.
3. Choose the language and your port. If yours is in another folder, press "Another folder..." and select
   larp.exe, vodka.exe or darner.exe.
4. Leave ffmpeg checked if you want to export video and do not have it (downloaded with winget, about 260 MB).
5. Press Install and open the game with your usual launcher.

The installer includes ViceHook, which loads the editor. If your port already has another version, you can replace it or keep it.
Whatever it replaces is kept, with the date, in mods\MambaEditor\versions (the last 3).
To update, repeat the same steps. Your settings and clips are kept. Files from version 0.9.1 or earlier are renamed to English
by themselves the first time you open the game.
If the window does not open, follow the steps in the console. You can also open it with: "Install Mamba Editor.bat" console

SETTINGS
Open "Configure Mamba Editor.bat" to change:
- the language, Spanish or English
- the folders for exported videos and for recorded clips (the clips you already have are not moved)
- the keys, from F1 to F12: press one of them and then the new key
- instant replay: it records all the time while you play, and its key saves the last seconds. Off by default
- whether the game sound is recorded with the clip
Press Save. Changes apply the next time you open the game.
From the console: "Configure Mamba Editor.bat" console

LANGUAGE
Spanish or English. Choose it when installing or in "Configure Mamba Editor.bat".
Names of animations, cutscenes, events, weapons and vehicles are not translated: they are the game's own.

UNINSTALL
Close the game and open "Uninstall Mamba Editor.bat". Choose your port and press Uninstall.
- Your clips and videos are never deleted.
- Your settings, favorites and saved clothes and vehicles are kept unless you check their box.
- ViceHook is deleted too, unless other mods are installed: they may need it. You can change it with its box.
- ffmpeg is not removed. To do it: winget uninstall ffmpeg
From the console: "Uninstall Mamba Editor.bat" console

KEYS (they can be changed in "Configure Mamba Editor.bat")
F4  Open the menu
F2  Start recording and save
F3  Discard the recording
F1  Noclip (on and off)

NOCLIP
W A S D and mouse to fly, E and Q to go up and down, Shift faster, Alt slower.
The mouse wheel changes the speed. When you leave it you land on the ground below.

ANIMATIONS & CUTSCENES (inside the F4 menu)
Enter  Play                  F  Add to or remove from favorites
B      Search by name        X  Stop
L      Loop the animation
T      In events, go to where it happens
Left and right arrows: in events, change category. PgUp and PgDn: move ten at a time.
Favorites are saved in mods\MambaEditor\favorites.txt.

FREE CAMERA (in the clip editor)
W A S D and mouse to move, Q goes up and E goes down.

MARKERS
In the timeline, press a marker with the mouse and drag it. It cannot pass the ones next to it.
PgUp goes to the next marker and PgDn to the previous one.

BODYCAM (Effects tab, last filter)
The day, the month, the camera number and its code appear below the filter. The hour and the minute are those of the clip, or the ones chosen in the Clip tab.

WHERE EVERYTHING IS SAVED
Clips and projects  Desktop\Mamba Editor\clips
Exported videos     Videos\Mamba Editor
Settings            mods\MambaEditor\mambaeditor.ini (in the folder of your port)

EXPORT VIDEO
It needs ffmpeg. The installer installs it if you leave it checked. To do it by hand, in a command window:
winget install ffmpeg

PORTS
The editor is tested on LarpCity. This version has not been tested yet on Vodka, Vodka-RDNA, Larp More Better or Darner.

IF SOMETHING FAILS
Send the file mods\MambaEditor\logs\MambaEditor.log from the folder of your port.
