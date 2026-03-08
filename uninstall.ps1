# uninstall.ps1
# 「選択項目を新しいフォルダにまとめる」コンテキストメニューをアンインストールする

$scriptPath = "$env:USERPROFILE\Scripts\NewFolderWithSelection.ps1"

# レジストリ削除
$keys = @(
    "HKCU:\Software\Classes\*\shell\NewFolderWithSelection"
    "HKCU:\Software\Classes\Directory\shell\NewFolderWithSelection"
)

foreach ($key in $keys) {
    if (Test-Path $key) {
        Remove-Item -Path $key -Recurse -Force
        Write-Host "🗑️  削除: $key" -ForegroundColor Yellow
    }
}

# スクリプト本体を削除
if (Test-Path $scriptPath) {
    Remove-Item -Path $scriptPath -Force
    Write-Host "🗑️  削除: $scriptPath" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✅ アンインストール完了！" -ForegroundColor Green
Write-Host "⚠️  反映されない場合は Explorer を再起動してください。"
