# Hyper-V over PowerShell - Cloning a VM

<!-- vscode-markdown-toc -->
* 1. [What a clone must change](#Whataclonemustchange)
* 2. [Method 1: Export and Import](#Method1:ExportandImport)
* 3. [Method 2: Copy the virtual disk](#Method2:Copythevirtualdisk)
* 4. [Method 3: Differencing disks (linked clones)](#Method3:Differencingdiskslinkedclones)
* 5. [Cloning several VMs in a loop](#CloningseveralVMsinaloop)
* 6. [Checklist](#Checklist)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

Hyper-V has no “Clone” button. A VM is cloned by copying it (export/import) or by copying its virtual disk. It is strongly recommended that you know the manual steps in the Hyper-V GUI before automating them.

In all methods: **shut down the original VM first** (cleanly, from inside the guest, or with `Stop-VM`). Cloning a running server, especially one with a database, can produce a broken copy.

```powershell
Stop-VM -Name "Ubuntu-Server"
```

##  1. <a name='Whataclonemustchange'></a>What a clone must change

A clone is an exact copy, so it also copies identities that must be unique in a network:

| Identity | Where | Who changes it |
|---|---|---|
| VM ID | Hyper-V | `Import-VM -GenerateNewId` or `New-VM` (methods below) |
| MAC address | Hyper-V | dynamic MAC (default), check it |
| Hostname | guest (`hostnamectl`) | you, inside the clone |
| IP address (if static) | guest (`/etc/netplan/`) | you, inside the clone |
| Machine ID | guest (`/etc/machine-id`) | you, inside the clone |
| SSH host keys | guest (`/etc/ssh/ssh_host_*`) | you, inside the clone |

This article handles the Hyper-V side. The Linux side is shown in the repository [IBB_FIAE_ITT-Net-Linux_hyperv_system_simulation](https://github.com/mike-lima-uno/IBB_FIAE_ITT-Net-Linux_hyperv_system_simulation).

##  2. <a name='Method1:ExportandImport'></a>Method 1: Export and Import

This is the method documented by Microsoft. It copies the whole VM (configuration, disks, checkpoints).

Export the original:

```powershell
Export-VM `
    -Name "Ubuntu-Server" `
    -Path "D:\Hyper-V\Exports"
# creates D:\Hyper-V\Exports\Ubuntu-Server\...
```

Find the configuration file (`.vmcx`) of the export:

```powershell
$VMCX = Get-ChildItem "D:\Hyper-V\Exports\Ubuntu-Server" -Filter *.vmcx -Recurse |
    Select-Object -First 1
$VMCX.FullName
```

Import it as a clone with a new Hyper-V ID:

```powershell
$Clone = Import-VM `
    -Path $VMCX.FullName `
    -Copy `
    -GenerateNewId `
    -VirtualMachinePath "D:\Hyper-V\Ubuntu-Server-Test" `
    -VhdDestinationPath "D:\Hyper-V\Ubuntu-Server-Test"

# The imported VM still has the old name - rename it
Rename-VM -VM $Clone -NewName "Ubuntu-Server-Test"
```

* `-Copy` copies the files instead of using them in place.
* `-GenerateNewId` assigns a new unique VM ID. Without it, the import fails if the original still exists on the same host.

**ATTENTION:** In the GUI this is *“Copy the virtual machine (create a new unique ID)”*. Never choose *“Register in-place”* for a clone.

The disk file in the destination keeps the old name (`Ubuntu-Server.vhdx`). That works, but can be confusing.

##  3. <a name='Method2:Copythevirtualdisk'></a>Method 2: Copy the virtual disk

Simpler and easier to understand: copy the `.vhdx` file, then create a new VM that uses the copy (see [Creating a VM](20_hyperv_creating_vm.md#CreateaVMwithanexistingdisk)). The new VM automatically gets a new VM ID and a new dynamic MAC address.

```powershell
$TemplateVHDX = (Get-VMHardDiskDrive -VMName "Ubuntu-Server").Path
$CloneName    = "server01"
$CloneFolder  = "C:\Hyper-V\$CloneName"
$CloneVHDX    = "$CloneFolder\$CloneName.vhdx"

New-Item -ItemType Directory -Path $CloneFolder -Force | Out-Null
Copy-Item -Path $TemplateVHDX -Destination $CloneVHDX

New-VM `
    -Name $CloneName `
    -Generation 2 `
    -MemoryStartupBytes 1536MB `
    -VHDPath $CloneVHDX `
    -Path "C:\Hyper-V" `
    -SwitchName "Default Switch"

# Copy the settings of the original that New-VM does not know
Set-VMProcessor -VMName $CloneName -Count 2
Set-VMMemory    -VMName $CloneName -DynamicMemoryEnabled $false
Set-VMFirmware  -VMName $CloneName -EnableSecureBoot Off
Set-VM          -Name   $CloneName -CheckpointType Disabled
```

**Important:** the generation of the clone must be the same as that of the original (a Generation 2 disk does not boot in a Generation 1 VM).

##  4. <a name='Method3:Differencingdiskslinkedclones'></a>Method 3: Differencing disks (linked clones)

A differencing disk stores only the **changes** compared to a parent disk. Many clones can share one parent: this saves a lot of disk space and is created in seconds. It is the method used in training labs.

```powershell
$ParentVHDX = (Get-VMHardDiskDrive -VMName "Ubuntu-Server").Path

New-VHD `
    -Path "C:\Hyper-V\server01\server01.vhdx" `
    -ParentPath $ParentVHDX `
    -Differencing
```

Then create the VM with `-VHDPath` as in method 2.

**ATTENTION:** After creating a differencing disk, **never start or change the parent VM again**. Any change to the parent disk breaks all its children. Make the parent file read-only as a protection:

```powershell
Set-ItemProperty -Path $ParentVHDX -Name IsReadOnly -Value $true
```

For production systems always use full copies (methods 1 or 2).

##  5. <a name='CloningseveralVMsinaloop'></a>Cloning several VMs in a loop

Combine method 2 with a loop (see [Conditional Statements and Loops](01_ps_basics_-_conditional_statements_and_loops.md)):

```powershell
$TemplateName = "Ubuntu-Server"
$TemplateVHDX = (Get-VMHardDiskDrive -VMName $TemplateName).Path
$CloneNames   = @("server01", "server02", "db01")

if ((Get-VM -Name $TemplateName).State -ne "Off") {
    throw "Shut down $TemplateName before cloning."
}

foreach ($CloneName in $CloneNames) {
    if (Get-VM -Name $CloneName -ErrorAction SilentlyContinue) {
        Write-Warning "$CloneName already exists - skipped."
        continue
    }

    $CloneFolder = "C:\Hyper-V\$CloneName"
    $CloneVHDX   = "$CloneFolder\$CloneName.vhdx"

    New-Item -ItemType Directory -Path $CloneFolder -Force | Out-Null
    Copy-Item -Path $TemplateVHDX -Destination $CloneVHDX

    New-VM -Name $CloneName -Generation 2 -MemoryStartupBytes 1536MB `
        -VHDPath $CloneVHDX -Path "C:\Hyper-V" -SwitchName "Default Switch" | Out-Null
    Set-VMProcessor -VMName $CloneName -Count 2
    Set-VMFirmware  -VMName $CloneName -EnableSecureBoot Off
    Set-VM          -Name   $CloneName -CheckpointType Disabled

    Write-Host "$CloneName created." -ForegroundColor Green
}
```

##  6. <a name='Checklist'></a>Checklist

Before running the original and the clone at the same time, make sure the clone has:

* a different Hyper-V VM ID
* a different MAC address (`Get-VMNetworkAdapter -VMName <name>`, *Dynamic* = `True`)
* a different hostname
* a different IP address
* a new `/etc/machine-id`
* new SSH host keys
* different application/database identities where applicable

Tip: before the first boot of a clone, disconnect its network adapter (`Disconnect-VMNetworkAdapter -VMName <name>`), change the identities inside the guest, and connect it again afterwards. This avoids two machines with the same identity in the network, even for a short time.

---

Previous: [Creating a VM](20_hyperv_creating_vm.md) | Next: [A Complete Example](30_complete_example.md)
