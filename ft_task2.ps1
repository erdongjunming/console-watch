$ErrorActionPreference = 'SilentlyContinue'
Get-ScheduledTask | ForEach-Object {
  $t = $_
  $hit = $false
  foreach ($a in $t.Actions) {
    if (($a.Arguments + ' ' + $a.Execute) -match 'gate_archive|freqtrade') { $hit = $true }
  }
  if ($hit) {
    Write-Output ("==== TASK: {0} (state={1}) ====" -f $t.TaskName, $t.State)
    Write-Output ("AUTHOR: {0} | PRINCIPAL: {1} / {2}" -f $t.Author, $t.Principal.LogonType, $t.Principal.RunLevel)
    foreach ($a in $t.Actions) {
      Write-Output ("ACTION: {0} {1}" -f $a.Execute, $a.Arguments)
    }
    foreach ($tr in $t.Triggers) {
      $rep = ''
      if ($tr.Repetition -and $tr.Repetition.Interval) { $rep = " REPEAT every $($tr.Repetition.Interval) for $($tr.Repetition.Duration)" }
      Write-Output ("TRIGGER: {0} start={1}{2}" -f $tr.CimClass.CimClassName, $tr.StartBoundary, $rep)
    }
    Write-Output ("HIDDEN={0} | ENABLED={1}" -f $t.Settings.Hidden, $t.Settings.Enabled)
    $info = Get-ScheduledTaskInfo -TaskName $t.TaskName -TaskPath $t.TaskPath
    Write-Output ("LAST={0} RESULT={1} NEXT={2}" -f $info.LastRunTime, $info.LastTaskResult, $info.NextRunTime)
    Write-Output ""
  }
}
