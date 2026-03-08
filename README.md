# New Folder With Selection

Explorerで選択したファイル・フォルダを、右クリックメニューから新しいフォルダにまとめる PowerShell ツールです。

## 機能

- Explorerで複数のファイル/フォルダを選択した状態で右クリックすると「**選択項目を新しいフォルダにまとめる**」が表示される
- ダイアログでフォルダ名を入力し、選択項目をまとめて移動
- 同名フォルダが存在する場合は自動で連番を付与（例: `新しいフォルダ (1)`）
- 管理者権限不要（レジストリは HKCU に登録）

## ファイル構成

| ファイル | 説明 |
|---|---|
| `NewFolderWithSelection.ps1` | メインスクリプト（フォルダ作成・移動処理） |
| `install.ps1` | コンテキストメニューのインストール |
| `uninstall.ps1` | コンテキストメニューのアンインストール |

## インストール

PowerShell で `install.ps1` を実行します（管理者権限不要）。

```powershell
.\install.ps1
```

インストールされるもの:
- スクリプト本体: `%USERPROFILE%\Scripts\NewFolderWithSelection.ps1`
- レジストリ: ファイル用 `HKCU:\Software\Classes\*\shell\NewFolderWithSelection`
- レジストリ: フォルダ用 `HKCU:\Software\Classes\Directory\shell\NewFolderWithSelection`

> メニューが反映されない場合は Explorer を再起動してください（タスクマネージャーで `explorer.exe` を再起動）。

## 使い方

1. エクスプローラーでまとめたいファイル・フォルダを複数選択
2. 右クリック →「**選択項目を新しいフォルダにまとめる**」をクリック
3. ダイアログに新しいフォルダ名を入力して OK

## アンインストール

```powershell
.\uninstall.ps1
```

レジストリエントリとスクリプト本体を削除します。

## 動作要件

- Windows 10 / 11
- PowerShell 5.1 以上
- Windows Explorer（ファイルマネージャー）
