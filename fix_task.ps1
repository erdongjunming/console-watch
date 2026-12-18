$ErrorActionPreference = 'Stop'
$t = Get-ScheduledTask -TaskName 'BTCGateArchive'
$t.Actions[0].Execute = 'E:\freqtrade-ema-vwap\.venv\Scripts\pythonw_gui.exe'
$t.Actions[0].Arguments = '-X utf8 E:\freqtrade-ema-vwap\scripts\gate_archive.py'
$t.Settings.Hidden = $true
Set-ScheduledTask -TaskName 'BTCGateArchive' -Action $t.Actions[0] -Settings $t.Settings | Out-Null
$t2 = Get-ScheduledTask -TaskName 'BTCGateArchive'
$info = Get-ScheduledTaskInfo -TaskName 'BTCGateArchive'
Write-Output ("ACTION: {0} {1}" -f $t2.Actions[0].Execute, $t2.Actions[0].Arguments)
Write-Output ("HIDDEN={0} | NEXT={1}" -f $t2.Settings.Hidden, $info.NextRunTime)
