using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Windows;
using System.Windows.Threading;
using DownloadsTidy.Models;
using DownloadsTidy.Services;
using Forms = System.Windows.Forms;

namespace DownloadsTidy;

/// <summary>미리보기 표에 올라가는 한 줄.</summary>
public sealed class PlanRow
{
    public string Name { get; init; } = "";
    public string Category { get; init; } = "";
    public string Note { get; init; } = "";
}

public partial class MainWindow : Window
{
    private AppSettings _settings = AppSettings.Load();
    private readonly ObservableCollection<Rule> _rules = [];
    private readonly ObservableCollection<PlanRow> _planRows = [];
    private readonly StringBuilder _log = new();

    private FileSystemWatcher? _watcher;
    private DispatcherTimer? _debounce;
    private Forms.NotifyIcon? _tray;
    private bool _reallyExit;
    private bool _loading = true;

    public MainWindow()
    {
        InitializeComponent();
        RuleGrid.ItemsSource = _rules;
        PlanGrid.ItemsSource = _planRows;

        Loaded += (_, _) =>
        {
            ApplySettingsToUi();
            SetUpTray();
            RestartWatcher();
            _loading = false;
            Log($"시작했습니다. 감시 폴더: {_settings.ResolvedWatchFolder}");
            RefreshPreview(quiet: true);

            if (App.StartHidden && _settings.MinimizeToTray)
            {
                Hide();
                Log("트레이에서 시작했습니다.");
            }
        };
    }

    // ── 설정 ↔ 화면 ───────────────────────────────────────────
    private void ApplySettingsToUi()
    {
        FolderBox.Text = _settings.ResolvedWatchFolder;
        AutoChk.IsChecked = _settings.AutoOrganize;
        MonthChk.IsChecked = _settings.UseMonthSubfolder;
        FoldersChk.IsChecked = _settings.MoveFolders;
        TrayChk.IsChecked = _settings.MinimizeToTray;
        AgeBox.Text = _settings.MinAgeMinutes.ToString();
        OtherBox.Text = _settings.OtherFolder;
        StartupChk.IsChecked = StartupRegistration.IsEnabled();

        _rules.Clear();
        foreach (var r in _settings.Rules) _rules.Add(r);

        AutoChk.Click += (_, _) => { _settings.AutoOrganize = AutoChk.IsChecked == true; SaveAndRestart(); };
        MonthChk.Click += (_, _) => { _settings.UseMonthSubfolder = MonthChk.IsChecked == true; SaveAndRestart(); };
        FoldersChk.Click += (_, _) => { _settings.MoveFolders = FoldersChk.IsChecked == true; SaveAndRestart(); };
        TrayChk.Click += (_, _) => { _settings.MinimizeToTray = TrayChk.IsChecked == true; Save(); };
        AgeBox.LostFocus += (_, _) =>
        {
            _settings.MinAgeMinutes = int.TryParse(AgeBox.Text, out var n) && n >= 0 ? n : 1;
            AgeBox.Text = _settings.MinAgeMinutes.ToString();
            SaveAndRestart();
        };
        OtherBox.LostFocus += (_, _) => { _settings.OtherFolder = OtherBox.Text.Trim(); SaveAndRestart(); };
    }

    private void Save()
    {
        if (_loading) return;
        _settings.Rules = [.. _rules];
        _settings.Save();
    }

    private void SaveAndRestart()
    {
        Save();
        RestartWatcher();
        RefreshPreview(quiet: true);
    }

    // ── 감시 ──────────────────────────────────────────────────
    private void RestartWatcher()
    {
        _watcher?.Dispose();
        _watcher = null;

        if (!_settings.AutoOrganize) return;

        var root = _settings.ResolvedWatchFolder;
        if (!Directory.Exists(root)) return;

        try
        {
            _watcher = new FileSystemWatcher(root)
            {
                IncludeSubdirectories = false,
                NotifyFilter = NotifyFilters.FileName | NotifyFilters.LastWrite | NotifyFilters.DirectoryName,
            };
            _watcher.Created += OnFolderChanged;
            _watcher.Renamed += OnFolderChanged;
            _watcher.Changed += OnFolderChanged;
            _watcher.EnableRaisingEvents = true;
            Log("자동 정리를 켰습니다.");
        }
        catch (Exception ex)
        {
            Log($"폴더를 감시할 수 없습니다 — {ex.Message}");
        }
    }

    /// <summary>다운로드가 끝날 때까지 기다렸다가 한 번만 정리한다.</summary>
    private void OnFolderChanged(object sender, FileSystemEventArgs e)
    {
        Dispatcher.Invoke(() =>
        {
            _debounce?.Stop();
            _debounce = new DispatcherTimer { Interval = TimeSpan.FromSeconds(5) };
            _debounce.Tick += (_, _) =>
            {
                _debounce?.Stop();
                _debounce = null;
                RunOrganize(silent: true);
            };
            _debounce.Start();
        });
    }

    // ── 미리보기 ──────────────────────────────────────────────
    private void RefreshPreview(bool quiet)
    {
        Save();
        var tidier = new Tidier(_settings);
        var plans = tidier.Plan(out var skipped);

        _planRows.Clear();
        foreach (var p in plans)
            _planRows.Add(new PlanRow
            {
                Name = Path.GetFileName(p.From),
                Category = p.Category + (p.IsFolder ? " (폴더)" : ""),
                Note = "",
            });
        foreach (var s in skipped)
        {
            var parts = s.Split(" — ", 2);
            _planRows.Add(new PlanRow
            {
                Name = parts[0],
                Category = "그대로 둠",
                Note = parts.Length > 1 ? parts[1] : "",
            });
        }

        OrganizeButton.IsEnabled = plans.Count > 0;
        var last = tidier.LastBatchTime();
        UndoButton.IsEnabled = last is not null;

        Status(plans.Count == 0
            ? $"옮길 파일이 없습니다. 그대로 두는 항목 {skipped.Count}개."
            : $"{plans.Count}개를 옮길 수 있습니다. 그대로 두는 항목 {skipped.Count}개.");

        if (!quiet) Log($"미리보기 — 옮길 것 {plans.Count}개, 그대로 둘 것 {skipped.Count}개");
    }

    private void PreviewButton_Click(object sender, RoutedEventArgs e) => RefreshPreview(quiet: false);

    // ── 정리 ──────────────────────────────────────────────────
    private void OrganizeButton_Click(object sender, RoutedEventArgs e) => RunOrganize(silent: false);

    private void RunOrganize(bool silent)
    {
        Save();
        var tidier = new Tidier(_settings);
        var plans = tidier.Plan(out _);

        if (plans.Count == 0)
        {
            if (!silent) Status("옮길 파일이 없습니다.");
            return;
        }

        if (!silent)
        {
            var preview = string.Join("\n", plans.Take(12).Select(p => $"  {Path.GetFileName(p.From)}  →  {p.Category}"));
            if (plans.Count > 12) preview += $"\n  … 그 외 {plans.Count - 12}개";

            var answer = System.Windows.MessageBox.Show(
                $"{plans.Count}개를 옮깁니다.\n\n{preview}\n\n진행할까요? 되돌리기가 됩니다.",
                "다운로드 정리",
                MessageBoxButton.OKCancel,
                MessageBoxImage.Question);
            if (answer != MessageBoxResult.OK) return;
        }

        var (moved, errors) = tidier.Execute(plans);

        Log($"{moved}개를 옮겼습니다." + (errors.Count > 0 ? $" 실패 {errors.Count}개." : ""));
        foreach (var err in errors) Log($"  실패 — {err}");

        Status($"{moved}개를 옮겼습니다." + (errors.Count > 0 ? $" {errors.Count}개는 옮기지 못했습니다." : ""));

        if (silent && moved > 0)
            _tray?.ShowBalloonTip(3000, "다운로드 정리", $"{moved}개를 옮겼습니다.", Forms.ToolTipIcon.Info);

        RefreshPreview(quiet: true);
    }

    // ── 되돌리기 ──────────────────────────────────────────────
    private void UndoButton_Click(object sender, RoutedEventArgs e)
    {
        var tidier = new Tidier(_settings);
        var last = tidier.LastBatchTime();
        if (last is null)
        {
            Status("되돌릴 기록이 없습니다.");
            return;
        }

        var answer = System.Windows.MessageBox.Show(
            $"{last:yyyy-MM-dd HH:mm}에 정리한 것을 제자리로 되돌립니다.\n진행할까요?",
            "되돌리기", MessageBoxButton.OKCancel, MessageBoxImage.Question);
        if (answer != MessageBoxResult.OK) return;

        var (restored, errors) = tidier.UndoLast();
        Log($"{restored}개를 제자리로 되돌렸습니다." + (errors.Count > 0 ? $" 실패 {errors.Count}개." : ""));
        foreach (var err in errors) Log($"  실패 — {err}");
        Status($"{restored}개를 되돌렸습니다.");
        RefreshPreview(quiet: true);
    }

    // ── 폴더 ──────────────────────────────────────────────────
    private void BrowseButton_Click(object sender, RoutedEventArgs e)
    {
        var dlg = new Microsoft.Win32.OpenFolderDialog
        {
            Title = "감시할 폴더를 고르세요",
            InitialDirectory = _settings.ResolvedWatchFolder,
        };
        if (dlg.ShowDialog() == true)
        {
            _settings.WatchFolder = dlg.FolderName;
            FolderBox.Text = _settings.ResolvedWatchFolder;
            Log($"감시 폴더를 바꿨습니다: {_settings.ResolvedWatchFolder}");
            SaveAndRestart();
        }
    }

    private void OpenFolderButton_Click(object sender, RoutedEventArgs e)
    {
        try
        {
            Process.Start(new ProcessStartInfo(_settings.ResolvedWatchFolder) { UseShellExecute = true });
        }
        catch (Exception ex)
        {
            Status($"폴더를 열 수 없습니다 — {ex.Message}");
        }
    }

    // ── 규칙 ──────────────────────────────────────────────────
    private void ResetRulesButton_Click(object sender, RoutedEventArgs e)
    {
        var answer = System.Windows.MessageBox.Show(
            "규칙을 처음 상태로 되돌립니다. 직접 고치신 내용은 사라집니다.\n진행할까요?",
            "기본 규칙으로", MessageBoxButton.OKCancel, MessageBoxImage.Warning);
        if (answer != MessageBoxResult.OK) return;

        _rules.Clear();
        foreach (var r in AppSettings.DefaultRules()) _rules.Add(r);
        Save();
        Log("규칙을 기본값으로 되돌렸습니다.");
        RefreshPreview(quiet: true);
    }

    // ── 시작 프로그램 ─────────────────────────────────────────
    private void StartupChk_Click(object sender, RoutedEventArgs e)
    {
        var want = StartupChk.IsChecked == true;
        if (StartupRegistration.Set(want, out var message)) Log(message);
        else
        {
            Log($"시작 프로그램 등록 실패 — {message}");
            StartupChk.IsChecked = StartupRegistration.IsEnabled();
        }
    }

    // ── 트레이 ────────────────────────────────────────────────
    private void SetUpTray()
    {
        try
        {
            var menu = new Forms.ContextMenuStrip();
            menu.Items.Add("창 열기", null, (_, _) => ShowWindow());
            menu.Items.Add("지금 정리", null, (_, _) => { ShowWindow(); RunOrganize(silent: false); });
            menu.Items.Add(new Forms.ToolStripSeparator());
            menu.Items.Add("끝내기", null, (_, _) => { _reallyExit = true; Close(); });

            _tray = new Forms.NotifyIcon
            {
                Icon = System.Drawing.SystemIcons.Application,
                Text = "다운로드 정리",
                Visible = true,
                ContextMenuStrip = menu,
            };
            _tray.DoubleClick += (_, _) => ShowWindow();
        }
        catch (Exception ex)
        {
            Log($"트레이 아이콘을 만들 수 없습니다 — {ex.Message}");
        }
    }

    private void ShowWindow()
    {
        Show();
        WindowState = WindowState.Normal;
        Activate();
    }

    protected override void OnClosing(CancelEventArgs e)
    {
        if (!_reallyExit && _settings.MinimizeToTray && _tray is not null)
        {
            e.Cancel = true;
            Hide();
            _tray.ShowBalloonTip(2000, "다운로드 정리", "트레이에서 계속 감시합니다.", Forms.ToolTipIcon.None);
            return;
        }

        Save();
        _watcher?.Dispose();
        if (_tray is not null) { _tray.Visible = false; _tray.Dispose(); }
        base.OnClosing(e);
    }

    // ── 기록 ──────────────────────────────────────────────────
    private void Log(string line)
    {
        _log.Insert(0, $"[{DateTime.Now:HH:mm:ss}] {line}\n");
        if (_log.Length > 40000) _log.Length = 40000;
        LogBox.Text = _log.ToString();
    }

    private void Status(string text) => StatusText.Text = text;
}
