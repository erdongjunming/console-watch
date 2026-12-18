$ErrorActionPreference = 'SilentlyContinue'
$tasks = schtasks /query /fo csv /v | ConvertFrom-Csv
$tasks | Where-Object { $_.'Task To Run' -match 'freqtrade|gate_archive' } | ForEach-Object {
  Write-Output ("NAME={0} | NEXT={1} | STATUS={2} | LOGON={3} | SCHEDULE={4} | CMD={5}" -f $_.TaskName, $_.'Next Run Time', $_.Status, $_.'Logon Mode', $_.'Schedule Type', $_.'Task To Run')
}
