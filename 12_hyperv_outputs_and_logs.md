# Hyper-V over PowerShell - Outputs and Logs

<!-- vscode-markdown-toc -->
* 1. [Redirection and Output](#RedirectionandOutput)
	* 1.1. [File encoding](#Fileencoding)
	* 1.2. [Special case: Export objects to CSV](#Specialcase:ExportobjectstoCSV)
	* 1.3. [Special case XML: Export PowerShell objects in a format that preserves their structure](#SpecialcaseXML:ExportPowerShellobjectsinaformatthatpreservestheirstructure)
* 2. [Useful Output Commands - The famous print](#UsefulOutputCommands-Thefamousprint)
* 3. [Error redirection](#Errorredirection)
* 4. [Error Handling](#ErrorHandling)
* 5. [Logging a whole session](#Loggingawholesession)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

##  1. <a name='RedirectionandOutput'></a>Redirection and Output

PowerShell uses redirection operators to send output to files. The files are created in the folder where you run the command, unless you give a path. In this repository the examples write into the folder [`outputs/`](outputs/).

```powershell
# Redirect standard output and overwrite a file
Get-VM > .\outputs\vm_list.txt

# Append output to an existing file
Get-VM >> .\outputs\vm_list.txt

# The Out-File command provides more control (e.g. encoding, line width)
Get-VM | Out-File -FilePath .\outputs\vm_outfile.txt
```

###  1.1. <a name='Fileencoding'></a>File encoding

In **Windows PowerShell 5.1** (the blue PowerShell that comes with Windows), `>` and `Out-File` write files in **UTF-16 LE**. Some editors and Git show such files as binary or with spaces between the letters. PowerShell 7 writes UTF-8 by default.

If you need UTF-8 in Windows PowerShell 5.1, use `Out-File` with `-Encoding`:

```powershell
Get-VM | Out-File -FilePath .\outputs\vm_outfile.txt -Encoding utf8
```

Check your version with `$PSVersionTable.PSVersion`.

###  1.2. <a name='Specialcase:ExportobjectstoCSV'></a>Special case: Export objects to CSV

```powershell
Get-VM |
    Select-Object Name, State, Status |
    Export-Csv -Path .\outputs\vm_export.csv -NoTypeInformation
```

The CSV can be opened with Excel or read again with `Import-Csv`:

```powershell
Import-Csv .\outputs\vm_export.csv
```

###  1.3. <a name='SpecialcaseXML:ExportPowerShellobjectsinaformatthatpreservestheirstructure'></a>Special case XML: Export PowerShell objects in a format that preserves their structure

```powershell
# returns a big, long XML file
Get-VM |
    Export-Clixml -Path .\outputs\vm_export.xml
```

Read it again:

```powershell
$VMData = Import-Clixml .\outputs\vm_export.xml
$VMData | Select-Object Name, State
```

The imported objects are a snapshot of the moment of the export: they contain the data, but they are no longer “live” VM objects.

##  2. <a name='UsefulOutputCommands-Thefamousprint'></a>Useful Output Commands - The famous print

`Write-Host` displays text directly on the screen:

```powershell
Write-Host "The VM was created."
```

You can use colors:

```powershell
Write-Host "Success" -ForegroundColor Green
Write-Host "Warning" -ForegroundColor Yellow
Write-Host "Error" -ForegroundColor Red
```

`Write-Output` sends data through the pipeline (it can be redirected to files or used by the next command):

```powershell
Write-Output "This object can continue through the pipeline."
```

`Write-Warning` displays a warning:

```powershell
Write-Warning "The virtual disk already exists."
```

`Write-Error` reports an error:

```powershell
Write-Error "The VM could not be found."
```

##  3. <a name='Errorredirection'></a>Error redirection

PowerShell has several output streams. Number `1` is the normal output and number `2` is the error stream. If you work with Linux, note the similarity with Bash.

Send errors to a file:

```powershell
Get-Item "C:\DoesNotExist.txt" 2> .\outputs\errors.txt
```

Send both normal output and errors (and all other streams) to the same file:

```powershell
Get-Item "C:\DoesNotExist.txt" *> .\outputs\output.txt
```

Discard output completely. The variable `$null` represents “no value”; redirecting to it works like `/dev/null` on Linux:

```powershell
New-Item -ItemType Directory -Path "C:\Hyper-V\client01" -Force > $null

# equivalent, also common:
New-Item -ItemType Directory -Path "C:\Hyper-V\client01" -Force | Out-Null
```

##  4. <a name='ErrorHandling'></a>Error Handling

Use `try`, `catch`, and `finally` to handle errors:

```powershell
try {
    Get-VM -Name "client01" -ErrorAction Stop
    Write-Host "VM found."
}
catch {
    Write-Host "An error occurred: $($_.Exception.Message)" `
        -ForegroundColor Red
}
finally {
    Write-Host "Operation finished."
}
# An error occurred: Von Hyper-V wurde kein virtueller Computer mit dem Namen "client01" gefunden.
# Operation finished.
```

The parameter `-ErrorAction Stop` converts a non-terminating error into a terminating error that can be caught by `catch`. Without it, most cmdlets only print the error and the script continues, so `catch` is never reached.

A common pattern is:

```powershell
try {
    Start-VM -Name "client01" -ErrorAction Stop
}
catch {
    Write-Error "Could not start the VM: $($_.Exception.Message)"
}
# Could not start the VM: Von Hyper-V wurde kein virtueller Computer mit dem Namen "client01" gefunden.
```

##  5. <a name='Loggingawholesession'></a>Logging a whole session

`Start-Transcript` records everything you type and everything PowerShell displays until `Stop-Transcript`. It is a simple way to document what you did in class:

```powershell
Start-Transcript -Path .\outputs\session.log
Get-VM
Start-VM -Name "client01"
Stop-Transcript
```

---

Previous: [Useful Commands](11_hyperv_useful_commands.md) | Next: [Bulk start and stop](13_hyperv_bulk_start_and_stop.md)
