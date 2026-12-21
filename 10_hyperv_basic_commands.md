# Hyper-V over PowerShell - Basic Commands

<!-- vscode-markdown-toc -->
* 1. [Listing and getting VMs](#ListingandgettingVMs)
* 2. [Listing and getting virtual disks](#Listingandgettingvirtualdisks)
* 3. [Listing virtual switches](#Listingvirtualswitches)
* 4. [Starting and stopping VMs](#StartingandstoppingVMs)
* 5. [Connecting to a VM](#ConnectingtoaVM)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

From here on we work with commands that interact directly with virtual machines. They do the same things you normally do by clicking in the Hyper-V Manager.

**Hint:** Hyper-V commands need an elevated PowerShell (*Run as administrator*) or membership in the group *Hyper-V Administrators*. See [Best Practices](03_ps_basics_-_best_practices.md#AdministratorrightsforHyper-V).

All Hyper-V commands of the module can be listed with:

```powershell
Get-Command -Module Hyper-V
```

##  1. <a name='ListingandgettingVMs'></a>Listing and getting VMs

List all virtual machines:

```powershell
Get-VM

# returns for me:
#
# Name                            State   CPUUsage(%) MemoryAssigned(M) Uptime             Status           Version
# ----                            -----   ----------- ----------------- ------             ------           -------
# alpine_terminal_3_24_1          Off     0           0                 00:00:00           Normaler Betrieb 12.0
# freebsd_xorg_15_1               Off     0           0                 00:00:00           Normaler Betrieb 12.0
# ibbfirewall_opnsense            Running 0           4096              1.09:58:36.9060000 Normaler Betrieb 12.0
# ibbg_client01                   Running 0           4096              1.09:58:36.7030000 Normaler Betrieb 12.0
```

**Hint:** The column *Status* is shown in the language of your Windows installation (*Normaler Betrieb* = *Operating normally*).

Show a specific VM:

```powershell
Get-VM -Name "client01"
# returns one line as above. On my machine the right command is: Get-VM -Name "ibbg_client01"
```

Wildcards are allowed:

```powershell
Get-VM -Name "ibbg_*"
```

Show only some properties of a VM. Note the pipe `|`: it sends the result of `Get-VM` to `Select-Object` (more in [Useful Commands](11_hyperv_useful_commands.md)).

```powershell
Get-VM -Name "client01" |
    Select-Object Name, State, Status
```

##  2. <a name='Listingandgettingvirtualdisks'></a>Listing and getting virtual disks

List the virtual disks connected to the VMs:

```powershell
Get-VM | Get-VMHardDiskDrive

# returns for me:
#
# VMName                          ControllerType ControllerNumber ControllerLocation DiskNumber Path
# ------                          -------------- ---------------- ------------------ ---------- ----
# alpine_terminal_3_24_1          SCSI           0                0                             C:\ProgramData\Microsoft\Windows\...
# freebsd_xorg_15_1               SCSI           0                0                             C:\ProgramData\Microsoft\Windows\...
# ibbfirewall_opnsense            SCSI           0                0                             C:\ProgramData\Microsoft\Windows\...
# ibbg_client01                   SCSI           0                0                             C:\ProgramData\Microsoft\Windows\...
```

The `Path` column is truncated. Show the full path:

```powershell
Get-VM | Get-VMHardDiskDrive | Select-Object VMName, Path
```

List all `.vhdx` files in a directory:

```powershell
Get-ChildItem `
    -Path "C:\Hyper-V" `
    -Filter *.vhdx `
    -File `
    -Recurse
```

Show information about a virtual disk (type, current file size, maximum size, parent disk):

```powershell
Get-VHD -Path "C:\Hyper-V\client01\client01.vhdx"
```

**Hint:** Find the default folders of your Hyper-V host:

```powershell
Get-VMHost | Select-Object VirtualMachinePath, VirtualHardDiskPath
# VirtualMachinePath : C:\ProgramData\Microsoft\Windows\Hyper-V
# VirtualHardDiskPath: C:\ProgramData\Microsoft\Windows\Virtual Hard Disks
```

##  3. <a name='Listingvirtualswitches'></a>Listing virtual switches

```powershell
Get-VMSwitch

# Name           SwitchType NetAdapterInterfaceDescription
# ----           ---------- ------------------------------
# Default Switch Internal
# ibbg_opnsense  Private
# ibby_opnsense  Private
```

Show which VM is connected to which switch:

```powershell
Get-VM | Get-VMNetworkAdapter | Select-Object VMName, SwitchName, MacAddress, IPAddresses
```

##  4. <a name='StartingandstoppingVMs'></a>Starting and stopping VMs

```powershell
# start by name
Start-VM -Name "client01"

# stop by name: sends a shutdown to the guest operating system and asks for confirmation if needed
Stop-VM -Name "client01"

# stop without asking for confirmation
Stop-VM -Name "client01" -Force

# hard power off (like pulling the power plug) - use only if the guest does not respond
Stop-VM -Name "client01" -TurnOff

# save the state (like hibernation) and restart
Save-VM -Name "client01"
Restart-VM -Name "client01"
```

**Hint:** Starting a VM is not the same as connecting to it.

* **Start** turns the machine on. It runs in the background, with no window.
* **Connect** opens a window that shows the screen of the machine.

Starting a VM does not open a window, and connecting to a stopped VM does not start it: the window only shows the *Start* button.

##  5. <a name='ConnectingtoaVM'></a>Connecting to a VM

```powershell
vmconnect.exe localhost "client01"
```

or, without blocking the PowerShell prompt:

```powershell
Start-Process "vmconnect.exe" -ArgumentList "localhost", "client01"
```

**Hint:** At the start of each class you often need to start several machines at once. Write a script with all VM names you want to start (e.g. server01, server02, server_db, nas) and connect only when needed. It is faster than clicking through the Hyper-V GUI. See [Bulk start and stop](13_hyperv_bulk_start_and_stop.md).

---

Previous: [Best Practices](03_ps_basics_-_best_practices.md) | Next: [Useful Commands](11_hyperv_useful_commands.md)
