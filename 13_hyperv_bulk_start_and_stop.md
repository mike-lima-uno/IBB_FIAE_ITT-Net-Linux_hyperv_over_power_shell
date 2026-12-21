# Hyper-V over PowerShell - Bulk Start and Stop of Virtual Machines

<!-- vscode-markdown-toc -->
* 1. [Running these examples](#Runningtheseexamples)
* 2. [Starting a list of VMs](#StartingalistofVMs)
* 3. [Stopping a list of VMs](#StoppingalistofVMs)
* 4. [Ready-made scripts](#Ready-madescripts)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

This is a scripting article: you can save the code in a `.ps1` file (read “P-S-one”) and run it, or paste it into the PowerShell console.

##  1. <a name='Runningtheseexamples'></a>Running these examples

As an IBB/Viona student you may not have the permissions to run script files on your managed laptop (see [Execution Policy](00_ps_basics_-_variables_and_scripting.md#ExecutionPolicy)).

A workaround that usually works: keep your commands in a text file of your own, then **copy and paste** them into an elevated PowerShell console. Pasting runs the commands one by one, just as if you typed them.

##  2. <a name='StartingalistofVMs'></a>Starting a list of VMs

First define the list of virtual machines, then loop over it. Use `Get-VM` to see the exact names.

**ATTENTION!** The last item in the list has no comma. A trailing comma raises the error *“Missing expression after ','”*.

**Hint:** The script below starts the VMs but does not connect to them (see [Basic Commands](10_hyperv_basic_commands.md#StartingandstoppingVMs)).

```powershell
$VMList = @(
    "ibbg_client01",
    "ibby_server01",
    "ibby_server02"
)

foreach ($VMName in $VMList) {
    $VM = Get-VM -Name $VMName -ErrorAction SilentlyContinue

    if (-not $VM) {
        Write-Warning "$VMName does not exist."
        continue
    }

    if ($VM.State -ne "Running") {
        Start-VM -Name $VMName
        # Uncomment the next line to also open a window for each VM:
        # Start-Process "vmconnect.exe" -ArgumentList "localhost", $VMName

        Write-Host "$VMName started." -ForegroundColor Green

        # Waiting is optional, but recommended: starting many VMs at the same
        # moment puts a heavy load on the host (CPU, RAM and disk).
        Start-Sleep -Seconds 10
    }
    else {
        Write-Host "$VMName already running."
    }
}

# returns for me:
#
# ibbg_client01 already running.
# ibby_server01 already running.
# ibby_server02 started.
```

`continue` jumps directly to the next item of the loop.

**Hint:** Order matters in a network lab. Start the firewall/router first (it provides DHCP and the gateway), then the servers, and the clients last.

##  3. <a name='StoppingalistofVMs'></a>Stopping a list of VMs

Stop in the **reverse** order: clients first, the firewall last. `[array]::Reverse()` turns the list around.

```powershell
$VMList = @(
    "ibbg_client01",
    "ibby_server01",
    "ibby_server02"
)

[array]::Reverse($VMList)

foreach ($VMName in $VMList) {
    $VM = Get-VM -Name $VMName -ErrorAction SilentlyContinue

    if ($VM -and $VM.State -eq "Running") {
        # Stop-VM sends a clean shutdown to the guest operating system.
        # -Force only skips the confirmation prompt.
        Stop-VM -Name $VMName -Force
        Write-Host "$VMName stopped." -ForegroundColor Yellow
    }
}
```

You can use this loop approach (with caution) for anything: also for creating and removing machines and virtual disks.

##  4. <a name='Ready-madescripts'></a>Ready-made scripts

The folder [`scripts/`](scripts/) contains the same logic as reusable scripts with parameters:

```powershell
.\scripts\start_vms.ps1 -VMName "ibbfirewall_opnsense", "ibby_server01", "ibbg_client01" -Connect
.\scripts\stop_vms.ps1  -VMName "ibbfirewall_opnsense", "ibby_server01", "ibbg_client01"
```

---

Previous: [Outputs and Logs](12_hyperv_outputs_and_logs.md) | Next: [Creating a VM](20_hyperv_creating_vm.md)
