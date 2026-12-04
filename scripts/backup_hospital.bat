@echo off
REM ============================================================
REM  Backup automatico de la base de datos "sistema_hospitalario"
REM  - Genera un archivo .backup con fecha y hora en el nombre
REM  - Borra los backups con mas de DIAS_RETENCION dias
REM  - Escribe un registro en backups\backup.log
REM ============================================================

REM ---------- CONFIGURACION (ajusta solo esto) ----------
set "PG_BIN=C:\Program Files\PostgreSQL\16\bin"
set "DB_HOST=localhost"
set "DB_PORT=5432"
set "DB_NAME=sistema_hospitalario"
set "DB_USER=postgres"
set "DIAS_RETENCION=7"
REM La contrasena se toma de la variable de entorno HOSPITAL_DB_PASSWORD
REM (la misma que usa la app). No la escribas en este archivo.
REM -------------------------------------------------------

set "PGPASSWORD=%HOSPITAL_DB_PASSWORD%"
set "BACKUP_DIR=%~dp0backups"
set "LOG=%BACKUP_DIR%\backup.log"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

REM Fecha y hora sin depender del idioma de Windows
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm"') do set "FECHA=%%i"

set "ARCHIVO=%BACKUP_DIR%\%DB_NAME%_%FECHA%.backup"

echo [%date% %time%] Iniciando backup de %DB_NAME% >> "%LOG%"

"%PG_BIN%\pg_dump.exe" -h %DB_HOST% -p %DB_PORT% -U %DB_USER% -F c -f "%ARCHIVO%" %DB_NAME% 2>> "%LOG%"

if errorlevel 1 (
    echo [%date% %time%] ERROR: el backup fallo >> "%LOG%"
    if exist "%ARCHIVO%" del "%ARCHIVO%"
    exit /b 1
)

echo [%date% %time%] OK: %ARCHIVO% >> "%LOG%"

REM Limpieza de backups antiguos
forfiles /p "%BACKUP_DIR%" /m *.backup /d -%DIAS_RETENCION% /c "cmd /c del @path" >nul 2>&1
echo [%date% %time%] Limpieza de backups con mas de %DIAS_RETENCION% dias completada >> "%LOG%"

exit /b 0