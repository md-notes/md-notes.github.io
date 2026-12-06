# デュエル展開・勝率ノート

マスターデュエルの展開ルート、デッキ、対戦結果を記録して、勝率をまとめるサイトです。
Googleアカウントでログインして使います。記録は本人しか見られません。

## 中身

| ファイル | 役割 |
|---|---|
| `index.html` | サイト本体 |
| `cards.json` | カード辞書（ニューロン画像からカード名を読むためのデータ） |
| `firebase-config.js` | Firebase の設定値 |
| `firestore.rules` | 記録を本人しか読めないようにするルール（Firebase に貼り付けて使う） |
| `.github/workflows/site.yml` | サイトの公開と、毎週月曜 9:00 のカード辞書の自動更新 |
| `dict-tools/` | カード辞書を作るスクリプト（自動更新で使う） |

---

## はじめの設定

### 1. Firebase（ログインと記録の保存先）

1. https://console.firebase.google.com/ を開き、Googleアカウントでログインする。
2. 「プロジェクトを作成」→ 名前は自由（例：`duel-notes`）。Googleアナリティクスはオフで構いません。
3. 左のメニュー「構築」→「Authentication」→「始める」
   - 「ログイン方法」で **Google** を選んで「有効にする」→ サポート用メールを選んで保存。
4. 左のメニュー「構築」→「Firestore Database」→「データベースの作成」
   - ロケーションは `asia-northeast1（東京）`。
   - 「本番環境モードで開始」を選ぶ。
   - できたら「ルール」タブを開き、中身を全部消して `firestore.rules` の中身を貼り付け、「公開」。
5. 歯車アイコン「プロジェクトの設定」→ 下の「マイアプリ」で `</>`（ウェブ）を押す
   - アプリ名は自由。「Firebase Hosting」にはチェックしない。
   - 表示された `firebaseConfig = { apiKey: ..., ... }` の値を `firebase-config.js` に書き写す。
     （これらは公開して問題ない値です。記録はルールで守られています。）

### 2. GitHub（サイトの置き場所）

1. https://github.com/ でアカウントを作る。
2. 右上の「＋」→「New repository」
   - 名前は自由（例：`duel-notes`）。**Public** を選ぶ（無料で公開するため）。
3. 作ったリポジトリで「uploading an existing file」を押し、このフォルダの中身（`index.html`, `cards.json`, `firebase-config.js`, `firestore.rules`, `README.md`, `.gitignore`, `dict-tools` フォルダ）をドラッグして「Commit changes」。
4. `.github` フォルダはドラッグで入らないことがあるので、別に作ります：
   「Add file」→「Create new file」→ 名前の欄に `.github/workflows/site.yml` と入力 → `site.yml` の中身を貼り付け →「Commit changes」。
5. 「Settings」→ 左の「Pages」→「Source」を **GitHub Actions** にする。
6. 「Actions」タブで `site` が緑のチェックになれば公開完了。
   サイトのアドレスは `https://<GitHubのユーザー名>.github.io/<リポジトリ名>/` です。

### 3. Firebase にサイトのアドレスを登録

Firebase の「Authentication」→「設定」→「承認済みドメイン」→「ドメインの追加」で
`<GitHubのユーザー名>.github.io` を追加します。これをしないとログインできません。

---

## Claude版から記録を移す

1. Claude版のノートを開き、いちばん下の「記録をコピー（別のサイトへ移すとき）」→「記録をコピー」。
2. 新しいサイトでログインし、いちばん下の「記録のバックアップ・読み込み」の欄に貼り付けて「貼り付けた記録を読み込む」。

同じ記録を2回読み込んでも増えません。

## カード辞書の更新

毎週月曜 9:00 に GitHub が自動で新しいカードを調べ、増えていれば `cards.json` を更新して公開し直します。
すぐ更新したいときは「Actions」→「site」→「Run workflow」。

## 無料枠について

Firebase の無料枠（Spark プラン）は、1日あたり読み取り 5万回・書き込み 2万回まで、保存 1GB までです。
個人や仲間内で使う分には、まず超えません。超えるとその日は保存できなくなるだけで、勝手に料金はかかりません。
