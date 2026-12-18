$ErrorActionPreference = 'Stop'
Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class WinScanT {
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
      hits.Add(cls.ToString() + "|" + pid + "|" + t.ToString());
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
Write-Output ("BEFORE: total visible windows = " + ([WinScanT]::Scan()).Count)
Start-Process cmd -ArgumentList '/c start "test" cmd /c "timeout /t 12 >nul"'
Start-Sleep -Seconds 4
$r = [WinScanT]::Scan()
$cons = $r | Where-Object { $_ -like 'ConsoleWindowClass*' }
Write-Output ("AFTER: total=" + $r.Count + " console=" + $cons.Count)
$cons | ForEach-Object { Write-Output ("CONSOLE: " + $_) }
