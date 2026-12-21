# PowerShell Basics - Conditional Statements and Loops

<!-- vscode-markdown-toc -->
* 1. [Conditional Statements](#ConditionalStatements)
	* 1.1. [Comparison operators](#Comparisonoperators)
	* 1.2. [Logical operators](#Logicaloperators)
* 2. [Loops](#Loops)
	* 2.1. [`foreach`](#foreach)
	* 2.2. [`for`](#for)
	* 2.3. [`while`](#while)
	* 2.4. [`ForEach-Object` in the pipeline](#ForEach-Objectinthepipeline)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

This article introduces decisions (`if`) and repetitions (loops). Both are the building blocks for every script in the Hyper-V articles that follow.

##  1. <a name='ConditionalStatements'></a>Conditional Statements

Use `if`, `elseif`, and `else` to make decisions.  
The example below uses `-ErrorAction SilentlyContinue`, so the script does not stop with a red error message if the VM does not exist. Instead, `$VM` stays empty (`$null`) and the first branch handles it.

```powershell
$VMName = "client01"
$VM = Get-VM -Name $VMName -ErrorAction SilentlyContinue

if (-not $VM) {
    Write-Host "There is no VM named $VMName."
}
elseif ($VM.State -eq "Running") {
    Write-Host "The VM is running."
}
elseif ($VM.State -eq "Off") {
    Write-Host "The VM is off."
}
else {
    Write-Host "The VM is in state: $($VM.State)"
}
```

###  1.1. <a name='Comparisonoperators'></a>Comparison operators

PowerShell does not use `==`, `<` or `>` for comparisons. It uses operators that begin with a hyphen:

```powershell
-eq       # Equal
-ne       # Not equal
-gt       # Greater than
-ge       # Greater than or equal
-lt       # Less than
-le       # Less than or equal
-like     # Wildcard pattern matching, e.g. "client*"
-notlike  # Negated -like
-match    # Regular expression matching
-in       # Value is contained in a collection
```

String comparisons are case-insensitive by default (`"Client01" -eq "client01"` is `True`). Use `-ceq`, `-clike`, etc. for case-sensitive comparisons.

Example:

```powershell
$RAM = 4096

if ($RAM -ge 4096) {
    Write-Host "The VM has at least 4 GB of RAM."
}

if ("client01" -like "client*") {
    Write-Host "This is a client machine."
}
```

###  1.2. <a name='Logicaloperators'></a>Logical operators

Combine conditions with `-and`, `-or`, and `-not` (or `!`):

```powershell
if ($VM -and $VM.State -eq "Off") {
    Write-Host "The VM exists and is off."
}
```

##  2. <a name='Loops'></a>Loops

###  2.1. <a name='foreach'></a>`foreach`

A `foreach` loop processes every item of a collection:

```powershell
$VMs = @("client01", "client02", "client03")

foreach ($VMName in $VMs) {
    Write-Host "Starting $VMName"
    Start-VM -Name $VMName
}
```

###  2.2. <a name='for'></a>`for`

A `for` loop uses a counter. It is useful to generate names, e.g. `client01` to `client05`:

```powershell
for ($i = 1; $i -le 5; $i++) {
    $VMName = "client{0:D2}" -f $i   # {0:D2} = at least two digits: 01, 02, ...
    Write-Host "Number: $i -> $VMName"
}
```

###  2.3. <a name='while'></a>`while`

A `while` loop continues while a condition is true:

```powershell
$count = 1

while ($count -le 3) {
    Write-Host "Count: $count"
    $count++
}
```

A practical example: wait until a VM is really running.

```powershell
while ((Get-VM -Name "client01").State -ne "Running") {
    Start-Sleep -Seconds 2
}
Write-Host "client01 is running."
```

###  2.4. <a name='ForEach-Objectinthepipeline'></a>`ForEach-Object` in the pipeline

`ForEach-Object` does the same as `foreach`, but inside the pipeline (see [Useful Commands](11_hyperv_useful_commands.md)). `$_` is the current object:

```powershell
Get-VM | ForEach-Object { Write-Host "$($_.Name) is $($_.State)" }
```

---

Previous: [Variables and Scripting](00_ps_basics_-_variables_and_scripting.md) | Next: [Navigation and Basic Commands](02_ps_basics_-_navigation_and_commands.md)
