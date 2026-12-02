using System.Windows;

namespace DownloadsTidy;

public partial class App : Application
{
    /// <summary>--tray 로 시작하면 창을 띄우지 않고 트레이에서 시작한다.</summary>
    public static bool StartHidden { get; private set; }

    protected override void OnStartup(StartupEventArgs e)
    {
        StartHidden = e.Args.Any(a =>
            a.Equals("--tray", StringComparison.OrdinalIgnoreCase) ||
            a.Equals("/tray", StringComparison.OrdinalIgnoreCase));

        base.OnStartup(e);
    }
}
