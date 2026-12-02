using System.Windows;

namespace DownloadsTidy;

// WinForms 쪽에도 같은 이름이 있어 어느 쪽인지 분명히 적는다
public partial class App : System.Windows.Application
{
    /// <summary>--tray 로 시작하면 창을 띄우지 않고 트레이에서 시작한다.</summary>
    public static bool StartHidden { get; private set; }

    protected override void OnStartup(System.Windows.StartupEventArgs e)
    {
        StartHidden = e.Args.Any(a =>
            a.Equals("--tray", StringComparison.OrdinalIgnoreCase) ||
            a.Equals("/tray", StringComparison.OrdinalIgnoreCase));

        base.OnStartup(e);
    }
}
