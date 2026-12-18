$ErrorActionPreference = 'SilentlyContinue'
$log = 'C:\Users\CJM\console-watch\pop_log.txt'
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public class WinEnum {
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr hWnd, StringBuilder sb, int max);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hWnd);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr hWnd, StringBuilder sb, int max);
}
"@
$found = New-Object System.Collections.ArrayList
while ($true) {
  $found.Clear() | Out-Null
  $cb = [WinEnum+EnumWindowsProc]{
    param($h, $l)
    if ([WinEnum]::IsWindowVisible($h)) {
      $cls = New-Object System.Text.StringBuilder 256
      [WinEnum]::GetClassName($h, $cls, 256) | Out-Null
      if ($cls.ToString() -eq 'ConsoleWindowClass') {
        $pid32 = 0
        [WinEnum]::GetWindowThreadProcessId($h, [ref]$pid32) | Out-Null
        $title = New-Object System.Text.StringBuilder 512
        [WinEnum]::GetWindowText($h, $title, 512) | Out-Null
        [void]$found.Add(("{0}|{1}" -f $pid32, $title.ToString()))
      }
    }
    return $true
  }
  [WinEnum]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
  foreach ($f in $found) {
    $parts = $f -split '\|'
    $pid32 = $parts[0]; $title = $parts[1]
    $p = Get-CimInstance Win32_Process -Filter ("ProcessId=" + $pid32)
    $ppid = if ($p) { $p.ParentProcessId } else { '?' }
    $pname = if ($p) { $p.Name } else { '?' }
    $line = "{0} | PID={1} | TITLE={2} | EXE={3} | PPID={4}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $pid32, $title, $pname, $ppid
    Add-Content -Path $log -Value $line -Encoding UTF8
  }
  Start-Sleep -Seconds 2
}
