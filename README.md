# kedama-sites（GitHubミラー）

Museスペースのうち、公開（共有）されている静的ページの控え（ミラー）を置くリポジトリ。

## 目的
- 公向けのページを「普通のサイト」としても持つこと。
- 本当の目的は保険：Metaのサービスが終了してスペースが消えても、内容（文章・画像・図解の実ファイル）がMetaの外に残るようにする。

## 運用
- 正本はMuseスペース側。こちらは写し。
- 対象スペースを更新したら、その作業の中で `scripts/sync-space.sh <slug>` を実行し、同じ更新をここへ反映する（commit／pushまで終える）。
- ミラー側には画像・図解の実ファイルも実物として置く。Muse側へのリンク参照で済ませない。

## 対象（静的・共有済みのみ）
- kedamashang-dian（毛玉人間研究所）… 第1号、同期済み
- kedama（公的けだま）、wai-zhu-kurasu（放課後AIクラブ）、ya-sitenaihato（押してないハート）、kedamanorinkuji（けだまとめ）、xing-banku（型バンク）、kedamanoshi-bai-noxing（失敗の型）、zipiemon（じぴえもん専用）、chess-with-mephisto（チェス）… 順次追加

データを保存する仕組みのあるスペース（日記・メモ・理想部屋・画像置き場・しおり等）は、静的サイトへは写せないため対象外。
