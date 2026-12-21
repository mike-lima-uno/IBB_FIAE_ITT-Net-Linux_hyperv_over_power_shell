<#
.SYNOPSIS
    Creates one Hyper-V VM (Generation 2) that boots from an ISO image.

.DESCRIPTION
    Complete example of the article 30_complete_example.md.
    4 GB static RAM, 20 GB dynamic disk, 2 vCPUs, Secure Boot off,
    checkpoints off, ISO as first boot device.
    Run from an elevated PowerShell (Run as administrator).

.EXAMPLE
    .\scripts\create_vm.ps1 -VMName "client01" -ISOPath "C:\ISO\ubuntu-26.04-live-server-amd64.iso"

.EXAMPLE
    .\scripts\create_vm.ps1 -VMName "client01" -ISOPath "C:\ISO\ubuntu.iso" -Start -Connect
#>
[CmdletBinding()]
param(
    [string]$VMName = "Ubuntu-Server",
    [string]$ISOPath = "C:\ISO\ubuntu-26.04-live-server-amd64.iso",
    [string]$SwitchName = "Default Switch",
    [string]$BasePath = "C:\Hyper-V",
    [long]$MemoryBytes = 4GB,
    [long]$DiskBytes = 20GB,
    [int]$ProcessorCount = 2,
    [switch]$Start,
    [switch]$Connect
)

Set-StrictMode -Version Latest

$VMPath = Join-Path $BasePath $VMName
$VHDXPath = Join-Path $VMPath "$VMName.vhdx"

try {
    if (-not (Test-Path $ISOPath)) {
        throw "ISO file not found: $ISOPath"
    }

    if (Get-VM -Name $VMName -ErrorAction SilentlyContinue) {
        throw "A VM named '$VMName' already exists."
    }

    if (-not (Get-VMSwitch -Name $SwitchName -ErrorAction SilentlyContinue)) {
        throw "Virtual switch not found: $SwitchName"
    }

    if (Test-Path $VHDXPath) {
        throw "The virtual disk already exists: $VHDXPath"
    }

    New-Item -ItemType Directory -Path $VMPath -Force | Out-Null

    New-VM `
        -Name $VMName `
        -Generation 2 `
        -MemoryStartupBytes $MemoryBytes `
        -NewVHDPath $VHDXPath `
        -NewVHDSizeBytes $DiskBytes `
        -Path $BasePath `
        -SwitchName $SwitchName `
        -ErrorAction Stop | Out-Null

    Set-VMProcessor -VMName $VMName -Count $ProcessorCount
    Set-VMMemory    -VMName $VMName -DynamicMemoryEnabled $false
    Set-VMFirmware  -VMName $VMName -EnableSecureBoot Off
    Set-VM          -Name $VMName -CheckpointType Disabled -AutomaticStartAction Nothing

    Add-VMDvdDrive -VMName $VMName -Path $ISOPath
    $DVD = Get-VMDvdDrive -VMName $VMName
    Set-VMFirmware -VMName $VMName -FirstBootDevice $DVD

    Write-Host "VM created successfully: $VMName" -ForegroundColor Green

    Get-VM -Name $VMName |
        Select-Object Name, State, Generation, MemoryStartup, ProcessorCount, CheckpointType

    if ($Start) {
        Start-VM -Name $VMName
    }

    if ($Connect) {
        Start-Process "vmconnect.exe" -ArgumentList "localhost", $VMName
    }
}
catch {
    Write-Error "VM creation failed: $($_.Exception.Message)"
}
