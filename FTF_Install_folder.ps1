Add-Type -AssemblyName PresentationCore,PresentationFramework,System.Windows.Forms

$dialog = New-Object System.Windows.Forms.FolderBrowserDialog
$dialog.Description = "Select a folder to download the Automation Framework"

if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
    $selectedDirectory = $dialog.SelectedPath
    Write-Host "$selectedDirectory"
}
else {
    $selectedDirectory = ""
    Write-Host $selectedDirectory
}
