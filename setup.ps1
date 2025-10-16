# Run this command if no execution policy error: Set-ExecutionPolicy RemoteSigned -Scope CurrentUser

# Util function
function Write-Start {
    param($msg)
    Write-Host (">> "+$msg) -ForegroundColor Green
}

function Write-Done { Write-Host "DONE" -ForegroundColor Blue; Write-Host }

# Start
Start-Process -Write powershell -verb runas -ArgumentList "Set-ItemProperty -Path REGISTRY::HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\Policies\System -Name ConsentPromptBehaviorAdmin -Value 0"

Write-Start -msg "Installing Scoop..."
if (Get-Command scoop -errorAction SilentlyContinue)
{
    Write-Warning "Scoop already installed"
}
else {
    Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
    irm get.scoop.sh | iex
}
Write-Done

Write-Start -msg "Intializing Scoop..."
    scoop install git
    scoop bucket add extras
    scoop bucket add nerd-fonts
    scoop bucket add java
    scoop update
Write-Done

Write-Start -msg "Installing Scoop's packages"
    scoop install <# Web brower #>  googlechrome
    scoop install <# Tools #>       alacritty ripgrep
    scoop install <# Coding #>      neovim vscode gcc python
Write-Done

Write-Start -msg "Configuring alacritty"
    $DestinationPath = "~\AppData\Roaming\alacritty"
    If (-not (Test-Path $DestinationPath)) {
            New-Item -ItemType Directory -Path $DestinationPath -Force
    }
    Copy-Item ".\.config\alacritty\alacritty.yml" -Destination $DestinationPath -Force
Write-Done

Write-Start -msg "Configuring Neovim"
    $DestinationPath = "$env:LOCALAPPDATA\nvim"
    If (-not (Test-Path $DestinationPath)) {
        New-Item -ItemType Directory -Path $DestinationPath -Force
    }
    if (Test-Path $DestinationPath) {
        Move-Item $DestinationPath "$DestinationPath.bak" -Force
    }
    git clone https://github.com/LazyVim/starter $env:LOCALAPPDATA\nvim

    Remove-Item "$env:LOCALAPPDATA\nvim\.git" -Recurse -Force
    if (Test-Path ".\.config\nvim") {
        Copy-Item ".\.config\nvim\*" -Destination $DestinationPath -Force
    }
Write-Done

Write-Start -msg "Configuring VSCode"
    code --install-extension PKief.material-icon-theme
Write-Done