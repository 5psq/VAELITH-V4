<#
    ██╗   ██╗ █████╗ ███████╗██╗     ██╗████████╗██╗  ██╗
    VAELITH Forensic Scanner — V4 COMPLETE OPTIMIZED
#>

# --- ELEVATION CHECK ---
$id = [System.Security.Principal.WindowsIdentity]::GetCurrent()
$p  = New-Object System.Security.Principal.WindowsPrincipal($id)
if (-not $p.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Run as Administrator."
    Read-Host "Press Enter"
    exit
}

# --- SYSTEM PROFILE ---
$os  = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
$cs  = Get-CimInstance Win32_ComputerSystem
$bios= Get-CimInstance Win32_BIOS
$totalRam=[math]::Round($cs.TotalPhysicalMemory/1GB,2)

Clear-Host
Write-Host "=========== VAELITH V4 ===========" -ForegroundColor Cyan
Write-Host "Machine : $env:COMPUTERNAME"
Write-Host "User    : $env:USERNAME"
Write-Host "OS      : $($os.Caption)"
Write-Host "CPU     : $($cpu.Name)"
Write-Host "GPU     : $($gpu.Name)"
Write-Host "RAM     : $totalRam GB"
Write-Host "BIOS    : $($bios.SerialNumber)"
Write-Host "Reset   : $($os.InstallDate)"
Write-Host "Boot    : $($os.LastBootUpTime)"
Write-Host "================================="
Read-Host "Press Enter"

function SystemCheck {
    $os=Get-CimInstance Win32_OperatingSystem
    $cpu=Get-CimInstance Win32_Processor|Select-Object -First 1
    $gpu=Get-CimInstance Win32_VideoController|Select-Object -First 1
    Clear-Host
    Write-Host "SYSTEM CHECK" -ForegroundColor Cyan
    Write-Host "OS  : $($os.Caption)"
    Write-Host "CPU : $($cpu.Name)"
    Write-Host "GPU : $($gpu.Name)"
    Read-Host "Enter"
}

function DeepScanner {
    Clear-Host
    $term=Read-Host "Search term"
    if([string]::IsNullOrWhiteSpace($term)){return}
    $regex=[regex]::Escape($term)
    Write-Host "`nScanning..." -ForegroundColor Yellow

    $roots=@(
        "$env:APPDATA",
        "$env:LOCALAPPDATA",
        "$env:USERPROFILE\Desktop",
        "$env:USERPROFILE\Documents",
        "$env:USERPROFILE\Downloads",
        "$env:WINDIR\Prefetch"
    )

    foreach($r in $roots){
        if(Test-Path $r){
            Get-ChildItem $r -Recurse -Force -ErrorAction SilentlyContinue |
            Where-Object {$_.Name -match $regex} |
            ForEach-Object{
                Write-Host "[FOUND] $($_.FullName)" -ForegroundColor Red
            }
        }
    }

    try{
        Get-CimInstance Win32_ShadowCopy -ErrorAction SilentlyContinue|Out-Null
        Write-Host "[OK] ShadowCopy checked" -ForegroundColor Green
    }catch{}

    Read-Host "`nScan complete"
}

while($true){
    Clear-Host
    Write-Host "VAELITH V4 COMPLETE" -ForegroundColor Cyan
    Write-Host "[1] SYSTEM CHECK"
    Write-Host "[2] DEEP SCANNER"
    Write-Host "[3] EXIT"

    switch(Read-Host "Select"){
        "1"{SystemCheck}
        "2"{DeepScanner}
        "3"{exit}
    }
}
