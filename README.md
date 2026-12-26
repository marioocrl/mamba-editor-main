# Mamba Editor

Replay editor for GTA VI with an in-game options menu. Record what happens in your game, open it again, change the camera and the speed,
and export it to video. In Spanish and English.

**Mamba Studios** · © 2026

## [Download the latest version](https://github.com/marioocrl/mamba-editor-main/releases/latest)

Download the file `Mamba-Editor-X.Y.Z.zip`.

**You need** GTA VI, Xbox Series version **1.0.2.1**. It does not start with any other version.

## Install

1. Extract the whole zip. Do not open the installer from inside the zip.
2. Close the game.
3. Open `Install Mamba Editor.bat`.
4. In the window, choose the language and your port, and press **Install**.
5. Open the game with your usual launcher and press **F4**.

The installer includes ViceHook. Exporting video needs ffmpeg: if you do not have it, leave its box checked and it is downloaded for you
(about 260 MB).

**Update:** repeat the same steps with the new zip. Your settings and clips are kept.

**Settings:** open `Configure Mamba Editor.bat` to change the language, the folders for videos and clips, the keys, instant replay and sound
recording. Changes apply the next time you open the game.

**Uninstall:** close the game, open `Uninstall Mamba Editor.bat` and choose your port. Your clips and videos are never deleted, and your settings
are kept unless you check their box.

### Ports

| Port | Status |
|---|---|
| Vodka | The one used for testing |
| LarpCity | Tested with earlier versions, not with the latest |
| Vodka-RDNA, Larp More Better, Darner | Not tested |
| Another folder | Choose its `.exe` by hand |

## Keys

| Key | Action |
|---|---|
| F4 | Open or close the menu |
| F2 | Start recording and save |
| F3 | Discard the recording |
| F1 | Turn noclip on or off |

The keys can be changed in `Configure Mamba Editor.bat`. The other keys and the folders are in `README.txt`.

## If something fails

| Problem | What to do |
|---|---|
| F4 opens nothing | Check that `MambaEditor.asi` and `ViceHook.dll` are in the `mods` folder of the port you open |
| The installer says a file is missing | Extract the whole zip before installing |
| The installer says the game is running | Close it completely and try again |
| It does not export | Open the installer again with ffmpeg checked |

If it still fails, send the file `mods\MambaEditor\logs\MambaEditor.log`, from the folder of your port, to whoever gave you the menu.

## Licenses

Mamba Editor is made by Mamba Studios. Parts by other authors and their licenses are listed in `licenses.md`.
