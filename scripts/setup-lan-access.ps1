<#
.SYNOPSIS
    Configures Windows Firewall and WSL2 networking to allow LAN devices (AMD E-350 / Atom 330)
    to access the Alpaquita v1 package repository hosted in WSL.

.DESCRIPTION
    This script provides two ways to expose WSL2 services to your local network:
    1. Mirrored Networking (Recommended for Windows 11 / WSL 2+):
       Ports opened inside WSL are automatically available on your Windows host IP.
    2. Port Proxy (Fallback for standard NAT):
       Uses 'netsh interface portproxy' to forward host TCP port 8080 to WSL.

.NOTES
    Must be run as Administrator if adding firewall or portproxy rules.
#>

[CmdletBinding()]
param (
    [int]$Port = 8080,
    [ValidateSet("Mirrored", "PortProxy")]
    [string]$Mode = "Mirrored"
)

Write-Host "=== Setting up LAN Access for Alpaquita Repository (Port $Port) ===" -ForegroundColor Cyan

# 1. Add / Verify Windows Firewall Rule
Write-Host "`n[1/2] Configuring Windows Defender Firewall rule for TCP port $Port..." -ForegroundColor Yellow
$RuleName = "Alpaquita Repository (Port $Port)"
$ExistingRule = Get-NetFirewallRule -DisplayName $RuleName -ErrorAction SilentlyContinue

if ($ExistingRule) {
    Write-Host "  Firewall rule '$RuleName' already exists." -ForegroundColor Green
} else {
    try {
        New-NetFirewallRule -DisplayName $RuleName `
            -Direction Inbound `
            -LocalPort $Port `
            -Protocol TCP `
            -Action Allow `
            -Profile Any `
            -Description "Allow LAN access to Alpaquita x86-64-v1 package repository" | Out-Null
        Write-Host "  Successfully created inbound firewall rule '$RuleName'." -ForegroundColor Green
    } catch {
        Write-Warning "  Failed to create firewall rule. Ensure you are running PowerShell as Administrator."
        Write-Warning "  Error: $_"
    }
}

# 2. Configure WSL Networking
if ($Mode -eq "Mirrored") {
    Write-Host "`n[2/2] Configuring WSL2 Mirrored Networking in %USERPROFILE%\.wslconfig..." -ForegroundColor Yellow
    $WslConfigPath = "$env:USERPROFILE\.wslconfig"
    $ConfigContent = ""

    if (Test-Path $WslConfigPath) {
        $ConfigContent = Get-Content $WslConfigPath -Raw
    }

    if ($ConfigContent -match "networkingMode\s*=\s*mirrored") {
        Write-Host "  networkingMode=mirrored is already configured in $WslConfigPath." -ForegroundColor Green
    } else {
        if ($ConfigContent -match "\[wsl2\]") {
            $NewContent = $ConfigContent -replace "\[wsl2\]", "[wsl2]`nnetworkingMode=mirrored"
        } else {
            $NewContent = "[wsl2]`nnetworkingMode=mirrored`n`n" + $ConfigContent
        }
        Set-Content -Path $WslConfigPath -Value $NewContent.Trim()
        Write-Host "  Updated $WslConfigPath with networkingMode=mirrored." -ForegroundColor Green
        Write-Host "  NOTE: Restart WSL for this setting to take effect: wsl --shutdown" -ForegroundColor Magenta
    }
} else {
    Write-Host "`n[2/2] Configuring Windows Port Proxy (NAT mode)..." -ForegroundColor Yellow
    try {
        $WslIp = (wsl.exe -d Alpaquita-Glibc -- hostname -I).Trim().Split()[0]
        if (-not $WslIp) {
            throw "Unable to determine WSL IP address."
        }
        Write-Host "  WSL IP detected: $WslIp" -ForegroundColor Cyan
        netsh interface portproxy delete v4tov4 listenport=$Port listenaddress=0.0.0.0 2>$null | Out-Null
        netsh interface portproxy add v4tov4 listenport=$Port listenaddress=0.0.0.0 connectport=$Port connectaddress=$WslIp
        Write-Host "  Forwarding 0.0.0.0:$Port -> $WslIp`:$Port" -ForegroundColor Green
    } catch {
        Write-Warning "  Failed to configure port proxy. Error: $_"
    }
}

# Display Local IP Address
$LocalIp = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {
    $_.InterfaceAlias -notmatch "vEthernet|Loopback" -and $_.IPAddress -notmatch "^169\.254"
} | Select-Object -First 1).IPAddress

Write-Host "`n======================================================================" -ForegroundColor Cyan
Write-Host " Setup complete! Your Windows host LAN IP is: $LocalIp" -ForegroundColor Green
Write-Host " When serve-repo.sh is running in WSL, clients can connect to:" -ForegroundColor Green
Write-Host "   http://$LocalIp`:$Port/" -ForegroundColor White
Write-Host "======================================================================`n" -ForegroundColor Cyan
