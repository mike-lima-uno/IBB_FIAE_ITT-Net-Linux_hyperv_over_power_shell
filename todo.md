# TODO

<!-- vscode-markdown-toc -->
* 1. [State-of-the-art](#State-of-the-art)
* 2. [TODO List](#TODOList)
* 3. [File list](#Filelist)

<!-- vscode-markdown-toc-config
	numbering=true
	autoSave=true
	/vscode-markdown-toc-config -->
<!-- /vscode-markdown-toc -->

##  1. <a name='State-of-the-art'></a>State-of-the-art

**Hint:** update the file list directly from the folder:

1. Delete the lines under “File list” (date, time, file names).
2. Open this folder in PowerShell and run:

```powershell
Get-Date | Out-String -Stream | Where-Object { $_ } | Add-Content .\todo.md
Get-ChildItem -File *.md | Select-Object -ExpandProperty Name | Add-Content .\todo.md
```

##  2. <a name='TODOList'></a>TODO List

- [x] check the file create vm
- [x] new file clone vm
- [x] check the file clone vm
- [x] fix file names (typos, spaces)
- [x] add scripts for bulk start/stop
- [ ] test all examples on a fresh Windows 11 host
- [ ] article about virtual switches (`New-VMSwitch`) and NAT networks
- [ ] article about checkpoints (`Checkpoint-VM`, `Restore-VMSnapshot`)

##  3. <a name='Filelist'></a>File list

21.12.2026
00_ps_basics_-_variables_and_scripting.md
01_ps_basics_-_conditional_statements_and_loops.md
02_ps_basics_-_navigation_and_commands.md
03_ps_basics_-_best_practices.md
10_hyperv_basic_commands.md
11_hyperv_useful_commands.md
12_hyperv_outputs_and_logs.md
13_hyperv_bulk_start_and_stop.md
20_hyperv_creating_vm.md
21_hyperv_cloning_vm.md
30_complete_example.md
README.md
todo.md
