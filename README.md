---
title: "macript (excel-vba-as-altjs)"
created_at: "2026-12-15"
updated_at: "2026-12-15"
timezone: "Asia/Tokyo"
language: "ja"
generated_by:
  agent: "OpenAI Codex"
  model: "GPT-6"
document_basis: "記載日時点のリポジトリ実装と公式リファレンス"
external_source_policy:
  - "https://learn.microsoft.com/"
  - "https://developer.mozilla.org/"
---

# macript (excel-vba-as-altjs)

Excel VBA の一部の構文を JavaScript に変換する、開発中のトランスパイラです。UTF-8 のソースファイルを読み込み、構文解析で得た AST（ESTree 形式）から JavaScript を生成します。CLI 名は `macript`、リポジトリ・npm パッケージ名は `excel-vba-as-altjs` です。

Excel の実行環境やオブジェクトモデルは実装していません。`.xlsm` などのブックを直接読み込んだり、セルやワークシートを操作したりする機能はありません。対応範囲は [文法定義](src/grammer.peggy) と [変換処理](src/lib/util.ts) に基づきます。

## セットアップと使い方

Node.js と npm が必要です。以下のビルド・サンプル実行は Node.js `v24.18.0`、npm `12.2.3` で確認しています。依存関係は [package-lock.json](package-lock.json) に記録されています。

リポジトリのルートで実行します。

```sh
npm ci
npm run build
```

次の内容を UTF-8 の `example.bas` として保存します。

```vb
Attribute VB_Name = "Module1"
Sub Main()
  Dim i As Integer
  For i = 1 To 3
    ' カウンターを表示
    Debug.Print "count: " & i ' 行末コメントも読み飛ばします

  Next i
End Sub
```

トップレベルの `Attribute` 行と、アポストロフィ（`'`）から行末までのコメントは読み飛ばします。Excel からエクスポートした `.bas` ファイルも、UTF-8 で保存され、本文が対応構文の範囲内であれば入力できます。文字コードの自動判定・変換は行いません。

変換コマンドは次のとおりです。

```sh
node dist/index.mjs example.bas -o output.js
```

生成結果：

```js
function main() {
  let i;
  for (i = 1; i <= 3; i = i + 1) {
    console.log(String("count: ").concat(i));
  }
}
```

プロシージャ名や変数名は小文字になります。生成されるのは関数定義なので、実行するには `output.js` の末尾に `main();` を追加し、`node output.js` を実行します。

```text
count: 1
count: 2
count: 3
```

付属の [FizzBuzz サンプル](samples/fizzbuzz.bas) には、`ForFizzBuzz`（`For` 版）と `WhileFizzBuzz`（`Do While` 版）が含まれます。

```sh
node dist/index.mjs samples/fizzbuzz.bas -o fizzbuzz.js
```

生成された `fizzbuzz.js` の末尾に `forfizzbuzz();` を追加して `node fizzbuzz.js` を実行すると、1 から 30 までのうち、3 の倍数は `Fizz`、5 の倍数は `Buzz`、15 の倍数は `FizzBuzz` と表示されます。

`Do While` 版を実行する場合は、末尾の呼び出しを `whilefizzbuzz();` にすると同じ結果を表示します。サンプルではループ前に `i = 1` を設定しています。

また、[Prime サンプル](samples/Prime.bas) は `As Boolean` を含めて変換できます。

```sh
node dist/index.mjs samples/Prime.bas -o prime.js
```

生成された `prime.js` の末尾に `isprime();` を追加して `node prime.js` を実行すると、現在の `n = 57` に対して `result:false` と表示されます。ただし、サンプルの除数の範囲には `n` 自身が含まれるため、2 以上の素数も `False` と判定します。素数判定の処理には修正が必要です。

`Do While` を使う最小例は次のとおりです。条件に使う変数を明示的に初期化し、ループ内で更新します。

```vb
Sub Count()
  Dim i As Integer
  i = 1
  Do While i <= 3
    Debug.Print i
    i = i + 1
  Loop
End Sub
```

変換後は次の関数になります。生成ファイルの末尾に `count();` を追加して実行すると、`1`、`2`、`3` をそれぞれ別の行に表示します。

```js
function count() {
  let i;
  i = 1;
  while (i <= 3) {
    console.log(i);
    i = i + 1;
  }
}
```

CLI の引数・オプションは [src/index.ts](src/index.ts) で定義しています。

| 引数・オプション | 動作 |
| --- | --- |
| `<source>` | 入力ソースファイルのパス（必須） |
| `-o, --output <outFile>` | 出力先。省略時は `output.js`。既存ファイルは上書きされます |
| `--dump` | AST を JSON 形式でコンソールに表示。JavaScript の生成・ファイル出力は行いません |
| `-h, --help` | ヘルプを表示 |

```sh
npm start -- example.bas -o output.js
node dist/index.mjs example.bas --dump
```

`--dump` の表示には処理ログも含まれるため、標準出力全体が JSON になるわけではありません。読み込み・構文解析・コード生成・書き込みの失敗時には終了コード `1` で終了します。

## 現在の変換範囲

以下は実装上の変換規則です。VBA 全体との互換性や、すべての式の組み合わせで同じ動作になることを保証するものではありません。

| 入力構文 | 生成される JavaScript |
| --- | --- |
| トップレベルの `Attribute ...` 行 | 読み飛ばし（出力なし） |
| `'` によるコメント、空行 | 読み飛ばし（`For`、`Do While` の本体内も対応） |
| 引数なしの `Sub ... End Sub` | 引数なしの関数定義 |
| `Dim` / `Const` | `let` / `const`。カンマ区切りの複数宣言を解析 |
| 変数への代入 | `=` による代入 |
| `Debug.Print 式` | `console.log(式)` |
| 複数行の `If / ElseIf / Else / End If` | `if / else if / else` |
| `For ... To ... [Step ...] / Next` | `for`。省略時の増分は `1`、負の増分にも対応 |
| `Do While 条件 ... Loop` | 前判定の `while`。各反復の前に条件を評価 |
| `+`、`-`、`*`、`/`、`Mod`、`^` | `+`、`-`、`*`、`/`、`%`、`**` |
| 比較の `=`、`<>`、`<`、`<=`、`>`、`>=` | `===`、`!==`、`<`、`<=`、`>`、`>=` |
| `And`、`Or`、`Not`、`Xor` | `&&`、`||`、`!`、`^` |
| 文字列連結の `&` | `String(左辺).concat(右辺)` |
| 数値、文字列、`True` / `False`、識別子 | 対応するリテラル・識別子 |

VBA の宣言構文は [Microsoft Learn の Dim 文](https://learn.microsoft.com/en-us/office/vba/language/reference/user-interface-help/dim-statement)、ループの構文と増分の規則は [For...Next 文](https://learn.microsoft.com/en-us/office/vba/language/reference/user-interface-help/fornext-statement) を参照してください。これらの資料にある機能のすべてを本ツールが実装しているわけではありません。

[Microsoft Learn の Do...Loop 文](https://learn.microsoft.com/en-us/office/vba/language/reference/user-interface-help/doloop-statement) にある形式のうち、本ツールが対応するのは `Do While 条件 ... Loop` です。変換先の [JavaScript の while 文](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/while) は本体を実行する前に条件を評価するため、最初から条件が偽なら本体は一度も実行されません。

比較の変換先である `===` は、異なる型の値を等しいと扱いません（[MDN: 厳密等価演算子](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/Strict_equality)）。文字列連結には、引数を文字列に変換して連結する [String.prototype.concat()](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/String/concat) を利用しています。

## 制約と注意点

- キーワードは文法に記載された大文字・小文字で書く必要があります。たとえば `Sub`、`Dim`、`Debug.Print` を使用します。ただし、読み飛ばす `Attribute` は大文字・小文字を区別しません。識別子は小文字に変換されます。
- `Attribute` 行はプロシージャの外側でのみ読み飛ばします。コメントは `'` による行全体・行末コメントに対応し、生成コードには残りません。`Rem` によるコメントは未対応です。`Attribute` 行とコメントだけの行は末尾に改行を付けてください。
- 文は改行で区切ります。比較演算子、`&`、`^` などは前後に空白が必要です。例：`i <= 3`、`"count: " & i`。
- `As Integer`、`As Boolean` などの型注釈は解析後に捨てられます。型チェックや VBA の型に応じた初期値設定は行いません。たとえば `Dim result As Boolean` は `let result;` に変換され、`false` での初期化は行いません。
- `Const` には初期値を指定してください。文法は初期値なしの宣言も受け付けますが、有効な JavaScript になりません。
- `Step` の式は変換時に JavaScript の `Function` コンストラクタで評価します。VBA 内の変数に依存する増分には対応していません。ループ変数は事前に `Dim` で宣言してください。
- `And` / `Or` / `Not` / `Xor` は上表の演算子へ直接置き換えるため、VBA の論理演算やビット演算の意味を完全には再現しません。
- `Do While ... Loop` の条件に使う変数は、ループ前に明示的に初期化してください。`Do Until`、後判定の `Do ... Loop While / Until`、条件なしの `Do ... Loop`、`While ... Wend`、`Exit Do` は未対応です。
- `Function`、引数付き `Sub`、プロシージャ呼び出し、配列、`For Each`、`Exit For`、`Option Explicit`、行継続、Excel オブジェクトへのアクセスは未対応です。
- 文字列内の二重引用符のエスケープや、文字列を含む任意の式の組み合わせにも未対応のものがあります。

詳細な受理構文は [src/grammer.peggy](src/grammer.peggy) を確認してください。

## 開発

処理の流れは「ファイル読み込み → Peggy による構文解析 → ESTree 形式の AST → astring による JavaScript 生成 → ファイル出力」です。

| ファイル | 役割 |
| --- | --- |
| [src/index.ts](src/index.ts) | CLI と入出力、解析・生成の呼び出し |
| [src/grammer.peggy](src/grammer.peggy) | 入力文法と AST の組み立て |
| [src/generated/parser.js](src/generated/parser.js) | 文法から生成されたパーサー |
| [src/lib/tree_nodes.ts](src/lib/tree_nodes.ts) | AST ノードの定義 |
| [src/lib/util.ts](src/lib/util.ts) | 演算子・文字列連結・ループ増分などの変換 |
| [package.json](package.json) | 依存パッケージと開発コマンド |
| [samples/fizzbuzz.bas](samples/fizzbuzz.bas) | `For` 版と `Do While` 版の FizzBuzz |
| [samples/Prime.bas](samples/Prime.bas) | `Boolean` 型注釈を含む素数判定の入力例（判定範囲に既知の問題あり） |

文法を変更した場合は、パーサーを再生成してからビルドします。`npm run build` だけではパーサーは再生成されません。

```sh
npm run generate
npm run build
```

`npm run lint` で lint と書式を確認し、`npm run lint:fix` で書式整形と自動修正を実行できます。現時点で自動テストは未整備で、`npm test` は未実装を示すメッセージを表示して失敗します。

ライセンスは MIT です。本文は [LICENSE](LICENSE) を参照してください。
