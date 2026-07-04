# dvrcli

CLI en Bash para flujos de edición de video con **DaVinci Resolve**: inicializa
proyectos, verifica dependencias, convierte material para edición (DNxHD) y
exporta versiones optimizadas para web (H.264/AAC).

Reemplaza la antigua suite de scripts independientes (`drinit`, `drcheck`,
`drimport`, `drweb`) por un único ejecutable con subcomandos.

## Requisitos

- Bash 4+
- [ffmpeg](https://ffmpeg.org/) (con soporte para `dnxhd` y `libx264`)

## Instalación

```bash
git clone https://github.com/Winareku/dvrcli.git
cd dvrcli
./install.sh
```

- Si lo ejecutas como usuario normal, se instala en `~/.local/bin` y
  `~/.local/lib/dvrcli`.
- Si lo ejecutas como root, se instala en `/usr/local/bin` y
  `/usr/local/lib/dvrcli`.

El instalador te avisará si `~/.local/bin` no está en tu `PATH` e indicará
cómo agregarlo.

## Actualización

Vuelve a ejecutar el instalador desde una copia actualizada del repositorio;
sobrescribe el ejecutable y las librerías existentes:

```bash
git pull
./install.sh
```

## Desinstalación

```bash
./uninstall.sh
```

Esto elimina el ejecutable y las librerías. Los proyectos ya creados
(carpetas `raw/`, `converted/`, etc. y el archivo `.drproject`) no se tocan.

## Uso

```bash
dvrcli                 # Menú interactivo
dvrcli init [nombre]   # Inicializa un proyecto en el directorio actual
dvrcli check           # Verifica dependencias, encoders y proyecto actual
dvrcli import          # Convierte raw/ → converted/ (DNxHD)
dvrcli web             # Exporta exports/ → web/ (H.264/AAC)
dvrcli help            # Ayuda
dvrcli version         # Versión instalada
```

### Menú interactivo

Ejecutar `dvrcli` sin argumentos abre un menú simple, sin dependencias
externas:

```
==================================
 DVRCLI - DaVinci Resolve Workflow
==================================
1) Crear proyecto
2) Verificar proyecto
3) Importar videos
4) Optimizar exportación web
5) Ayuda
0) Salir

Seleccione una opción:
```

## Comandos disponibles

| Comando         | Descripción                                                        |
|-----------------|---------------------------------------------------------------------|
| `dvrcli init`   | Crea la estructura de carpetas del proyecto y el archivo `.drproject` |
| `dvrcli check`  | Verifica ffmpeg, encoders disponibles y estado del proyecto actual |
| `dvrcli import` | Convierte video de `raw/` a `converted/` en DNxHD (3 perfiles de calidad) |
| `dvrcli web`    | Exporta de `exports/` a `web/` en H.264/AAC (3 perfiles de calidad) |

## Ejemplos

```bash
mkdir "Proyecto Cliente X" && cd "$_"
dvrcli init

cp /media/tarjeta/*.mov raw/
dvrcli import

# ... edición en DaVinci Resolve, exportando a exports/ ...

dvrcli web
```

## Estructura de carpetas creada por `init`

```
mi-proyecto/
├── raw/            # Material original sin procesar
├── converted/      # Material convertido a DNxHD (listo para editar)
├── exports/        # Renders finales exportados desde DaVinci Resolve
├── web/            # Versiones optimizadas para publicar en la web
├── resolve/        # Proyecto/archivos de DaVinci Resolve
├── audio/          # Pistas de audio, música, VO
├── logs/           # Historial de operaciones (dvrcli.log)
└── .drproject      # Metadatos del proyecto (nombre, fecha, host)
```

## Flujo de trabajo recomendado

```
dvrcli init
      │
      ▼
Copiar videos a raw/
      │
      ▼
dvrcli import
      │
      ▼
Editar en DaVinci Resolve
      │
      ▼
Exportar a exports/
      │
      ▼
dvrcli web
      │
      ▼
Archivo listo para publicar
```

## Estructura del proyecto (repositorio)

```
dvrcli/
├── bin/
│   └── dvrcli          # Punto de entrada: parsea argumentos y arma el menú
├── lib/
│   ├── utils.sh         # Colores, mensajes (dr_ok/dr_fail/...), logging
│   ├── project.sh       # Noción de "proyecto" (.drproject, carpetas)
│   └── commands.sh       # cmd_init, cmd_check, cmd_import, cmd_web
├── install.sh
├── uninstall.sh
├── README.md
├── LICENSE
├── .gitignore
└── CHANGELOG.md
```

## Extender dvrcli

Agregar un nuevo subcomando (por ejemplo `dvrcli archive`) requiere solo dos
cambios:

1. Definir `cmd_archive()` en `lib/commands.sh`.
2. Agregar el caso `archive) cmd_archive "$@" ;;` en el `case` de `main()`
   dentro de `bin/dvrcli` (y, opcionalmente, una entrada en el menú
   interactivo).

No es necesario tocar `utils.sh`, `project.sh` ni el instalador.

## Licencia

MIT — ver [LICENSE](LICENSE).
