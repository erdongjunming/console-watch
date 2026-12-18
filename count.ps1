$ErrorActionPreference = 'SilentlyContinue'
Add-Type @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public class WinScanB {
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hWnd);
  [DllImport("user32.dll")] static extern int GetClassName(IntPtr hWnd, StringBuilder sb, int max);
  static List<string> hits = new List<string>();
  static bool Callback(IntPtr hWnd, IntPtr lParam) {
    if (IsWindowVisible(hWnd)) {
      var cls = new StringBuilder(256);
      GetClassName(hWnd, cls, 256);
      hits.Add(cls.ToString());
    }
    return true;
  }
  public static string[] Scan() { hits.Clear(); EnumWindows(Callback, IntPtr.Zero); return hits.ToArray(); }
}
"@
$r = [WinScanB]::Scan()
Add-Content -Path 'C:\Users\CJM\console-watch\bgt_count.txt' -Value ("{0} total={1} {2}" -f (Get-Date -Format 'HH:mm:ss'), $r.Count, ($r -join ','))
