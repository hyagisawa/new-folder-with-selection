# NewFolderWithSelection.ps1
# Explorerで選択中のファイル/フォルダを新しいフォルダにまとめる

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class NativeMethods {
    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();
}
"@

# フォアグラウンドウィンドウのハンドルを取得
$hwnd = [NativeMethods]::GetForegroundWindow()

# ExplorerウィンドウをShell COMで列挙
$shell = New-Object -ComObject Shell.Application
$explorerWindow = $null

foreach ($win in @($shell.Windows())) {
    try {
        if ($null -ne $win -and [IntPtr]::new($win.HWND) -eq $hwnd) {
            $explorerWindow = $win
            break
        }
    } catch {}
}

# フォールバック: 選択アイテムがあるウィンドウを探す
if ($null -eq $explorerWindow) {
    foreach ($win in @($shell.Windows())) {
        try {
            if ($null -ne $win -and $win.Document.SelectedItems().Count -gt 0) {
                $explorerWindow = $win
                break
            }
        } catch {}
    }
}

if ($null -eq $explorerWindow) {
    [System.Windows.Forms.MessageBox]::Show(
        "Explorerウィンドウが見つかりませんでした。`nExplorerから実行してください。",
        "エラー",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
    exit
}

$selectedItems = @($explorerWindow.Document.SelectedItems())
if ($selectedItems.Count -eq 0) { exit }

$currentFolder = $explorerWindow.Document.Folder.Self.Path

# ---- フォルダ名入力ダイアログ ----
$form = New-Object System.Windows.Forms.Form
$form.Text = "新しいフォルダにまとめる"
$form.Size = New-Object System.Drawing.Size(420, 170)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.TopMost = $true

$label = New-Object System.Windows.Forms.Label
$label.Text = "$($selectedItems.Count) 個の項目を移動します。新しいフォルダ名:"
$label.Location = New-Object System.Drawing.Point(12, 18)
$label.Size = New-Object System.Drawing.Size(390, 20)
$form.Controls.Add($label)

$textBox = New-Object System.Windows.Forms.TextBox
$textBox.Location = New-Object System.Drawing.Point(12, 44)
$textBox.Size = New-Object System.Drawing.Size(390, 24)
$textBox.Text = "新しいフォルダ"
$textBox.SelectAll()
$form.Controls.Add($textBox)

$okButton = New-Object System.Windows.Forms.Button
$okButton.Text = "OK"
$okButton.Size = New-Object System.Drawing.Size(90, 30)
$okButton.Location = New-Object System.Drawing.Point(222, 85)
$okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
$form.AcceptButton = $okButton
$form.Controls.Add($okButton)

$cancelButton = New-Object System.Windows.Forms.Button
$cancelButton.Text = "キャンセル"
$cancelButton.Size = New-Object System.Drawing.Size(90, 30)
$cancelButton.Location = New-Object System.Drawing.Point(318, 85)
$cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
$form.CancelButton = $cancelButton
$form.Controls.Add($cancelButton)

# フォーカスをテキストボックスに当てる
$form.Add_Shown({ $textBox.Focus() })

$result = $form.ShowDialog()
if ($result -ne [System.Windows.Forms.DialogResult]::OK) { exit }

$folderName = $textBox.Text.Trim()

# ファイル名として使えない文字をチェック
if ($folderName -eq "" -or $folderName -match '[\\/:*?"<>|]') {
    [System.Windows.Forms.MessageBox]::Show(
        "無効なフォルダ名です。次の文字は使用できません: \ / : * ? `" < > |",
        "エラー",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    exit
}

# 同名フォルダが存在する場合は連番を付ける
$newFolderPath = Join-Path $currentFolder $folderName
$baseName = $folderName
$counter = 1
while (Test-Path $newFolderPath) {
    $folderName = "$baseName ($counter)"
    $newFolderPath = Join-Path $currentFolder $folderName
    $counter++
}

# フォルダ作成 & 移動
try {
    New-Item -ItemType Directory -Path $newFolderPath -Force | Out-Null

    $errors = @()
    foreach ($item in $selectedItems) {
        try {
            Move-Item -Path $item.Path -Destination $newFolderPath -Force
        } catch {
            $errors += $item.Name
        }
    }

    if ($errors.Count -gt 0) {
        [System.Windows.Forms.MessageBox]::Show(
            "以下の項目を移動できませんでした:`n" + ($errors -join "`n"),
            "一部エラー",
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
    }
} catch {
    [System.Windows.Forms.MessageBox]::Show(
        "エラーが発生しました:`n$_",
        "エラー",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
}
