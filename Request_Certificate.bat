@echo off
setlocal enabledelayedexpansion

REM Clear the console
cls

REM Define the base path where the script is located
set "basePath=%~dp0"
set "RANDFILE=%basePath%random_state" REM Set the RANDFILE variable

REM Prompt for the relative path to the CNF file
set /p relativeCnfPath="Enter the relative path to the CNF file (e.g., AOE\CMX\dev\cmx-eu-pp.corp.intraxa\cnf.cnf): "

REM Combine the base path with the relative CNF path
set "cnfFilePath=%basePath%%relativeCnfPath%"

REM Check if the CNF file exists
if not exist "!cnfFilePath!" (echo ERROR: CNF file does not exist at: !cnfFilePath! exit /b)

REM Extract the output password from the CNF file
for /f "tokens=2 delims==" %%p in ('findstr "output_password=" "!cnfFilePath!"') do set "keyPassword=%%p"

REM Get the directory of the CNF file
for %%F in ("!cnfFilePath!") do set "cnfDir=%%~dpF"

REM Get the common name from the CNF file path
for %%F in ("!cnfFilePath!") do set "cnName=%%~nF"

REM Get the current year
REM OLD WINDOWS COMMAND: for /f "tokens=1 delims= " %%Y in ('wmic os get localdatetime ^| find "."') do set "currentYear=%%Y"
REM New for WIndows 11 Powershell
for /f %%Y in ('powershell -NoProfile -Command "(Get-Date).Year"') do set "currentYear=%%Y"
set "currentYear=!currentYear:~0,4!"

REM Define the output folder path for the current year
set "outputFolderPath=!cnfDir!\!cnName!_!currentYear!"

REM Check if the folder already exists
if exist "!outputFolderPath!" (
 echo ERROR: Folder already exists at: !outputFolderPath!
 exit /b
) else (
 REM Create the new folder for the current year
 mkdir "!outputFolderPath!"
)

REM Define paths for CSR, private key, and key pass
set "csrFilePath=!outputFolderPath!\!cnName!_!currentYear!.csr"
set "privateKeyPath=!outputFolderPath!\!cnName!_!currentYear!.key"

REM Generate the CSR using OpenSSL
openssl req -new -sha256 -out "!csrFilePath!" -keyout "!privateKeyPath!" -passout pass:!keyPassword! -config "!cnfFilePath!"

REM Check if the CSR was created successfully
if exist "!csrFilePath!" (
 echo.
 echo CSR file created successfully at: !csrFilePath!
 echo Private key created at: !privateKeyPath!
 echo Key password is: !keyPassword!
 echo randfile: %basePath%
) else (
 echo.
 echo Failed to create CSR file.
)

endlocal