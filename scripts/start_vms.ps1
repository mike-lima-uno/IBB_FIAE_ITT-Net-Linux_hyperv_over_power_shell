<#
.SYNOPSIS
    Starts a list of Hyper-V VMs in the given order.

.DESCRIPTION
    See the article 13_hyperv_bulk_start_and_stop.md.
    VMs that are already running are skipped. Missing VMs produce a warning.
    Put the firewall/router first in the list.

.EXAMPLE
    .\scripts\start_vms.ps1 -VMName "ibbfirewall_opnsense", "ibby_server01", "ibbg_client01"

.EXAMPLE
    .\scripts\start_vms.ps1 -VMName "ibbg_client01" -Connect -DelaySeconds 0
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string[]]$VMName,
    [int]$DelaySeconds = 10,
    [switch]$Connect
)

foreach ($Name in $VMName) {
    $VM = Get-VM -Name $Name -ErrorAction SilentlyContinue

    if (-not $VM) {
        Write-Warning "$Name does not exist."
        continue
    }

    if ($VM.State -ne "Running") {
        Start-VM -Name $Name
        Write-Host "$Name started." -ForegroundColor Green

        if ($DelaySeconds -gt 0) {
            Start-Sleep -Seconds $DelaySeconds
        }
    }
    else {
        Write-Host "$Name already running."
    }

    if ($Connect) {
        Start-Process "vmconnect.exe" -ArgumentList "localhost", $Name
    }
}
