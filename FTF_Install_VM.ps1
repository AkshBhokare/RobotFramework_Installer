$lastExitCode = '0'
$progressPreference = 'SilentlyContinue'
$chromeInstallerUrl = 'https://dl.google.com/chrome/install/ChromeStandaloneSetup64.exe'
$chromeInstallerPath = $env:TEMP + '\chrome_installer.exe' 
$gitInstallerUrl = 'https://github.com/git-for-windows/git/releases/download/v2.41.0.windows.1/Git-2.41.0-64-bit.exe'
$gitInstallerPath = $env:TEMP + '\GitInstaller.exe'
$pythonInstallerUrl = 'https://www.python.org/ftp/python/3.11.5/python-3.11.5-amd64.exe'
$pythonInstallerPath = $env:TEMP + '\python_installer.exe'
$selectedDirectory = 'C:/Robot_Framework'
$AutomationSuiteDir = 'C:/Robot_Framework/Robot-Framework'
$PIP_INSTALL_PATH = 'C:/Robot_Framework/Robot-Framework/Resources/install.py'

## Python Modules Install
function python-module-install {
	Handle-Pip-Install
}

function InstallRequirementsWithPipWheel($path_req) {
	return Start-Process -FilePath "C:\Python311\python" $path_req -Wait;
}

function Handle-Pip-Install()
{
	Write-Host "`nInstalling required modules with pip (wheel packages)";
	InstallRequirementsWithPipWheel $PIP_INSTALL_PATH;
}

try {
	# Chrome Install
    "Installing Google Chrome, please wait..."
    Invoke-WebRequest -Uri "$chromeInstallerUrl" -OutFile "$chromeInstallerPath"
    if ($lastExitCode -ne "0") { throw "'chrome install' failed" }
    Start-Process -FilePath "$chromeInstallerPath" -ArgumentList '/silent /install' -Wait
    "Google Chrome installed successfully."
	
	# Git Install
    "Installing Git for Windows, please wait..."
    Invoke-WebRequest -Uri "$gitInstallerUrl" -OutFile "$gitInstallerPath"
    if ($lastExitCode -ne "0") { throw "'git install' failed" }
    Start-Process -FilePath "$gitInstallerPath" -ArgumentList '/SILENT /COMPONENTS="icons,ext\reg\shellhere,assoc,assoc_sh"' -Wait
    "Git for Windows installed successfully."
	
	# Python Install
    Write-Host "Installing Python 3.11.3, please wait..."
    Invoke-WebRequest -Uri "$pythonInstallerUrl" -OutFile "$pythonInstallerPath"
    if ($lastExitCode -ne 0) { throw "'Python install' failed" }
    Start-Process -FilePath "$pythonInstallerPath" -ArgumentList "/quiet InstallAllUsers=1 PrependPath=1 TargetDir=C:\Python311 InstallLauncherAllUsers=0" -Wait
    "Python 3.11.3 installed successfully."
	
    # Create necessary folders
    # Create target folders (force in case they already exist)
    $null = New-Item -Path "$selectedDirectory" -ItemType Directory -Force
    $null = New-Item -Path "$AutomationSuiteDir" -ItemType Directory -Force

    # Clone Robot Framework Repository
    Write-Host "Cloning the Robot Framework repository to $AutomationSuiteDir."
    git clone "https://github.com/AkshBhokare/Robot-Framework.git" $AutomationSuiteDir -q
    if ($lastExitCode -ne 0) {
        Write-Host -ForegroundColor Red "Failed to clone repository. Please check your internet connection."
        exit 1
    }
    Write-Host "Robot Framework repository cloned successfully."

    Write-Host "Setting Environment Variables"
    $envPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::Machine)
    $userenvPath = [Environment]::GetEnvironmentVariable("PATH", [EnvironmentVariableTarget]::User)
    $newEnvPath = "$AutomationSuiteDir;$AutomationSuiteDir/Libraries;$AutomationSuiteDir/Libraries/Selenium;$AutomationSuiteDir/Libraries/Selenium/SeleniumLibraryExtended;$AutomationSuiteDir/ExternalTools/Drivers;$envPath;$userenvPath"
    $pythonPath = "$AutomationSuiteDir;$AutomationSuiteDir/Libraries;$AutomationSuiteDir/Libraries/Selenium;$AutomationSuiteDir/Libraries/Selenium/SeleniumLibraryExtended;$AutomationSuiteDir/ExternalTools/Drivers"
    [Environment]::SetEnvironmentVariable("PATH", $newEnvPath, [EnvironmentVariableTarget]::User)
    [Environment]::SetEnvironmentVariable("PYTHONPATH", $pythonPath, [EnvironmentVariableTarget]::User)

    Write-Host "Installing required python modules."
	python-module-install
	Write-Host -ForegroundColor Green "Done."
    exit 0 # success
} catch {
	"⚠️ Error in line $($_.InvocationInfo.ScriptLineNumber): $($Error[0])"
	exit 1
}
