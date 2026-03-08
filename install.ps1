# install.ps1
# 「選択項目を新しいフォルダにまとめる」コンテキストメニューをインストールする
# 管理者権限不要（HKCU = 現在のユーザーのみ）

$scriptDir  = "$env:USERPROFILE\Scripts"
$scriptPath = "$scriptDir\NewFolderWithSelection.ps1"

# ---- スクリプトを所定の場所にコピー ----
New-Item -ItemType Directory -Path $scriptDir -Force | Out-Null

$workerScript = Join-Path $PSScriptRoot "NewFolderWithSelection.ps1"
if (-not (Test-Path $workerScript)) {
    Write-Error "NewFolderWithSelection.ps1 が見つかりません。install.ps1 と同じフォルダに置いてください。"
    exit 1
}
Copy-Item -Path $workerScript -Destination $scriptPath -Force

# ---- レジストリ登録 ----
# powershell.exe 起動コマンド
# -STA: WinForms に必要なシングルスレッドアパートメントモード
# -WindowStyle Hidden: コンソールウィンドウを非表示
$command = "powershell.exe -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$scriptPath`""

# ファイル右クリック時のメニュー
$fileKey = "HKCU:\Software\Classes\*\shell\NewFolderWithSelection"
New-Item -Path "$fileKey\command" -Force | Out-Null
Set-ItemProperty -Path $fileKey -Name "(default)"        -Value "選択項目を新しいフォルダにまとめる"
Set-ItemProperty -Path $fileKey -Name "MultiSelectModel" -Value "Player"  # 複数選択時に表示
Set-ItemProperty -Path $fileKey -Name "Icon"             -Value "shell32.dll,-319"
Set-ItemProperty -Path "$fileKey\command" -Name "(default)" -Value $command

# フォルダ右クリック時のメニュー
$dirKey = "HKCU:\Software\Classes\Directory\shell\NewFolderWithSelection"
New-Item -Path "$dirKey\command" -Force | Out-Null
Set-ItemProperty -Path $dirKey -Name "(default)" -Value "選択項目を新しいフォルダにまとめる"
Set-ItemProperty -Path $dirKey -Name "Icon"      -Value "shell32.dll,-319"
Set-ItemProperty -Path "$dirKey\command" -Name "(default)" -Value $command

Write-Host ""
Write-Host "✅ インストール完了！" -ForegroundColor Green
Write-Host "   スクリプト: $scriptPath"
Write-Host ""
Write-Host "💡 使い方: Explorerで複数ファイル/フォルダを選択 → 右クリック →"
Write-Host "   「選択項目を新しいフォルダにまとめる」"
Write-Host ""
Write-Host "⚠️  反映されない場合は Explorer を再起動してください。"
Write-Host "   (タスクマネージャーで explorer.exe を再起動)"
