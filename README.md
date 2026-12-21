# IBB_FIAE_ITT-Net-Linux - Hyper-V over PowerShell

<!-- vscode-markdown-toc -->
* 1. [Getting started](#Gettingstarted)
* 2. [Contents](#Contents)
* 3. [Repository structure](#Repositorystructure)
* 4. [Requirements](#Requirements)
* 5. [Related repository](#Relatedrepository)
* 6. [Open for contributing](#Openforcontributing)
* 7. [About the Author](#AbouttheAuthor)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

Free learning material for IBB/Viona students in the ITT-Net-Lin module.

This project introduces PowerShell basics and shows how to manage Hyper-V virtual machines with PowerShell commands and scripts: everything you usually do by clicking in the Hyper-V Manager, done from the terminal.

What this series is not:

* It is not a complete PowerShell course.
* It is not a zero-to-hero learning path.
* It does not cover every command.

##  1. <a name='Gettingstarted'></a>Getting started

Read the articles in order. The number in the file name shows the group:

* `0x` - PowerShell basics
* `1x` - Hyper-V commands
* `2x` - creating and cloning VMs
* `3x` - complete examples

Every article ends with links to the previous and next article.

##  2. <a name='Contents'></a>Contents

| # | Article | Topics |
|---|---|---|
| 00 | [Variables and Scripting](00_ps_basics_-_variables_and_scripting.md) | variables, types, arrays, `.ps1` scripts, parameters, comments, execution policy |
| 01 | [Conditional Statements and Loops](01_ps_basics_-_conditional_statements_and_loops.md) | `if`, comparison operators, `foreach`, `for`, `while` |
| 02 | [Navigation and Basic Commands](02_ps_basics_-_navigation_and_commands.md) | `Get-Location`, `Set-Location`, `Get-ChildItem`, `Copy-Item`, `Test-Path`, `Join-Path` |
| 03 | [Best Practices](03_ps_basics_-_best_practices.md) | readable and safe scripts, `-WhatIf`, administrator rights |
| 10 | [Hyper-V Basic Commands](10_hyperv_basic_commands.md) | `Get-VM`, `Get-VHD`, `Get-VMSwitch`, `Start-VM`, `Stop-VM`, `vmconnect` |
| 11 | [Useful Commands](11_hyperv_useful_commands.md) | pipeline, `Where-Object`, `Select-Object`, `Sort-Object`, `Measure-Object` |
| 12 | [Outputs and Logs](12_hyperv_outputs_and_logs.md) | redirection, CSV/XML export, error streams, `try`/`catch`, transcripts |
| 13 | [Bulk Start and Stop](13_hyperv_bulk_start_and_stop.md) | starting and stopping a list of VMs |
| 20 | [Creating a VM](20_hyperv_creating_vm.md) | `New-VM`, processors, memory, firmware, DVD, disks, network adapters |
| 21 | [Cloning a VM](21_hyperv_cloning_vm.md) | export/import, copying disks, differencing disks |
| 30 | [A Complete Example](30_complete_example.md) | a parameterized script that creates a VM |

##  3. <a name='Repositorystructure'></a>Repository structure

```text
.
├── 0x_ps_basics_-_*.md      PowerShell basics
├── 1x_hyperv_*.md           Hyper-V commands
├── 2x_hyperv_*.md           creating and cloning VMs
├── 30_complete_example.md   complete example
├── outputs/                 example output files of article 12
├── scripts/                 ready-to-use scripts
│   ├── create_vm.ps1
│   ├── start_vms.ps1
│   └── stop_vms.ps1
└── todo.md
```

##  4. <a name='Requirements'></a>Requirements

* Windows 10/11 Pro, Enterprise or Education with Hyper-V enabled
* Windows PowerShell 5.1 (included in Windows) or PowerShell 7
* an elevated PowerShell (*Run as administrator*) or membership in the group *Hyper-V Administrators*

Some commands can change or delete virtual machines and files. Review commands carefully before running them, and use `-WhatIf` where available.

##  5. <a name='Relatedrepository'></a>Related repository

[IBB_FIAE_ITT-Net-Linux_hyperv_system_simulation](https://github.com/mike-lima-uno/IBB_FIAE_ITT-Net-Linux_hyperv_system_simulation) uses the commands of this series to build the complete IBB Linux lab environment (firewall, green and DMZ networks, clients, servers, NAS) automatically with PowerShell.

##  6. <a name='Openforcontributing'></a>Open for contributing

Contributions are welcome. Feel free to suggest improvements, report issues, or submit examples that help students learn PowerShell and Hyper-V.

##  7. <a name='AbouttheAuthor'></a>About the Author

I'm mike-lima-uno.

Cicero Lima holds an M.Sc. in Mechanical Engineering and is a PCAP-certified Python developer. He is also a father of three children and is currently attending a German FIAE training program with the goal of becoming an IHK-certified IT professional.

After five years of working mainly with Python, Siemens PLCs, and WinCC, he has spent the past three years developing solutions with JavaScript, Google Workspace, and Google Apps Script. This experience includes creating practical applications, automating workflows, and improving everyday processes.

This series of articles was created as free learning material for IBB/Viona students in the ITT-Net-Lin module.
It was motivated by the need to configure and start virtual machines (VMs) on Hyper-V for a virtual network (September/October 2026).

Cicero is particularly interested in networking, web technologies, and cybersecurity. He enjoys challenging projects, learning through practical applications, and exploring how software and digital systems work from the ground up.
