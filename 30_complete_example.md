# Hyper-V over PowerShell - A Complete Example

<!-- vscode-markdown-toc -->
* 1. [The script](#Thescript)
* 2. [Running the script](#Runningthescript)
* 3. [What this example demonstrates](#Whatthisexampledemonstrates)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

The following script brings together everything from the previous articles. It creates one Hyper-V VM with 4 GB of RAM, 20 GB of storage, two virtual processors, Secure Boot disabled, checkpoints disabled, and an ISO image as the first boot device.

The script is also available as a file: [`scripts/create_vm.ps1`](scripts/create_vm.ps1).

##  1. <a name='Thescript'></a>The script

```powershell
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
```

The block `<# ... #>` at the top is a *comment-based help*. PowerShell shows it with:

```powershell
Get-Help .\scripts\create_vm.ps1 -Full
```

##  2. <a name='Runningthescript'></a>Running the script

```powershell
# with the default values
.\scripts\create_vm.ps1

# with your own values, then start the VM and open its window
.\scripts\create_vm.ps1 `
    -VMName "client01" `
    -ISOPath "C:\ISO\ubuntu-26.04-desktop-amd64.iso" `
    -MemoryBytes 4GB `
    -DiskBytes 30GB `
    -Start `
    -Connect
```

`[switch]` parameters such as `-Start` and `-Connect` are `$false` unless you write them.

If you cannot run script files (see [Execution Policy](00_ps_basics_-_variables_and_scripting.md#ExecutionPolicy)), copy the lines between `try {` and `}` into the console after setting the variables by hand.

##  3. <a name='Whatthisexampledemonstrates'></a>What this example demonstrates

* variables and parameters with default values ([00](00_ps_basics_-_variables_and_scripting.md))
* conditions and validation before changing anything ([01](01_ps_basics_-_conditional_statements_and_loops.md))
* paths with `Join-Path` and `Test-Path` ([02](02_ps_basics_-_navigation_and_commands.md))
* `Set-StrictMode` and safe defaults ([03](03_ps_basics_-_best_practices.md))
* Hyper-V commands ([10](10_hyperv_basic_commands.md), [20](20_hyperv_creating_vm.md))
* error handling with `try`/`catch` and `-ErrorAction Stop` ([12](12_hyperv_outputs_and_logs.md))
* starting external programs (`vmconnect.exe`)

PowerShell becomes significantly more powerful when commands are combined through the pipeline and when scripts are written to work with objects. A good progression is to learn the basic commands first, then practice filtering, selecting, exporting, error handling, and automation with real administrative tasks.

A large, real use of these techniques is the companion repository [IBB_FIAE_ITT-Net-Linux_hyperv_system_simulation](https://github.com/mike-lima-uno/IBB_FIAE_ITT-Net-Linux_hyperv_system_simulation), which builds a complete lab network with firewall, clients, and servers.

---

Previous: [Cloning a VM](21_hyperv_cloning_vm.md) | Back to the [README](README.md)
