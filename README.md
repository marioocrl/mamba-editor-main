# Mamba Editor

**Español** · [English](#english)

Editor de repeticiones para GTA VI con un menú de opciones dentro del juego. Graba lo que pasa en la partida, vuelve a abrirlo,
cambia la cámara y la velocidad, y expórtalo a vídeo. En español e inglés.

**Mamba Studios** · © 2026

## [Descargar la última versión](https://github.com/marioocrl/mamba-editor-main/releases/latest)

Descarga el archivo `Mamba-Editor-X.Y.Z.zip`.

**Necesitas** GTA VI, versión de Xbox Series **1.0.2.1**. Con otra versión no se activa.

## Instalar

1. Descomprime el zip entero. No abras el instalador desde dentro del zip.
2. Cierra el juego.
3. Abre `Instalar Mamba Editor.bat`.
4. En la ventana, elige el idioma y tu port, y pulsa **Instalar**.
5. Abre el juego con tu launcher de siempre y pulsa **F4**.

El instalador incluye ViceHook. Para exportar vídeo hace falta ffmpeg: si no lo tienes, deja marcada su casilla y se descarga solo
(unos 260 MB).

**Actualizar:** repite los mismos pasos con el zip nuevo. Se conservan tus ajustes y tus clips.

### Ports

| Port | Estado |
|---|---|
| LarpCity | Es el que se usa para probar |
| Vodka, Vodka-RDNA, Larp More Better, Darner | Sin probar |
| Otra carpeta | Se elige su `.exe` a mano |

## Teclas

| Tecla | Acción |
|---|---|
| F4 | Abrir o cerrar el menú |
| F2 | Empezar a grabar y guardar |
| F3 | Descartar la grabación |
| F1 | Activar o salir del noclip |

El resto de teclas, las carpetas y los ajustes están en `LEEME.txt`.

## Si algo falla

| Problema | Qué hacer |
|---|---|
| F4 no abre nada | Comprueba que `MambaEditor.asi` y `ViceHook.dll` están en la carpeta `mods` del port que abres |
| El instalador dice que falta un archivo | Descomprime el zip entero antes de instalar |
| El instalador dice que el juego está abierto | Ciérralo del todo y repite |
| No exporta | Vuelve a abrir el instalador con ffmpeg marcado |

Si sigue fallando, envía a quien te haya pasado el menú el archivo `mods\MambaEditor\logs\MambaEditor.log` de la carpeta de tu port.

## Licencias

Mamba Editor es de Mamba Studios. Las partes de otros autores y sus licencias están en `licenses.md`.

---

# English

Replay editor for GTA VI with an in-game options menu. Record what happens in your game, open it again, change the camera and the speed,
and export it to video. In Spanish and English.

## [Download the latest version](https://github.com/marioocrl/mamba-editor-main/releases/latest)

Download the file `Mamba-Editor-X.Y.Z.zip`.

**You need** GTA VI, Xbox Series version **1.0.2.1**. It does not start with any other version.

## Install

1. Extract the whole zip. Do not open the installer from inside the zip.
2. Close the game.
3. Open `Instalar Mamba Editor.bat`.
4. In the window, choose the language and your port, and press **Install**.
5. Open the game with your usual launcher and press **F4**.

The installer includes ViceHook. Exporting video needs ffmpeg: if you do not have it, leave its box checked and it is downloaded for you
(about 260 MB).

**Update:** repeat the same steps with the new zip. Your settings and clips are kept.

### Supported ports

| Port | Status |
|---|---|
| LarpCity | The one used for testing |
| Vodka, Vodka-RDNA, Larp More Better, Darner | Not tested |
| Another folder | Choose its `.exe` by hand |

## Keys

| Key | Action |
|---|---|
| F4 | Open or close the menu |
| F2 | Start recording and save |
| F3 | Discard the recording |
| F1 | Turn noclip on or off |

The other keys, the folders and the settings are in `LEEME.txt`.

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
