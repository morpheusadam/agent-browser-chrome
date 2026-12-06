// Sets a window's / shortcut's AppUserModelID + relaunch icon so the agent Chrome gets its own taskbar group and icon.
using System; using System.Runtime.InteropServices; using System.Text;
public static class AgentTag {
  delegate bool EP(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumWindows(EP f, IntPtr l);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr h, int m, IntPtr w, IntPtr l);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr LoadImage(IntPtr i, string n, uint t, int cx, int cy, uint f);
  [DllImport("shell32.dll")] static extern int SHGetPropertyStoreForWindow(IntPtr h, ref Guid g, [MarshalAs(UnmanagedType.Interface)] out IPropertyStore s);
  [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SHGetPropertyStoreFromParsingName(string p, IntPtr b, int f, ref Guid g, [MarshalAs(UnmanagedType.Interface)] out IPropertyStore s);
  [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
  interface IPropertyStore { int GetCount(out uint c); int GetAt(uint i, out PK k); int GetValue(ref PK k, out PV v); int SetValue(ref PK k, ref PV v); int Commit(); }
  [StructLayout(LayoutKind.Sequential)] struct PK { public Guid f; public uint p; }
  [StructLayout(LayoutKind.Explicit)] struct PV { [FieldOffset(0)] public ushort vt; [FieldOffset(8)] public IntPtr p; }
  static readonly Guid FMT = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3");
  static Guid IID = new Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99");
  static void Set(IPropertyStore s, uint pid, string val) {
    var k = new PK { f = FMT, p = pid }; var v = new PV { vt = 31, p = Marshal.StringToCoTaskMemUni(val) };
    s.SetValue(ref k, ref v); Marshal.FreeCoTaskMem(v.p);
  }
  // Tag every visible Chrome top-level window of process pid; returns count
  public static int Tag(uint pid, string ico, string relaunch, string appId, string name) {
    IntPtr big = LoadImage(IntPtr.Zero, ico, 1, 32, 32, 0x10), small = LoadImage(IntPtr.Zero, ico, 1, 16, 16, 0x10);
    int n = 0;
    EnumWindows((h, l) => {
      uint p; GetWindowThreadProcessId(h, out p);
      if (p != pid || !IsWindowVisible(h)) return true;
      var sb = new StringBuilder(64); GetClassName(h, sb, 64);
      if (!sb.ToString().StartsWith("Chrome_WidgetWin")) return true;
      IPropertyStore s;
      if (SHGetPropertyStoreForWindow(h, ref IID, out s) == 0) {
        Set(s, 5, appId);                       // AppUserModel.ID
        Set(s, 2, relaunch);                    // RelaunchCommand
        Set(s, 3, ico + ",0");                  // RelaunchIconResource
        Set(s, 4, name);             // RelaunchDisplayNameResource
        Marshal.ReleaseComObject(s);
      }
      if (big != IntPtr.Zero) SendMessage(h, 0x80, (IntPtr)1, big);
      if (small != IntPtr.Zero) SendMessage(h, 0x80, IntPtr.Zero, small);
      n++; return true;
    }, IntPtr.Zero);
    return n;
  }
  public static void SetLinkAumid(string lnk, string appId) {
    IPropertyStore s;
    int hr = SHGetPropertyStoreFromParsingName(lnk, IntPtr.Zero, 2, ref IID, out s);
    if (hr != 0) throw new Exception("open lnk hr=" + hr);
    Set(s, 5, appId); s.Commit(); Marshal.ReleaseComObject(s);
  }
}

