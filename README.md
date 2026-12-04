# Zumos DAFSA

Interactive kiosk project for the "Museo de los Zumos" (DAFSA), built with **Adobe AIR / ActionScript 3** and **Flash (Animate/Flash Professional)**. It contains the software for several stations of the exhibition: a projected robot character that presents the activities and runs the "ball/vitamin" game (`dev/robotBolas`), and the touch game for the iPads where visitors drag fruit into a juice carton (`dev/ipads`). The `dev/robotBolas/material` and `dev/ipads/material` folders hold the graphic, audio and video sources used to produce the final assets.

This is the source repository published as **`Zumos-DAFSA`**.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some parts of the project may have been edited or removed. In particular, credentials have been replaced with placeholders, and legacy backups, third-party installers and files larger than 100 MB are not stored in this repository.

## Requirements / How to run

- **Language / runtime:** ActionScript 3 over Adobe AIR (application descriptors target AIR 15.0 and 19.0).
- **Authoring tools:** Adobe Animate / Flash Professional CC (to open the `.fla` files) and the Adobe AIR SDK (to compile the `.as` + `*-app.xml` projects).
- **Robot station (`dev/robotBolas`):** Windows PC with a dual video output (1280x800 horizontal "didactico" screen and an 800x1280 vertical "robot" projection), a USB camera for colour detection, and an arcade button wired as the `Space` key. The augmented-reality game connects over a TCP socket on port `10000`.
- **iPad station (`dev/ipads`):** Adobe AIR for iOS; compile/package the app from `Zumos.as` + `Zumos-app.xml` and install it on the iPad.
- **Media:** video is expected in H.264 (`.mov` / `.mp4`) inside the `data` folders, with the file names used by the ActionScript code.
- **Build (example):** use the AIR SDK `amxmlc`/`adt` toolchain, or open the matching `.fla` in Animate and publish for the AIR runtime.

The kiosk applications were designed for a closed local network and a fixed hardware setup; they are not web applications and are not expected to run without that hardware.

## Disclaimer

This software is provided **"as is"**, without any warranty of any kind, express or implied. No liability is accepted for errors, malfunctions or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

## Large files / multimedia assets

> **Large files / multimedia assets**: files larger than 100 MB are not stored in this repository due to size. They are distributed as five split volumes (each ≤ 1 GiB) that together form `Zumos-DAFSA-assets.zip`.

| Volume | Size (bytes) |
|--------|-------------:|
| `Zumos-DAFSA-assets.part01.zipbin` | 1,073,741,824 |
| `Zumos-DAFSA-assets.part02.zipbin` | 1,073,741,824 |
| `Zumos-DAFSA-assets.part03.zipbin` | 1,073,741,824 |
| `Zumos-DAFSA-assets.part04.zipbin` | 1,073,741,824 |
| `Zumos-DAFSA-assets.part05.zipbin` | 374,469,587 |

Download all five volumes, concatenate them **in order**, verify the SHA-256 and extract the resulting ZIP into the **project root** (the folder that contains `dev/`), preserving the folder structure (e.g. `dev/robotBolas/material/...`).

**Windows (Command Prompt):**

```bat
copy /b Zumos-DAFSA-assets.part01.zipbin+Zumos-DAFSA-assets.part02.zipbin+Zumos-DAFSA-assets.part03.zipbin+Zumos-DAFSA-assets.part04.zipbin+Zumos-DAFSA-assets.part05.zipbin Zumos-DAFSA-assets.zip
certutil -hashfile Zumos-DAFSA-assets.zip SHA256
```

**Windows (PowerShell):**

```powershell
$out = 'Zumos-DAFSA-assets.zip'
if (Test-Path $out) { Remove-Item $out }
Get-ChildItem 'Zumos-DAFSA-assets.part*.zipbin' | Sort-Object Name | ForEach-Object {
  $src = [System.IO.File]::OpenRead($_.FullName)
  $dst = [System.IO.File]::Open($out, 'Append')
  $src.CopyTo($dst); $dst.Dispose(); $src.Dispose()
}
Get-FileHash $out -Algorithm SHA256
```

**Linux / macOS:**

```bash
cat Zumos-DAFSA-assets.part*.zipbin > Zumos-DAFSA-assets.zip
sha256sum Zumos-DAFSA-assets.zip
```

Expected SHA-256 of the reconstructed `Zumos-DAFSA-assets.zip`:

`19CD7E80450A4F74404B698E849BEFD8A17BD011C37E5D1109A352B9C181A162`

Then extract the reconstructed ZIP at the project root.

---

# Zumos DAFSA (Español)

Proyecto de kiosco interactivo para el "Museo de los Zumos" (DAFSA), desarrollado con **Adobe AIR / ActionScript 3** y **Flash (Animate/Flash Professional)**. Incluye el software de varias estaciones de la exposición: un robot proyectado que presenta las actividades y ejecuta el juego de "bolas/vitaminas" (`dev/robotBolas`), y el juego táctil para las iPads en el que los visitantes arrastran fruta a un tetra brik de zumo (`dev/ipads`). Las carpetas `dev/robotBolas/material` y `dev/ipads/material` contienen las fuentes gráficas, de audio y de vídeo utilizadas para producir los recursos finales.

Este es el repositorio fuente publicado como **`Zumos-DAFSA`**.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas. En concreto, las credenciales se han sustituido por marcadores, y las copias de seguridad antiguas, los instaladores de terceros y los archivos de más de 100 MB no se almacenan en este repositorio.

## Requisitos / Cómo ejecutar

- **Lenguaje / runtime:** ActionScript 3 sobre Adobe AIR (los descriptores de aplicación apuntan a AIR 15.0 y 19.0).
- **Herramientas de autor:** Adobe Animate / Flash Professional CC (para abrir los `.fla`) y el SDK de Adobe AIR (para compilar los proyectos `.as` + `*-app.xml`).
- **Estación robot (`dev/robotBolas`):** PC Windows con doble salida de vídeo (pantalla horizontal "didactico" de 1280x800 y proyección vertical "robot" de 800x1280), una cámara USB para la detección de color y un pulsador tipo arcade conectado como tecla `Espacio`. El juego de realidad aumentada se comunica por un socket TCP en el puerto `10000`.
- **Estación iPad (`dev/ipads`):** Adobe AIR para iOS; compilar/empaquetar la app desde `Zumos.as` + `Zumos-app.xml` e instalarla en el iPad.
- **Medios:** se espera vídeo en H.264 (`.mov` / `.mp4`) dentro de las carpetas `data`, con los nombres de archivo que utiliza el código ActionScript.
- **Compilación (ejemplo):** usar la cadena de herramientas del SDK de AIR (`amxmlc`/`adt`) o abrir el `.fla` correspondiente en Animate y publicar para el runtime de AIR.

Las aplicaciones de kiosco se diseñaron para una red local cerrada y un montaje de hardware fijo; no son aplicaciones web y no se espera que funcionen sin ese hardware.

## Aviso

Este software se proporciona **"tal cual"**, sin ningún tipo de garantía, expresa o implícita. No se acepta ninguna responsabilidad por errores, fallos o daños derivados de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).

## Archivos grandes / recursos multimedia

> **Archivos grandes / recursos multimedia**: los archivos de más de 100 MB no se incluyen en este repositorio por su tamaño. Se distribuyen en cinco volúmenes (cada uno ≤ 1 GiB) que juntos forman `Zumos-DAFSA-assets.zip`.

| Volumen | Tamaño (bytes) |
|---------|---------------:|
| `Zumos-DAFSA-assets.part01.zipbin` | 1.073.741.824 |
| `Zumos-DAFSA-assets.part02.zipbin` | 1.073.741.824 |
| `Zumos-DAFSA-assets.part03.zipbin` | 1.073.741.824 |
| `Zumos-DAFSA-assets.part04.zipbin` | 1.073.741.824 |
| `Zumos-DAFSA-assets.part05.zipbin` | 374.469.587 |

Descarga los cinco volúmenes, concaténalos **en orden**, verifica el SHA-256 y extrae el ZIP resultante en la **raíz del proyecto** (la carpeta que contiene `dev/`), manteniendo la estructura de carpetas (p. ej. `dev/robotBolas/material/...`).

**Windows (Símbolo del sistema):**

```bat
copy /b Zumos-DAFSA-assets.part01.zipbin+Zumos-DAFSA-assets.part02.zipbin+Zumos-DAFSA-assets.part03.zipbin+Zumos-DAFSA-assets.part04.zipbin+Zumos-DAFSA-assets.part05.zipbin Zumos-DAFSA-assets.zip
certutil -hashfile Zumos-DAFSA-assets.zip SHA256
```

**Windows (PowerShell):**

```powershell
$out = 'Zumos-DAFSA-assets.zip'
if (Test-Path $out) { Remove-Item $out }
Get-ChildItem 'Zumos-DAFSA-assets.part*.zipbin' | Sort-Object Name | ForEach-Object {
  $src = [System.IO.File]::OpenRead($_.FullName)
  $dst = [System.IO.File]::Open($out, 'Append')
  $src.CopyTo($dst); $dst.Dispose(); $src.Dispose()
}
Get-FileHash $out -Algorithm SHA256
```

**Linux / macOS:**

```bash
cat Zumos-DAFSA-assets.part*.zipbin > Zumos-DAFSA-assets.zip
sha256sum Zumos-DAFSA-assets.zip
```

SHA-256 esperado del `Zumos-DAFSA-assets.zip` reconstruido:

`19CD7E80450A4F74404B698E849BEFD8A17BD011C37E5D1109A352B9C181A162`

Después, extrae el ZIP reconstruido en la raíz del proyecto.
