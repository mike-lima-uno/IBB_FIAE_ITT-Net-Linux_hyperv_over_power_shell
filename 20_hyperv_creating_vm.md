# Hyper-V over PowerShell - Creating a VM

<!-- vscode-markdown-toc -->
* 1. [Before you start](#Beforeyoustart)
* 2. [Creating ONE virtual machine](#CreatingONEvirtualmachine)
	* 2.1. [Define the variables](#Definethevariables)
	* 2.2. [Create and configure the VM](#CreateandconfiguretheVM)
	* 2.3. [Start and connect](#Startandconnect)
* 3. [Secure Boot and Linux](#SecureBootandLinux)
* 4. [Working with virtual disks](#Workingwithvirtualdisks)
	* 4.1. [Create a standalone virtual disk](#Createastandalonevirtualdisk)
	* 4.2. [Create a VM with an existing disk](#CreateaVMwithanexistingdisk)
	* 4.3. [Add a second disk to a VM](#AddaseconddisktoaVM)
* 5. [Network adapters](#Networkadapters)
* 6. [Removing a VM](#RemovingaVM)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

This article shows how to do through the terminal the things we normally configure in the Hyper-V GUI (*New Virtual Machine Wizard* and *Settings*).

It is not intended to cover all details about scripting in PowerShell. It is assumed that you are comfortable with variables (see [Variables and Scripting](00_ps_basics_-_variables_and_scripting.md)).

##  1. <a name='Beforeyoustart'></a>Before you start

* **Always stop the virtual machine before changing its hardware** (memory, processors, disks, firmware). Most settings cannot be changed while the VM is running.
* Some practices that make things easier (not necessarily better or safer):
    1. Name the virtual disk like the virtual machine, e.g. `client01` and `client01.vhdx`.
    2. Put everything that belongs to a VM in one folder, e.g. `C:\Hyper-V\client01\`.
    3. Use variables: you change the name once, and the whole script follows.

##  2. <a name='CreatingONEvirtualmachine'></a>Creating ONE virtual machine

Basic configuration used here (feel free to change it):

* Generation: 2 (UEFI)
* Virtual switch: `Default Switch` (NAT with internet access)
* RAM: 4 GB, static (dynamic memory disabled)
* Disk: 20 GB, dynamically expanding
* Processors: 2
* Secure Boot: disabled (see [Secure Boot and Linux](#SecureBootandLinux))
* Checkpoints (restore points): disabled
* Boot from the ISO image

###  2.1. <a name='Definethevariables'></a>Define the variables

```powershell
# Settings
$VMName     = "Ubuntu-Server"
$ISOPath    = "C:\ISO\ubuntu-26.04-live-server-amd64.iso"
$VMPath     = "C:\Hyper-V\$VMName"
$VHDXPath   = "$VMPath\$VMName.vhdx"
$SwitchName = "Default Switch"
```

###  2.2. <a name='CreateandconfiguretheVM'></a>Create and configure the VM

```powershell
# Create the VM folder
New-Item -ItemType Directory -Path $VMPath -Force | Out-Null

# Create the VM with 4 GB RAM and a new 20 GB disk
# -Path is the parent folder: Hyper-V creates a subfolder with the VM name for
#  its configuration files, so we use "C:\Hyper-V" and not $VMPath here.
New-VM `
    -Name $VMName `
    -Generation 2 `
    -MemoryStartupBytes 4GB `
    -NewVHDPath $VHDXPath `
    -NewVHDSizeBytes 20GB `
    -Path "C:\Hyper-V" `
    -SwitchName $SwitchName

# Set 2 virtual processors
Set-VMProcessor `
    -VMName $VMName `
    -Count 2

# Disable dynamic memory (the VM always gets exactly 4 GB)
Set-VMMemory `
    -VMName $VMName `
    -DynamicMemoryEnabled $false

# Disable Secure Boot
Set-VMFirmware `
    -VMName $VMName `
    -EnableSecureBoot Off

# Disable checkpoints (restore points)
Set-VM `
    -Name $VMName `
    -CheckpointType Disabled

# Do not start the VM automatically when the host boots
Set-VM `
    -Name $VMName `
    -AutomaticStartAction Nothing

# Add a DVD drive with the ISO image
# (a Generation 2 VM created with New-VM has no DVD drive yet)
Add-VMDvdDrive `
    -VMName $VMName `
    -Path $ISOPath

# Boot from the DVD/ISO first
$DVD = Get-VMDvdDrive -VMName $VMName

Set-VMFirmware `
    -VMName $VMName `
    -FirstBootDevice $DVD

# Show the configuration
Get-VM -Name $VMName |
    Select-Object Name, State, Generation, MemoryStartup, ProcessorCount, CheckpointType
```

**Hint:** PowerShell understands size suffixes: `4GB` is 4,294,967,296 bytes and `20GB` is the same as `20480MB`.

**Hint:** If the VM already has a DVD drive (for example when you run the script a second time), use `Set-VMDvdDrive -VMName $VMName -Path $ISOPath` instead of `Add-VMDvdDrive`.

###  2.3. <a name='Startandconnect'></a>Start and connect

```powershell
Start-VM -Name $VMName
Start-Process "vmconnect.exe" -ArgumentList "localhost", $VMName
```

After the installation, remove the ISO so the VM boots from its disk:

```powershell
Set-VMDvdDrive -VMName $VMName -Path $null
```

##  3. <a name='SecureBootandLinux'></a>Secure Boot and Linux

With Secure Boot enabled, a Generation 2 VM uses by default the template **Microsoft Windows**, which only boots Windows. Linux installers like Ubuntu then stop with a boot error.

You have two options:

```powershell
# Option 1: disable Secure Boot (used in this series - simple)
Set-VMFirmware -VMName $VMName -EnableSecureBoot Off

# Option 2: keep Secure Boot and use the template for Linux (more secure)
Set-VMFirmware -VMName $VMName -EnableSecureBoot On `
    -SecureBootTemplate "MicrosoftUEFICertificateAuthority"
```

Ubuntu boots with option 2. Some other systems (e.g. OPNsense/FreeBSD) need option 1.

##  4. <a name='Workingwithvirtualdisks'></a>Working with virtual disks

###  4.1. <a name='Createastandalonevirtualdisk'></a>Create a standalone virtual disk

Create a dynamically expanding 20 GB virtual disk that is not (yet) attached to any VM:

```powershell
New-VHD `
    -Path "C:\Hyper-V\client01\client01.vhdx" `
    -SizeBytes 20GB `
    -Dynamic
```

A **dynamic** disk starts small and grows up to its maximum size. A **fixed** disk (`-Fixed`) takes all its space immediately, but is a bit faster.

###  4.2. <a name='CreateaVMwithanexistingdisk'></a>Create a VM with an existing disk

Use `-VHDPath` instead of `-NewVHDPath`. This is the basis for [cloning a VM](21_hyperv_cloning_vm.md) by copying its disk.

```powershell
New-VM `
    -Name "client01" `
    -Generation 2 `
    -MemoryStartupBytes 4GB `
    -VHDPath "C:\Hyper-V\client01\client01.vhdx" `
    -Path "C:\Hyper-V" `
    -SwitchName "Default Switch"
```

###  4.3. <a name='AddaseconddisktoaVM'></a>Add a second disk to a VM

```powershell
New-VHD -Path "C:\Hyper-V\nas\data01.vhdx" -SizeBytes 10GB -Dynamic
Add-VMHardDiskDrive -VMName "nas" -Path "C:\Hyper-V\nas\data01.vhdx"
```

##  5. <a name='Networkadapters'></a>Network adapters

Every VM created with `-SwitchName` has one network adapter. A router or firewall needs more:

```powershell
# Add a second adapter connected to another switch
Add-VMNetworkAdapter -VMName "firewall" -SwitchName "ibbg_opnsense" -Name "LAN"

# Connect an existing adapter to another switch
Connect-VMNetworkAdapter -VMName "client01" -SwitchName "ibbg_opnsense"

# Disconnect it (the cable is "unplugged")
Disconnect-VMNetworkAdapter -VMName "client01"

# Show the adapters
Get-VMNetworkAdapter -VMName "firewall" | Select-Object Name, SwitchName, MacAddress
```

##  6. <a name='RemovingaVM'></a>Removing a VM

`Remove-VM` deletes the VM **configuration only**. The virtual disks stay on the disk and must be deleted separately. Always preview first:

```powershell
# 1. Remember the disk paths before removing the VM
$Disks = (Get-VMHardDiskDrive -VMName $VMName).Path

# 2. Preview
Stop-VM   -Name $VMName -TurnOff -WhatIf
Remove-VM -Name $VMName -WhatIf
$Disks | Remove-Item -WhatIf

# 3. Run without -WhatIf only if the preview is what you want
```

---

Previous: [Bulk start and stop](13_hyperv_bulk_start_and_stop.md) | Next: [Cloning a VM](21_hyperv_cloning_vm.md)
