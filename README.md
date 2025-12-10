# Tomcat 7 to Tomcat 9 DBCP Migration Verification

このリポジトリは、Tomcat 7 (DBCP 1.x) から Tomcat 9 (DBCP 2.x) へ移行する際の、データベース接続プール (DBCP) 設定の変更点を確認・検証するための環境です。

特に、`maxActive` から `maxTotal` への変更や、`maxWait` から `maxWaitMillis` への変更など、パラメータ名の違いによる影響をテストすることを目的としています。

## 概要

Tomcat 9 では、デフォルトの接続プール実装が Commons DBCP 2 に更新されています。これにより、`context.xml` などで定義する `Resource` の属性名がいくつか変更されています。古い属性名のまま移行すると、設定が無視され、デフォルト値（例えば `maxTotal` のデフォルトは 8）が適用されてしまい、本番環境で予期せぬ接続枯渇エラーが発生する可能性があります。

この環境では、Tomcat 9 上で DBCP 2 の設定を行い、Python スクリプトを用いて並行アクセス負荷をかけることで、接続プールの挙動を確認できます。

## 前提条件

*   Docker
*   Docker Compose

## 構成

*   **Tomcat**: Tomcat 9.0 (JDK 11)
*   **Database**: PostgreSQL 16
*   **Tester**: Python 3.11 (負荷テスト用)

## 使い方

### 1. 環境の起動

```bash
docker-compose up --build
```

Tomcat が起動し、`http://localhost:8080` でアクセス可能になります。

### 2. ブラウザでの確認

ブラウザで `http://localhost:8080` にアクセスしてください。
ページには以下の情報が表示されます：

*   DataSource のクラス名
*   設定されている `maxTotal` (最大接続数)
*   設定されている `maxWaitMillis` (最大待機時間)
*   現在のアクティブな接続数
*   DB接続テストの結果

### 3. 負荷テストの実行

並行リクエストを送信して、接続プールが正しく機能しているか（設定した `maxTotal` まで接続が作られるか、あるいは設定ミスでデフォルト値により詰まるか）をテストします。

**別ターミナルを開いて実行してください:**

```bash
# コンテナ内の Python 環境を使用してテストを実行
docker-compose run tester python test_concurrency.py
```

または、ローカルに Python 3 があれば直接実行も可能です：

```bash
python3 test_concurrency.py
```

このスクリプトは、デフォルトで 30 の並行リクエストを `http://localhost:8080/?sleep=2000` に送信します。各リクエストはサーバー側で 2秒間スリープするため、接続を占有します。

## 設定の確認ポイント

`webapps/ROOT/META-INF/context.xml` ファイルを確認してください。

```xml
<Resource name="jdbc/TestDB"
          ...
          maxTotal="100"
          maxIdle="30"
          maxWaitMillis="10000"
          ... />
```

*   **Tomcat 9 (DBCP 2)**: `maxTotal`, `maxWaitMillis` を使用します。
*   **Tomcat 7 (DBCP 1.x)**: `maxActive`, `maxWait` を使用していました。

もし `context.xml` を書き換えて `maxActive="100"` のように古い設定に戻して再起動すると、Tomcat 9 はこれを無視し、デフォルトの `maxTotal` (8) が適用されます。その状態で `test_concurrency.py` (並行数30) を実行すると、多くのリクエストがタイムアウトまたはエラーになることが確認できます。

## ファイル構成

*   `compose.yml`: Docker Compose 設定ファイル。
*   `Dockerfile`: Tomcat イメージのビルド設定（PostgreSQL ドライバの追加）。
*   `webapps/ROOT/`: テスト用 Web アプリケーション。
    *   `index.jsp`: DB接続を行い、プール情報を表示する JSP。
    *   `META-INF/context.xml`: DB接続プールの設定。
*   `postgres/`: DB 初期化スクリプト。
*   `test_concurrency.py`: 並行負荷テスト用 Python スクリプト。
