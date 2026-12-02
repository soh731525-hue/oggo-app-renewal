using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Media.Imaging;
using OggoPromo.Models;
using OggoPromo.Render;
using OggoPromo.Services;
using OggoPromo.Templates;

namespace OggoPromo;

public partial class MainWindow : Window
{
    private readonly PromoSettings _settings = PromoSettings.Load();
    private bool _loading = true;

    public MainWindow()
    {
        InitializeComponent();

        Loaded += (_, _) =>
        {
            QrBox.Text = _settings.QrUrlTemplate;
            LogoBox.Text = _settings.LogoPath;
            OutBox.Text = _settings.ResolvedOutput;
            SvgChk.IsChecked = _settings.ExportSvg;
            PdfChk.IsChecked = _settings.ExportPdf;
            PngChk.IsChecked = _settings.ExportPng;
            BleedChk.IsChecked = _settings.IncludeBleed;

            foreach (var box in new[] { NameBox, CodeBox, PhoneBox, CategoryBox, QrBox, LogoBox })
                box.TextChanged += (_, _) => { if (!_loading) Redraw(); };
            BleedChk.Click += (_, _) => Redraw();

            _loading = false;
            Redraw();
        };
    }

    private StoreInfo CurrentStore() => new()
    {
        Name = NameBox.Text.Trim(),
        Code = CodeBox.Text.Trim(),
        Phone = PhoneBox.Text.Trim(),
        Category = CategoryBox.Text.Trim(),
    };

    private void PullSettings()
    {
        _settings.QrUrlTemplate = QrBox.Text.Trim();
        _settings.LogoPath = LogoBox.Text.Trim();
        _settings.OutputFolder = OutBox.Text.Trim();
        _settings.ExportSvg = SvgChk.IsChecked == true;
        _settings.ExportPdf = PdfChk.IsChecked == true;
        _settings.ExportPng = PngChk.IsChecked == true;
        _settings.IncludeBleed = BleedChk.IsChecked == true;
        _settings.Save();
    }

    // ── 미리보기 ──────────────────────────────────────────────
    private void Redraw()
    {
        PullSettings();
        try
        {
            var svg = TablePopTemplate.BuildSvg(CurrentStore(), _settings);
            var picture = Exporter.Load(svg);
            if (picture is null) { Status("미리보기를 그리지 못했습니다."); return; }

            var w = TablePopTemplate.CanvasW(_settings.IncludeBleed);
            var h = TablePopTemplate.CanvasH(_settings.IncludeBleed);

            // 화면용이라 150dpi 면 충분하다
            var tmp = Path.Combine(Path.GetTempPath(), "oggo_promo_preview.png");
            Exporter.WritePng(picture, w, h, tmp, 150);

            var bmp = new BitmapImage();
            bmp.BeginInit();
            bmp.CacheOption = BitmapCacheOption.OnLoad;
            bmp.CreateOptions = BitmapCreateOptions.IgnoreImageCache;
            bmp.UriSource = new Uri(tmp);
            bmp.EndInit();
            PreviewImage.Source = bmp;

            PreviewNote.Text = _settings.IncludeBleed
                ? $"재단여백 포함 {w:0.#}×{h:0.#}mm · 재단 후 100×150mm"
                : $"{w:0.#}×{h:0.#}mm";
            Status("준비됐습니다.");
        }
        catch (Exception ex)
        {
            Status($"미리보기 실패 — {ex.Message}");
        }
    }

    // ── 한 장 만들기 ──────────────────────────────────────────
    private void MakeButton_Click(object sender, RoutedEventArgs e)
    {
        var store = CurrentStore();
        if (!store.IsValid) { Status("매장명을 넣어주세요."); return; }

        PullSettings();
        var (ok, errors) = MakeFor([store]);
        Status(errors.Count == 0
            ? $"{ok}개 파일을 만들었습니다."
            : $"{ok}개 성공, {errors.Count}개 실패 — {errors[0]}");
    }

    // ── CSV 일괄 ──────────────────────────────────────────────
    private void BatchButton_Click(object sender, RoutedEventArgs e)
    {
        var dlg = new Microsoft.Win32.OpenFileDialog
        {
            Title = "매장 목록 CSV 를 고르세요",
            Filter = "CSV 파일 (*.csv)|*.csv|모든 파일 (*.*)|*.*",
        };
        if (dlg.ShowDialog() != true) return;

        PullSettings();

        var stores = StoreCsv.Read(dlg.FileName, out var problems);
        if (stores.Count == 0)
        {
            System.Windows.MessageBox.Show(
                "읽을 매장이 없습니다.\n\n" + string.Join("\n", problems.Take(8)),
                "CSV 읽기", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        var head = string.Join("\n", stores.Take(5).Select(s => $"  {s.Name}  ({s.Code})"));
        if (stores.Count > 5) head += $"\n  … 그 외 {stores.Count - 5}곳";

        var answer = System.Windows.MessageBox.Show(
            $"매장 {stores.Count}곳을 만듭니다.\n\n{head}\n\n저장 위치: {_settings.ResolvedOutput}\n\n진행할까요?",
            "한 번에 만들기", MessageBoxButton.OKCancel, MessageBoxImage.Question);
        if (answer != MessageBoxResult.OK) return;

        var (ok, errors) = MakeFor(stores);

        var report = $"매장 {stores.Count}곳 · 파일 {ok}개를 만들었습니다.";
        if (problems.Count > 0) report += $"\n건너뛴 줄 {problems.Count}개.";
        if (errors.Count > 0) report += $"\n\n실패:\n{string.Join("\n", errors.Take(8))}";

        System.Windows.MessageBox.Show(report, "완료", MessageBoxButton.OK, MessageBoxImage.Information);
        Status(report.Split('\n')[0]);
    }

    /// <summary>매장 목록을 돌며 파일을 만든다. 만든 파일 수와 실패 목록을 돌려준다.</summary>
    private (int made, List<string> errors) MakeFor(IReadOnlyList<StoreInfo> stores)
    {
        var made = 0;
        var errors = new List<string>();
        var outDir = _settings.ResolvedOutput;
        var w = TablePopTemplate.CanvasW(_settings.IncludeBleed);
        var h = TablePopTemplate.CanvasH(_settings.IncludeBleed);

        foreach (var s in stores)
        {
            try
            {
                var svg = TablePopTemplate.BuildSvg(s, _settings);
                var stem = Path.Combine(outDir, $"테이블POP_{s.SafeFileName}");

                if (_settings.ExportSvg) { Exporter.WriteSvg(svg, stem + ".svg"); made++; }

                if (_settings.ExportPdf || _settings.ExportPng)
                {
                    var picture = Exporter.Load(svg)
                        ?? throw new InvalidOperationException("SVG 를 읽지 못했습니다");

                    if (_settings.ExportPdf) { Exporter.WritePdf(picture, w, h, stem + ".pdf"); made++; }
                    if (_settings.ExportPng) { Exporter.WritePng(picture, w, h, stem + ".png", Brand.Dpi); made++; }
                }
            }
            catch (Exception ex)
            {
                errors.Add($"{s.Name} — {ex.Message}");
            }
        }

        return (made, errors);
    }

    // ── 고르기 ────────────────────────────────────────────────
    private void LogoPickButton_Click(object sender, RoutedEventArgs e)
    {
        var dlg = new Microsoft.Win32.OpenFileDialog
        {
            Title = "로고 파일을 고르세요",
            Filter = "이미지 (*.png;*.jpg;*.jpeg)|*.png;*.jpg;*.jpeg|모든 파일 (*.*)|*.*",
        };
        if (dlg.ShowDialog() == true) LogoBox.Text = dlg.FileName;
    }

    private void OutPickButton_Click(object sender, RoutedEventArgs e)
    {
        var dlg = new Microsoft.Win32.OpenFolderDialog
        {
            Title = "저장할 폴더를 고르세요",
            InitialDirectory = _settings.ResolvedOutput,
        };
        if (dlg.ShowDialog() == true) OutBox.Text = dlg.FolderName;
    }

    private void OpenOutButton_Click(object sender, RoutedEventArgs e)
    {
        try
        {
            Directory.CreateDirectory(_settings.ResolvedOutput);
            Process.Start(new ProcessStartInfo(_settings.ResolvedOutput) { UseShellExecute = true });
        }
        catch (Exception ex) { Status($"폴더를 열 수 없습니다 — {ex.Message}"); }
    }

    private void Status(string text) => StatusText.Text = text;
}
