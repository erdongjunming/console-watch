$ErrorActionPreference = 'SilentlyContinue'
foreach ($f in @('E:\freqtrade-ema-vwap\.venv\Scripts\pythonw.exe', 'E:\freqtrade-ema-vwap\.venv\Scripts\python.exe')) {
  if (Test-Path $f) {
    $bytes = [System.IO.File]::ReadAllBytes($f)
    # PE offset at 0x3C; Subsystem field at PE+0x5C (in OptionalHeader, 0x18 into it + 0x44)
    $pe = [BitConverter]::ToInt32($bytes, 0x3C)
    $subsystem = [BitConverter]::ToUInt16($bytes, $pe + 0x5C)
    $sub = switch ($subsystem) { 2 { 'GUI' } 3 { 'CONSOLE' } default { $subsystem } }
    $hash = (Get-FileHash $f -Algorithm SHA256).Hash.Substring(0, 12)
    Write-Output ("{0} | subsystem={1} ({2}) | size={3} | sha256={4}" -f $f, $subsystem, $sub, (Get-Item $f).Length, $hash)
  }
}
