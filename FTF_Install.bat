@echo off

set GITINSTALLER=%INSTALL_DIR%\Git\Git-2.41.0-64-bit.exe
set "GIT_INSTALL_DIR=C:\Program Files\Git"
rem No authentication needed for public repositories

git --version 2>nul

if %errorlevel% equ 0 (
    echo Git is installed on this system.
) else (
	%Windir%\System32\WindowsPowerShell\v1.0\Powershell.exe write-host -foregroundcolor red Git is not installed on this system. Please install to proceed.
	exit /b
)

for /f "usebackq delims=" %%i in (`%Windir%\System32\WindowsPowerShell\v1.0\Powershell.exe -ExecutionPolicy Bypass -File "FTF_Install_folder.ps1"`) do set "selectedDirectory=%%i"
IF "%selectedDirectory%"=="" (
	%Windir%\System32\WindowsPowerShell\v1.0\Powershell.exe write-host -foregroundcolor red No directory selected..
    exit /b
) else (
    echo Selected directory: %selectedDirectory%
)

IF EXIST "%selectedDirectory%\.git" (
    echo Repository already exists.
    git -C "%selectedDirectory%" pull -q "https://github.com/AkshBhokare/Robot-Framework.git"
    echo Repository Updated Successfully
) else (
    echo Cloning the repository to %selectedDirectory%
    git clone "https://github.com/AkshBhokare/Robot-Framework.git" "%selectedDirectory%" -q
    IF NOT %ERRORLEVEL% == 0 (
        %Windir%\System32\WindowsPowerShell\v1.0\Powershell.exe write-host -foregroundcolor red Failed to authenticate with GitHub. Check your credentials.
        exit /b
    )
    echo Done.
)

IF EXIST "%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe" (
    echo Deleting existing python file: %LOCALAPPDATA%\Microsoft\WindowsApps\python.exe
	del %LOCALAPPDATA%\Microsoft\WindowsApps\python.exe
)
IF EXIST "%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe" (
    echo Deleting existing python file: %LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe
	del %LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe
) 
REM IF EXIST "%LOCALAPPDATA%\Programs\Python" (
	REM %Windir%\System32\WindowsPowerShell\v1.0\Powershell.exe write-host -foregroundcolor red Please uninstall the existing Python.
	REM exit /b
REM )

%Windir%\System32\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy ByPass -File "%selectedDirectory%\FTF_Resource\Tools\scripts\FTF_Tools_Install.ps1" -selectedDirectory "%selectedDirectory%"
