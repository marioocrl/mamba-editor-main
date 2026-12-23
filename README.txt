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

LANGUAGE
Spanish or English. Choose it when installing. To change it, install again and choose the other one: your settings are kept.
Names of animations, cutscenes, events, weapons and vehicles are not translated: they are the game's own.

UNINSTALL
Close the game and open "Uninstall Mamba Editor.bat". Choose your port and press Uninstall.
- Your clips and videos are never deleted.
- Your settings, favorites and saved clothes and vehicles are kept unless you check their box.
- ViceHook is deleted too, unless other mods are installed: they may need it. You can change it with its box.
- ffmpeg is not removed. To do it: winget uninstall ffmpeg
From the console: "Uninstall Mamba Editor.bat" console

KEYS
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

MARKERS
In the timeline, press a marker with the mouse and drag it. It cannot pass the ones next to it.

WHERE EVERYTHING IS SAVED
Clips and projects  Desktop\Mamba Editor\clips
Exported videos     Videos\Mamba Editor
Settings            mods\MambaEditor\mambaeditor.ini (in the folder of your port)

CHANGE THE VIDEO FOLDER
Open mambaeditor.ini with Notepad and write the path in export_folder. Example:
export_folder=D:\Videos\GTA VI
Save the file. There is no need to restart the game. If the folder does not exist, it is created.

EXPORT VIDEO
It needs ffmpeg. The installer installs it if you leave it checked. To do it by hand, in a command window:
winget install ffmpeg

PORTS
The editor is tested on LarpCity. This version has not been tested yet on Vodka, Vodka-RDNA, Larp More Better or Darner.

IF SOMETHING FAILS
Send the file mods\MambaEditor\logs\MambaEditor.log from the folder of your port.
