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
To update, see UPDATES below, or repeat the same steps with the new version. Your settings and clips are kept. Files from version 0.9.1 or earlier are renamed to English
by themselves the first time you open the game.
If the window does not open, follow the steps in the console. You can also open it with: "Install Mamba Editor.bat" console

SETTINGS
Open "Configure Mamba Editor.bat" to change:
- the language, Spanish or English
- the folders for exported videos and for recorded clips (the clips you already have are not moved)
- the keys, from F1 to F12: press one of them and then the new key
- instant replay: it records all the time while you play, and its key saves the last seconds. Off by default
- whether the game sound is recorded with the clip
- the time limit of a recording: 1 minute by default, from 30 seconds to 5 minutes, or no limit
- automatic updates, off by default
Press Save. Changes apply the next time you open the game.
From the console: "Configure Mamba Editor.bat" console

UPDATES
Open "Configure Mamba Editor.bat" and press "Look for updates". It shows the version you have and the last one published. If there is a
new one, the same button installs it. Close the game first.
The new version is downloaded from github.com/marioocrl/mamba-editor-main and checked before installing it. Your settings and clips are
kept, and if something fails the version you had stays as it was. This folder is updated too.
With automatic updates on, this is done by itself when you open "Configure Mamba Editor.bat" or after installing. Nothing runs in the
background or when Windows starts, and the editor itself does not connect to the Internet.
From the console: "Configure Mamba Editor.bat" -Port 1 -Update check   (or -Update install; -AutoUpdate on or off; -Limit 60)

RECORDING
F2 starts recording and F2 again saves. F3 discards.
In crowded places the picture stops for about a second when you start and when you save: the editor looks around so that everybody is recorded.
When the time limit is reached, the clip is saved and another recording starts by itself, without stopping. F3 only discards the one that
is being recorded, not the ones already saved.
A recording of less than 3 seconds is not saved.

LANGUAGE
Spanish or English. Choose it when installing or in "Configure Mamba Editor.bat".
Names of characters, animations, cutscenes, events, weapons and vehicles are not translated: they are the game's own.

UNINSTALL
Close the game and open "Uninstall Mamba Editor.bat". Choose your port and press Uninstall.
- Your clips and videos are never deleted.
- Your settings, favorites and saved clothes, characters and vehicles are kept unless you check their box.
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

MODEL CHANGER (Player Options)
You become any character of the game. They are sorted by category; B searches by name in all of them.
The character replaces the one you were, in the same place or the same vehicle. Choose Jason or Lucia to go back.
You keep your money, your weapons and your items. Jason and Lucia each have their own.
Enter  Become that character          Q and E  Turn the character
Left and right arrows, on the character you are in the list or in Appearance, go through the looks it has in the game (32,540 in all).
Clothes      The garments of that character. Animals change only with Appearance.
Save Current Character   Keeps the character with everything it wears. They are in Saved Characters (Del twice deletes one).

CLOTHES (Player Options)
Left and right arrows change the color or the style of a garment, and it is put on by itself.
Enter puts a garment on or takes it off. B searches by name.

ANIMATIONS & CUTSCENES (inside the F4 menu)
Enter  Play                  F  Add to or remove from favorites
B      Search by name        X  Stop
L      Loop the animation
PgUp and PgDn: move ten at a time.
Events are sorted by section: police, gangs, robberies, animals, beach... Enter takes you about 20 m away from the event and starts it.
You can repeat an event as many times as you want: choose it again.
Favorites are saved in mods\MambaEditor\favorites.txt.

FREE CAMERA (in the clip editor)
W A S D and mouse to move, E goes up and Q goes down.

MARKERS
In the timeline, press a marker with the mouse and drag it. It cannot pass the ones next to it.
The mouse only moves along the pink part of the timeline. To look at the grey part, stretch the trim again.
PgUp goes to the next marker and PgDn to the previous one.
Adding a marker opens its Camera tab:
Look at Target   The camera always looks at the person you choose (up to 200 m from your character). A pink arrow shows who it is; it is never in the video.
Move with Target   The camera moves along with that person. Edit Camera moves it from there.
Mount Type   Attaches the camera to the chest (Bodycam), the right hand or the left hand of that person. If nobody is chosen, it takes the closest one.
Blend Mode   How it goes to the next marker: Cut, Linear (straight, same speed) or Smooth (one curve through all the markers).
Shake   Type, strength and speed. A new marker keeps the shake of the previous one.

EFFECTS (Effects tab)
The filters are Security camera, Bodycam and Social Media. Saturation, contrast, brightness, vignette and fades work with any of them, or alone.

SOCIAL MEDIA (Effects tab, last filter)
The video as a square post: the sides are the same image, blurred, and below go the profile picture, the user, the "Follow" button and the text.
They are chosen below the filter: user, text (two lines), emoji, profile picture and button.
Left and right on the user go through 2,821 user names of the social network of the game, and Enter writes your own. The profile picture can be the logo, the first letter or
one of 474 of the game. Hold Shift to go faster.

BODYCAM (Effects tab)
The day, the month, the camera number and its code appear below the filter. The hour and the minute are those of the clip, or the ones chosen in the Clip tab.

WHERE EVERYTHING IS SAVED
Clips and projects  Desktop\Mamba Editor\clips
Exported videos     Videos\Mamba Editor
Settings            mods\MambaEditor\mambaeditor.ini (in the folder of your port)
Clips from earlier versions still open. Clips recorded with 0.9.11 do not open in earlier versions of the editor.

EXPORT VIDEO
It needs ffmpeg. The installer installs it if you leave it checked. To do it by hand, in a command window:
winget install ffmpeg
The video looks the same as the clip in the editor, with its effects, fades and bars.
Motion blur: No or x2. With x2 the video takes several times longer to export.

PORTS
The editor is tested on Vodka. This version has not been tested on LarpCity, Vodka-RDNA, Larp More Better or Darner.

ANTIVIRUS
Mamba Editor is a mod: it is loaded inside the game and changes how it draws, and it is not digitally signed yet. Because of that an
antivirus can take it for malware. Do not turn your antivirus off. If it warns you or deletes a file:
1. Check that your download is the original one. In the folder where the zip is, open a command window and write (with your version):
   certutil -hashfile Mamba-Editor-X.Y.Z.zip SHA256
   The result must be the same as the "sha256" shown next to the zip in
   https://github.com/marioocrl/mamba-editor-main/releases
   If it is different, or you got the zip somewhere else, delete it and download it from there.
2. If it is the same, open Windows Security > Virus & threat protection > Protection history. Open the warning and write down the name of
   the threat and the file.
3. If you trust it, in that same warning choose Actions > Restore, and install again. If files are still missing, extract the zip again.
   If it is deleted again, stop there and send us the warning.
4. Send us the name of the threat, the file and the version of the editor, so that we can report it to Microsoft as a mistake.
   You can also report it yourself: https://www.microsoft.com/en-us/wdsi/filesubmission
The installer never changes the settings of your antivirus and does not need administrator rights. While its window is open there is also
a minimized console: it is the one that does the work, and it closes by itself.

IF SOMETHING FAILS
Send the file mods\MambaEditor\logs\MambaEditor.log from the folder of your port.
