using Microsoft.Win32;

namespace DownloadsTidy.Services;

/// <summary>
/// 윈도우 시작할 때 같이 켜지도록 등록한다.
/// 현재 사용자(HKCU)에만 쓴다 — 관리자 권한이 필요 없고 다른 계정에 영향을 주지 않는다.
/// </summary>
public static class StartupRegistration
{
    private const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string ValueName = "DownloadsTidy";

    public static bool IsEnabled()
    {
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(RunKey);
            return key?.GetValue(ValueName) is not null;
        }
        catch { return false; }
    }

    /// <summary>등록하거나 해제한다. 성공 여부를 돌려준다.</summary>
    public static bool Set(bool enabled, out string message)
    {
        message = "";
        try
        {
            using var key = Registry.CurrentUser.OpenSubKey(RunKey, writable: true);
            if (key is null)
            {
                message = "시작 프로그램 설정을 열 수 없습니다.";
                return false;
            }

            if (enabled)
            {
                var exe = Environment.ProcessPath;
                if (string.IsNullOrEmpty(exe))
                {
                    message = "실행 파일 경로를 알 수 없습니다.";
                    return false;
                }
                // --tray: 시작할 때 창을 띄우지 않고 트레이에서 시작
                key.SetValue(ValueName, $"\"{exe}\" --tray");
                message = "윈도우 시작 시 자동으로 켜집니다.";
            }
            else
            {
                key.DeleteValue(ValueName, throwOnMissingValue: false);
                message = "자동 실행을 해제했습니다.";
            }
            return true;
        }
        catch (Exception ex)
        {
            message = ex.Message;
            return false;
        }
    }
}
