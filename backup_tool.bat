@echo off
setlocal EnableExtensions
chcp 65001 >nul

set "CONFIG_FILE=backup_config.txt"
set "LOG_FILE=backup_history.log"

goto :MAIN

:MAIN
if "%~1"=="setup" goto :SETUP
if "%~1"=="backup-now" goto :BACKUP_NOW
if "%~1"=="run-auto" goto :RUN_AUTO
if "%~1"=="menu" goto :MENU
if "%~1"=="--menu" goto :MENU
if "%~1"=="" goto :MENU

echo Dastoor namotabar ast.
echo Estefade: backup_tool.bat [setup^|backup-now^|run-auto^|menu]
exit /b 1

:MENU
:MENU_LOOP
cls
echo =============================================
echo Abzar Backup Windows - Menu Adadi
echo 1^) Tanzimat
echo 2^) Backup Fori
echo 3^) Ejraye Backup Khodkar
echo 4^) Namayesh Tanzimat
echo 5^) Namayesh Tarikhche Backup
echo 0^) Khorooj
echo =============================================
set /p CHOICE=Shomare gozine ra vared konid: 

if "%CHOICE%"=="1" goto :SETUP
if "%CHOICE%"=="2" goto :BACKUP_NOW
if "%CHOICE%"=="3" goto :RUN_AUTO
if "%CHOICE%"=="4" goto :SHOW_CONFIG
if "%CHOICE%"=="5" goto :SHOW_LOG
if "%CHOICE%"=="0" exit /b 0

echo Gozine namotabar ast.
timeout /t 2 >nul
goto :MENU_LOOP

:SETUP
echo.
echo [Tanzimat]
set "SRC="
set "DST="
set "AUTO_ENABLED=0"
set "SCHEDULE_TYPE=none"
set "INTERVAL_MINUTES="
set "DAILY_TIME="

set /p SRC=Masir poshe mabda ra vared konid: 
if "%SRC%"=="" (
  echo Masir mabda khali ast.
  goto :SETUP
)
if not exist "%SRC%\" (
  echo Poshe mabda peyda nashod.
  goto :SETUP
)

set /p DST=Masir poshe maghsad backup ra vared konid: 
if "%DST%"=="" (
  echo Masir maghsad khali ast.
  goto :SETUP
)
if not exist "%DST%\" mkdir "%DST%"

set /p ENABLE=Aya backup khodkar faal shavad? (y/n): 
if /I "%ENABLE%"=="y" (
  set "AUTO_ENABLED=1"
  echo Noe zamanbandi ra entekhab konid:
  echo 1^) Har N daghighe
  echo 2^) Roozane dar sa'at HH:MM
  set /p MODE=Shomare ra vared konid (1/2): 

  if "%MODE%"=="1" (
    set "SCHEDULE_TYPE=interval"
    set /p INTERVAL_MINUTES=Tedad daghighe ra vared konid: 
    echo %INTERVAL_MINUTES%| findstr /r "^[1-9][0-9]*$" >nul || (
      echo Meghdar daghighe namotabar ast.
      goto :SETUP
    )
  ) else if "%MODE%"=="2" (
    set "SCHEDULE_TYPE=daily"
    set /p DAILY_TIME=Sa'at roozane ra vared konid (HH:MM): 
    powershell -NoProfile -Command "$t='%DAILY_TIME%'; if([datetime]::TryParseExact($t,'HH:mm',$null,[Globalization.DateTimeStyles]::None,[ref]([datetime]::MinValue))){exit 0}else{exit 1}" >nul
    if errorlevel 1 (
      echo Format sa'at namotabar ast.
      goto :SETUP
    )
  ) else (
    echo Halat zamanbandi namotabar ast.
    goto :SETUP
  )
)

call :SAVE_CONFIG || (
  echo Khata dar zakhire tanzimat.
  if /I "%~1"=="setup" exit /b 1
  timeout /t 2 >nul
  goto :MENU_LOOP
)

echo Tanzimat ba movafaghiat zakhire shod: %CONFIG_FILE%
if /I "%~1"=="setup" exit /b 0
timeout /t 2 >nul
goto :MENU_LOOP

:SAVE_CONFIG
(
  echo set "CFG_SOURCE=%SRC%"
  echo set "CFG_DESTINATION=%DST%"
  echo set "CFG_AUTO_ENABLED=%AUTO_ENABLED%"
  echo set "CFG_SCHEDULE_TYPE=%SCHEDULE_TYPE%"
  echo set "CFG_INTERVAL_MINUTES=%INTERVAL_MINUTES%"
  echo set "CFG_DAILY_TIME=%DAILY_TIME%"
)>"%CONFIG_FILE%"
if errorlevel 1 exit /b 1
exit /b 0

:LOAD_CONFIG
if not exist "%CONFIG_FILE%" (
  echo File tanzimat peyda nashod. Aval setup ra ejra konid.
  exit /b 1
)

set "CFG_SOURCE="
set "CFG_DESTINATION="
set "CFG_AUTO_ENABLED="
set "CFG_SCHEDULE_TYPE="
set "CFG_INTERVAL_MINUTES="
set "CFG_DAILY_TIME="

call "%CONFIG_FILE%"

if "%CFG_SOURCE%"=="" (
  echo Tanzimat naghes ast: mabda sabt nashode.
  exit /b 1
)
if "%CFG_DESTINATION%"=="" (
  echo Tanzimat naghes ast: maghsad sabt nashode.
  exit /b 1
)
exit /b 0

:GET_TIMESTAMP
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TIMESTAMP=%%T"
if "%TIMESTAMP%"=="" exit /b 1
exit /b 0

:LOG_BACKUP
set "LOG_STATUS=%~1"
set "LOG_SOURCE=%~2"
set "LOG_TARGET=%~3"
for /f %%T in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH:mm:ss"') do set "LOG_TIME=%%T"
>>"%LOG_FILE%" echo [%LOG_TIME%] vaziat=%LOG_STATUS% ^| mabda=%LOG_SOURCE% ^| maghsad=%LOG_TARGET%
exit /b 0

:DO_BACKUP
call :LOAD_CONFIG || exit /b 1
if not exist "%CFG_SOURCE%\" (
  echo Poshe mabda peyda nashod: %CFG_SOURCE%
  call :LOG_BACKUP FAILED "%CFG_SOURCE%" "SOURCE_NOT_FOUND"
  exit /b 1
)
if not exist "%CFG_DESTINATION%\" mkdir "%CFG_DESTINATION%"

for %%I in ("%CFG_SOURCE%") do set "SRC_NAME=%%~nI"
call :GET_TIMESTAMP || (
  echo Khata dar sakhte zaman.
  call :LOG_BACKUP FAILED "%CFG_SOURCE%" "TIMESTAMP_ERROR"
  exit /b 1
)

set "TARGET=%CFG_DESTINATION%\backup_%SRC_NAME%_%TIMESTAMP%"
set "TARGET_ROOT=%TARGET%\%SRC_NAME%"
mkdir "%TARGET_ROOT%" >nul 2>&1

xcopy "%CFG_SOURCE%\*" "%TARGET_ROOT%\" /E /I /H /Y >nul
if errorlevel 1 (
  echo Backup namovafagh bood.
  call :LOG_BACKUP FAILED "%CFG_SOURCE%" "%TARGET_ROOT%"
  exit /b 1
)

echo Backup anjam shod: %TARGET_ROOT%
call :LOG_BACKUP SUCCESS "%CFG_SOURCE%" "%TARGET_ROOT%"
exit /b 0

:BACKUP_NOW
call :DO_BACKUP
set "ERR=%ERRORLEVEL%"
if /I "%~1"=="backup-now" exit /b %ERR%
timeout /t 2 >nul
goto :MENU_LOOP

:RUN_AUTO
call :LOAD_CONFIG || (
  if /I "%~1"=="run-auto" exit /b 1
  timeout /t 2 >nul
  goto :MENU_LOOP
)

if not "%CFG_AUTO_ENABLED%"=="1" (
  echo Backup khodkar dar tanzimat faal nist.
  if /I "%~1"=="run-auto" exit /b 1
  timeout /t 2 >nul
  goto :MENU_LOOP
)

echo Backup khodkar shoroo shod. Baraye tavaghof Ctrl+C bezanid.

if /I "%CFG_SCHEDULE_TYPE%"=="interval" goto :RUN_INTERVAL
if /I "%CFG_SCHEDULE_TYPE%"=="daily" goto :RUN_DAILY

echo Noe zamanbandi dar tanzimat namotabar ast.
if /I "%~1"=="run-auto" exit /b 1
timeout /t 2 >nul
goto :MENU_LOOP

:RUN_INTERVAL
:RUN_INTERVAL_LOOP
call :DO_BACKUP
if errorlevel 1 (
  echo Backup khata dad. 60 sanie bad talash mojadad...
  timeout /t 60 >nul
  goto :RUN_INTERVAL_LOOP
)
set /a WAIT_SECONDS=%CFG_INTERVAL_MINUTES%*60
if %WAIT_SECONDS% LEQ 0 set "WAIT_SECONDS=60"
timeout /t %WAIT_SECONDS% >nul
goto :RUN_INTERVAL_LOOP

:RUN_DAILY
:RUN_DAILY_LOOP
for /f %%N in ('powershell -NoProfile -Command "Get-Date -Format HH:mm"') do set "NOW_HM=%%N"
if "%NOW_HM%"=="%CFG_DAILY_TIME%" (
  call :DO_BACKUP
  timeout /t 61 >nul
)
timeout /t 20 >nul
goto :RUN_DAILY_LOOP

:SHOW_CONFIG
if not exist "%CONFIG_FILE%" (
  echo File tanzimat peyda nashod.
  timeout /t 2 >nul
  goto :MENU_LOOP
)
echo.
type "%CONFIG_FILE%"
echo.
pause
goto :MENU_LOOP

:SHOW_LOG
if not exist "%LOG_FILE%" (
  echo Hanooz hich backupi sabt nashode ast.
  timeout /t 2 >nul
  goto :MENU_LOOP
)
echo.
type "%LOG_FILE%"
echo.
pause
goto :MENU_LOOP
