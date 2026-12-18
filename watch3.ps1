$ErrorActionPreference = 'SilentlyContinue'
$log = 'C:\Users\CJM\console-watch\pop_log.txt'
Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class WinScanW {
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
  [DllImport("user32.dll")] static extern int GetClassName(IntPtr hWnd, StringBuilder sb, int max);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hWnd);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint pid);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr hWnd, StringBuilder sb, int max);
  static List<string> hits = new List<string>();
  static bool Callback(IntPtr hWnd, IntPtr lParam) {
    if (IsWindowVisible(hWnd)) {
      var cls = new StringBuilder(256);
      GetClassName(hWnd, cls, 256);
      uint pid;
      GetWindowThreadProcessId(hWnd, out pid);
      var t = new StringBuilder(512);
      GetWindowText(hWnd, t, 512);
      hits.Add(hWnd.ToInt64() + "|" + pid + "|" + cls.ToString() + "|" + t.ToString());
    }
    return true;
  }
  public static string[] Scan() {
    hits.Clear();
    EnumWindows(Callback, IntPtr.Zero);
    return hits.ToArray();
  }
}
"@
$seen = @{}
$first = $true
while ($true) {
  $now = Get-Date
  $found = [WinScanW]::Scan()
  foreach ($f in $found) {
    $parts = $f -split '\|'
    $hwnd = $parts[0]; $pid32 = $parts[1]; $cls = $parts[2]; $title = $parts[3]
    $key = $hwnd + '|' + $pid32 + '|' + $cls + '|' + $title
    if (-not $first -and $seen.ContainsKey($key) -and (($now - $seen[$key]).TotalSeconds -lt 8)) { continue }
    $seen[$key] = $now
    $p = Get-CimInstance Win32_Process -Filter ("ProcessId=" + $pid32)
    $ppid = if ($p) { $p.ParentProcessId } else { '?' }
    $pname = if ($p) { $p.Name } else { '?' }
    $line = "{0} | hwnd={1} PID={2}({3}) PPID={4} CLS={5} TITLE={6}" -f ($now.ToString('yyyy-MM-dd HH:mm:ss')), $hwnd, $pid32, $pname, $ppid, $cls, $title
    Add-Content -Path $log -Value $line -Encoding UTF8
  }
  $first = $false
  Start-Sleep -Milliseconds 700
}
