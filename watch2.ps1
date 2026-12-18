$ErrorActionPreference = 'SilentlyContinue'
$log = 'C:\Users\CJM\console-watch\pop_log.txt'
Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class WinScan {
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
      if (cls.ToString() == "ConsoleWindowClass" || cls.ToString() == "CASCADIA_HOSTING_WINDOW_CLASS") {
        uint pid;
        GetWindowThreadProcessId(hWnd, out pid);
        var t = new StringBuilder(512);
        GetWindowText(hWnd, t, 512);
        hits.Add(pid + "|" + t.ToString());
      }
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
while ($true) {
  $now = Get-Date
  $found = [WinScan]::Scan()
  foreach ($f in $found) {
    $parts = $f -split '\|'
    $pid32 = $parts[0]; $title = $parts[1]
    $key = $f
    if ($seen.ContainsKey($key) -and (($now - $seen[$key]).TotalSeconds -lt 8)) { continue }
    $seen[$key] = $now
    $p = Get-CimInstance Win32_Process -Filter ("ProcessId=" + $pid32)
    $ppid = if ($p) { $p.ParentProcessId } else { '?' }
    $pname = if ($p) { $p.Name } else { '?' }
    $cmd = if ($p) { $p.CommandLine } else { '?' }
    $line = "{0} | PID={1} | TITLE={2} | EXE={3} | PPID={4} | CMD={5}" -f ($now.ToString('yyyy-MM-dd HH:mm:ss')), $pid32, $title, $pname, $ppid, $cmd
    Add-Content -Path $log -Value $line -Encoding UTF8
  }
  Start-Sleep -Milliseconds 800
}
