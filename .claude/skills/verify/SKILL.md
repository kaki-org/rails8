---
name: verify
description: rails8 でコードを変えたあと、RuboCop・RSpec・Brakeman で自分の変更を確かめて結果を報告する。コードを編集したとき、コミットやPRの前、「確認して」「テストして」と頼まれたときに使う。
argument-hint: "[full]"
allowed-tools: Bash(git status *) Bash(git diff *) Bash(bundle exec rubocop *) Bash(bundle exec rspec) Bash(bundle exec rspec *) Bash(bundle exec brakeman) Bash(bundle exec brakeman *)
---

# verify

変更した範囲の速いチェックから始め、通ったら全体チェックに進む。実行していないチェックを「通った」と書かない。

## いまの変更

!`git status --short`

引数: $ARGUMENTS（`full` なら速いチェックを飛ばして全体チェックだけ行う）

## 0. 変更範囲をつかむ

- `git diff --name-only` と `git diff --name-only --cached` で未コミットの変更を、ブランチ上なら `git diff --name-only main...HEAD` も見る
- `git status --short` の `??` 行（`git add` 前の新しいファイル）も変更に含める
- 変更が無ければ「確かめる変更がありません」と報告して終わる。ただし引数が `full` のときは、変更が無くても 3. の全体チェックを行う

## 1. 前提を確かめる

RSpec は MySQL と OpenSearch に実際に接続する（Searchkick のスタブは無い）。先に両方へ届くか見る。

- MySQL: `RAILS_ENV=test bundle exec rails runner 'ActiveRecord::Base.connection.execute("SELECT 1"); puts :ok'`
- OpenSearch: `curl -fsS "${OPENSEARCH_URL:-${ELASTIC_SEARCH_URL:-http://localhost:9200}}/_cat/health?h=status"`（アプリの `config/initializers/searchkick.rb` と同じ優先順）
- どちらかに届かないときは、接続先（`MYSQL_HOST` / `MYSQL_PORT` / `OPENSEARCH_URL` / `ELASTIC_SEARCH_URL`）と docker-compose・direnv の状態を報告に書き、RSpec は「未実行」とする。RuboCop は DB なしで回せるので続ける
- `ActiveRecord::PendingMigrationError` が出たら `RAILS_ENV=test bin/rails db:migrate` を一度だけ実行してよい（test DB のみ）

## 2. 速いチェック（変更したファイルだけ）

1. RuboCop: 変更した `.rb` だけを `bundle exec rubocop --force-exclusion <ファイル>` で見る
   - 自分が変えたファイルに限り `-a`（安全な自動修正）を使ってよい。`-A` は使わない
2. RSpec: 変更に対応する spec だけを回す
   - `app/models/foo.rb` → `spec/models/foo_spec.rb`
   - `app/controllers/foos_controller.rb` → `spec/requests/foos_spec.rb`
   - `app/views/<dir>/` → `spec/views/<dir>/` と `spec/requests/<dir>_spec.rb`
   - spec ファイル自体を変えたらそのファイル
   - 対応が見つからないときは、変更したクラス名で `spec/` を検索し、当たった spec を回す。それでも無ければ全体チェックへ進む

## 3. 全体チェック

次のどれかに当てはまるときに行う。

- 引数が `full`
- 速いチェックが通り、作業を「終わった」と報告する前（コミット・PR の前を含む）
- `Gemfile` / `Gemfile.lock` / `config/` / `db/` / `spec/support/` / `spec/factories/` / `spec/rails_helper.rb` / `spec/spec_helper.rb` を変えた

実行するもの（CI の `.github/workflows/ruby.yml` と同じ順）:

1. `bundle exec rubocop`（CI では走らないので、ここで必ず回す）
2. `bundle exec brakeman`
3. `bundle exec rspec`
4. `app/javascript/`・`app/assets/`・`config/webpack/`・`package.json`・`pnpm-lock.yaml` を変えたときだけ `bundle exec rails assets:precompile`。終わったら `git status` で、生成物がコミット対象に入っていないか確かめる

## 失敗したとき

- 自分の変更が原因なら直して、そのチェックからやり直す。同じ失敗に3回直して通らなければ止めて報告する
- テストを消す・skip/pending にする・期待値を実装に合わせて書き換える、`.rubocop_todo.yml` の追記や `rubocop:disable` で黙らせる、はしない
- `app/controllers/CLAUDE.md`・`app/models/CLAUDE.md`・`app/javascript/CLAUDE.md` に書かれた「意図的な設計」は直さない
- 接続エラー（MySQL・OpenSearch・libvips など）は環境の問題として扱い、コードを直さず報告する
- 自分の変更と関係ない既存の失敗は直さず、どの spec がどう落ちたかを報告に書く
- `test/` 配下（minitest）は使わない。CI で回っておらず、system test は selenium 指定だが Gemfile に selenium-webdriver が無い

## 報告のしかた

最初の1行で結論を書く（「すべて通りました」「RSpec が 2 件落ちています」「DB に届かず RSpec は未実行です」など）。続けて次の表を出す。

| チェック | コマンド | 結果 |
|---|---|---|
| RuboCop | 実際に打ったコマンド | 通過 / N 件 / 未実行（理由） |
| RSpec | 〃 | N examples, N failures / 未実行（理由） |
| Brakeman | 〃 | 警告 N 件 / 未実行（理由） |

そのあとに、直したこと（ファイルと内容を1行ずつ）と、残っている問題を書く。
