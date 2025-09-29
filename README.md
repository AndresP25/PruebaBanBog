# PruebaBanBog
Repositorio para prueba técnica Bango de Bogotá

Este ejercicio requiere un entorno Linux (o WSL en Windows).
Antes de empezar, define la ruta base donde alojarás el proyecto (sin incluir la carpeta del proyecto).

## Pasos de ejecución

### Paso 1: Permisos de ejecución

Concede permisos a la shell: `chmod +x run_etl.sh`

### Paso 2: Iniciar cron

Arranca el servicio: `sudo service cron start`

### Paso 3: Comandos de uso

Instalar (instala dependencias y programa la ejecución automática): `./run_etl.sh install "tu_ruta_sin_el_proyecto"`

Ver el estado del crontab: `./run_etl.sh status`

Ver el log en tiempo real: `./run_etl.sh tail_log`

Desinstalar (elimina el crontab y limpia recursos): `./run_etl.sh uninstall`


### Nota: Reemplaza "tu_ruta_sin_el_proyecto" por la ruta base donde está (o estará) la carpeta del proyecto. Por ejemplo: `/home/usuario/Proyectos` o `/mnt/c/Users/TuUsuario/Desktop`.
