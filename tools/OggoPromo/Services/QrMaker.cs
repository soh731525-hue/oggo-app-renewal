using QRCoder;

namespace OggoPromo.Services;

/// <summary>QR 코드를 모듈 격자로 만든다. 그리는 건 템플릿이 한다.</summary>
public static class QrMaker
{
    /// <summary>
    /// true 인 칸이 검은 모듈이다.
    /// 오류정정은 Q(25%)로 둔다 — 인쇄물이 긁히거나 가려져도 읽히게.
    /// </summary>
    public static bool[,] Matrix(string text)
    {
        using var gen = new QRCodeGenerator();
        using var data = gen.CreateQrCode(text, QRCodeGenerator.ECCLevel.Q);

        var rows = data.ModuleMatrix.Count;
        var m = new bool[rows, rows];
        for (var y = 0; y < rows; y++)
        {
            var row = data.ModuleMatrix[y];
            for (var x = 0; x < rows; x++)
                m[y, x] = row[x];
        }
        return m;
    }
}
