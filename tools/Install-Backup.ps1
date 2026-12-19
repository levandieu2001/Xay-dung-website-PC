$ErrorActionPreference = 'Stop'
$name = 'PHANTOM-PCMComputerDB-Daily'
$homeDir = 'E:\CV Ung Dung\PHANTOM'
New-Item -Path $homeDir -ItemType Directory -Force | Out-Null
$taskPath = Join-Path $homeDir 'PhantomBackup.exe'
& "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe "/out:$taskPath" (Join-Path $PSScriptRoot 'PhantomBackup.cs')
if($LASTEXITCODE){throw 'Cannot build PhantomBackup'}
$action = New-ScheduledTaskAction -Execute $taskPath
$trigger = New-ScheduledTaskTrigger -Daily -At '22:00'
$identity = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 40) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Settings $settings -Principal $identity -Force -Description 'PHANTOM backup SQL Express and verify checksum' | Out-Null
Start-ScheduledTask -TaskName $name
Get-ScheduledTaskInfo -TaskName $name | Select-Object NextRunTime,LastTaskResult
