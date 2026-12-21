# PowerShell Basics - Best Practices

<!-- vscode-markdown-toc -->
* 1. [Readable code](#Readablecode)
* 2. [Safe code](#Safecode)
* 3. [Previewing destructive commands](#Previewingdestructivecommands)
* 4. [Administrator rights for Hyper-V](#AdministratorrightsforHyper-V)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

A few habits make PowerShell scripts easier to read, easier to debug, and much safer.

##  1. <a name='Readablecode'></a>Readable code

Use the full command names when learning PowerShell:

```powershell
Get-ChildItem
```

instead of only:

```powershell
dir
```

Aliases such as `dir`, `cd`, and `rm` are convenient interactively, but full command names make scripts easier to understand across different environments.

Use meaningful variable names:

```powershell
$VMName = "client01"
$VHDXPath = "C:\Hyper-V\client01.vhdx"
```

Avoid unclear names:

```powershell
$x = "client01"
```

Use clear formatting and comments:

```powershell
# Stop the VM before modifying its virtual disk
Stop-VM -Name $VMName
```

Use `Set-StrictMode` in larger scripts:

```powershell
Set-StrictMode -Version Latest
```

This helps detect misspelled or undefined variables.

##  2. <a name='Safecode'></a>Safe code

Always quote paths that contain spaces:

```powershell
Get-Item "C:\Virtual Machines\client01.vhdx"
```

Check whether a resource exists before creating or deleting it:

```powershell
if (Test-Path $VHDXPath) {
    Write-Host "The disk already exists."
}
```

Use `-ErrorAction Stop` when errors must be handled (see [Outputs and Logs](12_hyperv_outputs_and_logs.md)):

```powershell
Get-VM -Name $VMName -ErrorAction Stop
```

Do not use `-Force` unnecessarily. It is useful for automation, but it can skip confirmations and perform destructive actions.
For example, `Stop-VM -Force` does not ask before shutting down, and if the guest operating system does not respond it turns the VM off like pulling the power plug.

##  3. <a name='Previewingdestructivecommands'></a>Previewing destructive commands

Test destructive commands before executing them. For example, first list the files:

```powershell
Get-ChildItem "C:\Hyper-V"
```

Use `-WhatIf` when available to preview an operation:

```powershell
Remove-Item "C:\Hyper-V\client01.vhdx" -WhatIf
# What if: Performing the operation "Remove File" on target "C:\Hyper-V\client01.vhdx".
```

The command shows what would happen without actually deleting the file. Only then delete the intended file:

```powershell
Remove-Item "C:\Hyper-V\client01.vhdx"
```

Most Hyper-V cmdlets that change something (`Stop-VM`, `Remove-VM`, `Set-VM`, ...) also support `-WhatIf` and `-Confirm`.

##  4. <a name='AdministratorrightsforHyper-V'></a>Administrator rights for Hyper-V

Hyper-V cmdlets need an elevated PowerShell (*Run as administrator*) or a user who is a member of the local group **Hyper-V Administrators**. Otherwise you get errors such as *“You do not have the required permission to complete this task.”*

Check whether your current session is elevated:

```powershell
([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
# True or False
```

---

Previous: [Navigation and Basic Commands](02_ps_basics_-_navigation_and_commands.md) | Next: [Hyper-V Basic Commands](10_hyperv_basic_commands.md)
