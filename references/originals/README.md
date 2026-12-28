# 文献原件与核验

[文献导读](../README.md) · [文件清单](../清单.csv) · [阅读笔记模板](../notes/阅读笔记模板.md)

九份原文按 01–09 编号。文件名、字节数及 SHA-256 见清单。原文 PDF 保留在本地，仓库同步本目录说明和清单。换电脑时需另行复制 PDF，MATLAB 实验与网页回放无需论文即可运行。

## 检查九个文件是否齐全

在仓库根目录的 PowerShell 中运行以下只读检查。每个文件显示“通过”“缺失”或“内容不同”。如果文件经过批注或换版，先保留两份并核对内容。

```powershell
$rows = Import-Csv -LiteralPath 'references/清单.csv' -Encoding utf8
foreach ($row in $rows) {
    $path = Join-Path 'references/originals' $row.Filename
    $state = '缺失'
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        $file = Get-Item -LiteralPath $path
        $sum = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        $state = if ($file.Length -eq [long]$row.Bytes -and $sum -eq $row.SHA256) {
            '通过'
        } else {
            '内容不同'
        }
    }
    [pscustomobject]@{ File = $row.Filename; Status = $state }
}
```
