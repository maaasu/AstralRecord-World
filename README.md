# AstralRecord World

AstralRecord 開発メンバー向けのワールド配布リポジトリです。  
ワールド本体（`.zip`）は **GitHub Releases** で配布しており、下のリンクをクリックするだけでダウンロードできます。

---

## ワールドダウンロード（最新版）

各リンクをクリックすると、最新リリースの ZIP ファイルが直接ダウンロードされます。  
過去バージョンや更新履歴は [Releases ページ](https://github.com/maaasu/AstralRecord-World/releases) を参照してください。

| 日本語名 | ワールド名 | ダウンロード |
|---|---|---|
| アルネリア始まりの島 | `arneria_island` | [arneria_island.zip](https://github.com/maaasu/AstralRecord-World/releases/latest/download/arneria_island.zip) |
| エリヴァ超大陸 | `eriva_supercontinent` | [eriva_supercontinent.zip](https://github.com/maaasu/AstralRecord-World/releases/latest/download/eriva_supercontinent.zip) |
| サーバーレコード | `server_record` | [server_record.zip](https://github.com/maaasu/AstralRecord-World/releases/latest/download/server_record.zip) |
| 星影の街ノクス | `starlit_nox` | [starlit_nox.zip](https://github.com/maaasu/AstralRecord-World/releases/latest/download/starlit_nox.zip) |
| 豊穣の大地ヴェルディア | `verdia` | [verdia.zip](https://github.com/maaasu/AstralRecord-World/releases/latest/download/verdia.zip) |

### 導入手順

1. 上の表から必要なワールドの `.zip` をダウンロードします。
2. ZIP を解凍すると `<ワールド名>` フォルダが展開されます。
3. 展開したフォルダをサーバーのワールド配置先、またはローカル Minecraft の `saves` フォルダにコピーして使用します。

---

## 管理者向け：ワールドの更新・追加手順

このリポジトリは **Releases 配布専用** です。容量肥大化を防ぐため、`worlds/` と `dist/` は `.gitignore` で除外しており、Git には直接コミットしません。

### 1. 配布用 ZIP を自動生成する

`worlds/` 配下のワールドフォルダを更新・追加したあと、リポジトリルートでスクリプトを実行します。

```powershell
# 全ワールドの ZIP を dist/ に生成
.\scripts\build-zips.ps1

# 特定のワールドだけ再生成する場合
.\scripts\build-zips.ps1 -Worlds arneria_island,verdia
```

- `dist/<ワールド名>.zip` が自動で作成されます。
- `session.lock`、`xaeromap.txt`、`baritone/` などの不要ファイルは自動で除外されます。

### 2. GitHub Releases で公開する

#### ブラウザから公開する場合（簡単）

1. GitHub の [Releases → Draft a new release](https://github.com/maaasu/AstralRecord-World/releases/new) を開きます。
2. **Choose a tag** に新しいバージョンタグを入力して作成します（例: `v2026.12.11`）。
3. **Release title**（例: `Worlds v2026.12.11`）と更新内容を入力します。
4. 説明欄の**さらに下**にある **Attach binaries by dropping them here or selecting them.** 欄に、`dist/` 内の全 `.zip` ファイルをドラッグ＆ドロップします（※説明欄にドロップすると 25 MB 制限エラーになるため注意）。
   - **重要**: `releases/latest/download/...` のリンクは最新リリースの全アセットを参照するため、**更新していないワールドの ZIP も含めて最新リリースにすべて添付**してください。
5. **Set as the latest release** にチェックが入っていることを確認し、**Publish release** をクリックします。

#### `gh` CLI を使ってコマンド 1 つで公開する場合（任意）

GitHub CLI（`gh`）を導入・ログイン済みの場合は以下で公開できます。

```powershell
gh release create v2026.12.11 .\dist\*.zip --title "Worlds v2026.12.11" --notes "ワールド更新" --latest
```

### 3. 新しいワールドを追加する場合

1. `worlds/<新ワールド名>/` にワールドフォルダを配置します。
2. `.\scripts\build-zips.ps1` を実行して `dist/<新ワールド名>.zip` を生成します。
3. この `README.md` のダウンロード表に 1 行追加してコミット & `git push` します。
   ```markdown
   | <日本語名> | `<新ワールド名>` | [<新ワールド名>.zip](https://github.com/maaasu/AstralRecord-World/releases/latest/download/<新ワールド名>.zip) |
   ```
4. 上記「2. GitHub Releases で公開する」の手順で、新ワールドを含めた `dist/*.zip` をリリース公開します。
