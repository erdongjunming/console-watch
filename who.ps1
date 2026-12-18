$ps = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'"
foreach ($p in $ps) {
  Write-Output ("PID={0} PPID={1} | {2}" -f $p.ProcessId, $p.ParentProcessId, $p.CommandLine)
}
