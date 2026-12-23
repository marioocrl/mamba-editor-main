# Mamba Editor

Editor de repeticiones para GTA VI con un menú de opciones dentro del juego. Graba lo que pasa en la partida, vuelve a abrirlo,
cambia la cámara y la velocidad, y expórtalo a vídeo.

**Mamba Studios** · © 2026

## [Descargar la última versión](https://github.com/marioocrl/mamba-editor-main/releases/latest)

Descarga el archivo `Mamba-Editor-X.Y.Z.zip`.

**Necesitas** GTA VI, versión de Xbox Series **1.0.2.1**. Con otra versión no se activa.

## Instalar

1. Descomprime el zip entero. No abras el instalador desde dentro del zip.
2. Cierra el juego.
3. Abre `Instalar Mamba Editor.bat`.
4. Escribe el número de tu port. Los que se encuentran en tu PC salen en verde.
5. Abre el juego con tu launcher de siempre y pulsa **F4**.

El instalador ya incluye ViceHook. Para exportar vídeo hace falta ffmpeg:

```
winget install ffmpeg
```

**Actualizar:** repite los mismos pasos con el zip nuevo. Se conservan tus ajustes y tus clips.

### Ports

| Port | Estado |
|---|---|
| LarpCity | Es el que se usa para probar |
| Vodka, Vodka-RDNA, Larp More Better, Darner | Sin probar |
| Otro | Se elige su `.exe` a mano |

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
| No exporta | Instala ffmpeg |

Si sigue fallando, envía a quien te haya pasado el menú el archivo `mods\MambaEditor\logs\MambaEditor.log` de la carpeta de tu port.

## Licencias

Mamba Editor es de Mamba Studios. Las partes de otros autores y sus licencias están en `licenses.md`.
