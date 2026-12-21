<#
.SYNOPSIS
    Shuts down a list of Hyper-V VMs in reverse order.

.DESCRIPTION
    See the article 13_hyperv_bulk_start_and_stop.md.
    Give the list in the same order as for start_vms.ps1; the script stops
    the last VM first (clients before servers, the firewall last).
    Stop-VM sends a clean shutdown to the guest operating system.
    Supports -WhatIf.

.EXAMPLE
    .\scripts\stop_vms.ps1 -VMName "ibbfirewall_opnsense", "ibby_server01", "ibbg_client01"

.EXAMPLE
    .\scripts\stop_vms.ps1 -VMName "ibbfirewall_opnsense", "ibbg_client01" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string[]]$VMName
)

$Reversed = @($VMName)
[array]::Reverse($Reversed)

foreach ($Name in $Reversed) {
    $VM = Get-VM -Name $Name -ErrorAction SilentlyContinue

    if (-not $VM) {
        Write-Warning "$Name does not exist."
        continue
    }

    if ($VM.State -eq "Running") {
        if ($PSCmdlet.ShouldProcess($Name, "Shut down VM")) {
            Stop-VM -Name $Name -Force
            Write-Host "$Name stopped." -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "$Name is not running ($($VM.State))."
    }
}
