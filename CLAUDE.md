# CLAUDE.md — SkillPageKeisukeHirata

## プロジェクト概要

平田圭佑の職務経歴書ページ。静的HTMLサイト。
フレームワーク・ビルドツールなし。外部ライブラリなし。

---

## ファイル構成

```
SkillPageKeisukeHirata/
├── index.html          # 骨格HTML（コンテンツはJSで動的挿入）
├── styles.css          # 全スタイル定義
├── main.js             # JSONフェッチ＋DOM描画ロジック
├── data/
│   ├── summary.json    # 経歴要約カード（3件）
│   ├── skills.json     # スキル・技術スタック一覧
│   ├── career.json     # 職務経歴テーブル行（9件）
│   └── works.json      # 代表制作事例（6件）
├── start-server.ps1    # ローカルサーバー起動スクリプト（PowerShell）
└── サーバー起動.bat     # start-server.ps1 のランチャー（ダブルクリック起動用）
```

---

## アーキテクチャ

### データフロー
```
index.html が読み込まれる
  → main.js が DOMContentLoaded で起動
  → Promise.all で 4つのJSONを並列フェッチ
  → 各 render* 関数がDOM要素に innerHTML で挿入
```

### JSON → DOM のマッピング

| JSONファイル       | 挿入先ID          | render関数        |
|--------------------|-------------------|-------------------|
| data/summary.json  | `#summary-grid`   | `renderSummary`   |
| data/skills.json   | `#skills-row`     | `renderSkills`    |
| data/career.json   | `#career-tbody`   | `renderCareer`    |
| data/works.json    | `#works-grid`     | `renderWorks`     |

### index.html の静的部分（JSで変えない箇所）
- `<header>` ブロック（氏名・メタ情報）
- `.highlight-box`（Full-Stack Builder PR文）
- テーブルの `<thead>`
- `<footer>`

---

## JSONスキーマ

### data/summary.json
```json
[{ "years": "string", "title": "string", "description": "string" }]
```

### data/skills.json
```json
[{ "label": "string", "ai": boolean }]
```
- `ai: true` → `.pill.ai` クラス（青いハイライト）

### data/career.json
```json
[{
  "period": "string",
  "title": "string",
  "badge": "string",
  "badgeAi": boolean,
  "tasks": ["string"],
  "tech": ["string"]
}]
```
- `badgeAi: true` → `.badge.ai-badge` クラス（青バッジ）
- `tech` は配列で渡し、JS側で `<br>` 結合して表示

### data/works.json
```json
[{ "category": "string", "title": "string", "description": "string" }]
```

---

## CSSクラス設計

| クラス             | 用途                               |
|--------------------|------------------------------------|
| `.sheet`           | メインカード（max-width: 900px）   |
| `.sec-title`       | セクション見出し＋サブラベル       |
| `.summary-grid`    | 経歴要約 3カラムグリッド           |
| `.skills-row`      | スキルpill の flexbox行            |
| `.pill` / `.pill.ai` | スキルタグ（通常 / AI強調）      |
| `.works-grid`      | 制作事例 2カラムグリッド           |
| `.badge` / `.badge.ai-badge` | 職歴バッジ（通常 / AI） |

CSSカスタムプロパティ（`--primary`, `--accent` 等）は `:root` で一元管理。
色変更は `:root` の変数のみ修正すること。

---

## ローカル確認

`fetch()` を使うため **file://では動作しない**。必ずローカルサーバーを経由する。

```
サーバー起動.bat をダブルクリック
→ http://localhost:8080 が自動で開く
```

サーバーの優先順位（start-server.ps1 内）:
1. Python (`python` / `py` / `python3`)
2. Node.js (`npx serve`)
3. PowerShell 純製 HttpListener（フォールバック）

ポートを変えたい場合:
```powershell
.\start-server.ps1 -Port 3000
```

---

## 注意事項

- **PowerShellスクリプトに日本語文字列を書かない。**
  Windows PowerShell 5.x はBOMなしUTF-8の日本語を誤読してパースエラーになる。
  コメント・Write-Host はすべて英語で記述する。

- **HTMLファイルへの日本語記述は問題なし。**
  HTML/CSS/JSON/JS は UTF-8（BOMなし）で保存。

- **コンテンツ更新は必ず対応するJSONのみ編集する。**
  index.html のコンテンツ部分（summary-grid, skills-row, career-tbody, works-grid）は
  JSが上書きするため、HTML側を直接編集しても反映されない。

- **印刷/PDF出力は `@media print` スタイルで対応済み。**
  `.toolbar`（PDF出力ボタン）は印刷時に非表示になる。
