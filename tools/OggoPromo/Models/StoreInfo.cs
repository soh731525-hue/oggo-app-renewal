using System.IO;

namespace OggoPromo.Models;

/// <summary>판촉물 한 장에 들어갈 매장 정보.</summary>
public sealed class StoreInfo
{
    public string Name { get; set; } = "";
    public string Category { get; set; } = "";
    public string Address { get; set; } = "";
    public string Phone { get; set; } = "";

    /// <summary>매장 코드. QR 주소에 끼워 넣는다.</summary>
    public string Code { get; set; } = "";

    public bool IsValid => !string.IsNullOrWhiteSpace(Name);

    /// <summary>파일 이름에 쓸 수 있게 다듬는다.</summary>
    public string SafeFileName
    {
        get
        {
            var name = string.IsNullOrWhiteSpace(Name) ? "매장" : Name.Trim();
            foreach (var c in Path.GetInvalidFileNameChars()) name = name.Replace(c, '_');
            return string.IsNullOrWhiteSpace(Code) ? name : $"{name}_{Code}";
        }
    }
}
