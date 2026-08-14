# Alcove 設計レビュー（2026-08-14）

対象: Swift 31ファイル / 約4,400行（`add-tutorial` ブランチ時点）

---

## 🔴 最優先（動作不良・収益に直結）

### 1. 課金ゲートがViewに散在し、実際に穴がある ✅（2026-08-14 対応済み）
- [x] **大カルーセルとリストにカテゴリロックが無い** — `HomeCarouselView` にロックオーバーレイ、`HomeListView` はメニューで選択不可＋選択中がロックされたら「All」へ戻すよう修正
- [x] **`maxCategoryCount = 7` が重複定義** — `Entitlements.freeCategoryLimit` に一元化
- [x] **`freeDesignStyles: Set<Int>`** の二重管理 — `CardDesign.isFree` に移動
- [x] **`index >= 7` が配列順依存** — `Entitlements.lockedCategoryIDs(in:)` が常に `createdAt` 昇順で判定するよう変更（ID集合ベース）
- [x] **対応方針**: `Entitlements` 型（[Entitlements.swift](Alcove/Model/Entitlements.swift)）に集約。Viewは `subscriptionVM.entitlements` に問い合わせるだけ

### 2. `hashValue` フォールバックで起動のたびにカードデザインが変わる
- [ ] [BookCardView.swift:52-55](Alcove/View/CardSample/BookCardView.swift#L52-L55) の `abs(title.hashValue) % count`
- [ ] Swift の `String.hashValue` はプロセス起動ごとにシードが変わるため不安定
- [ ] 廃止済み `designStyle` 0〜4 を持つ既存ユーザーのカードが、起動のたびに別デザインで表示される
- [ ] **対応方針**: 起動時マイグレーションで 0〜4 を実値に書き換えて確定させる（安定ハッシュへの置換より確実）

---

## 🟠 高（壊れやすい設計・テスト不能）

### 3. `CardDesign` の Int マッピングが脆い
- [ ] `rawValue - 8` / `- 14` / `- 19` / `- 24` のオフセット算術 — [BookCardView.swift:104-134](Alcove/View/CardSample/BookCardView.swift#L104-L134)
- [ ] `designStyle` は SwiftData に永続化される値なので、範囲を1つずらすと既存データが全部別デザインになる
- [ ] **対応方針**: 各 case が自分のスタイルを直接返す `switch` に変更。enum 冒頭に「rawValue は永続化契約、変更・再利用禁止」を明記

### 4. `BookmarkViewModel` の責務過多
[BookmarkViewModel.swift](Alcove/ViewModel/BookmarkViewModel.swift) が 永続化 + フォーム入力状態 + HTTP + HTMLスクレイピング + X API + ブラー焼成キック を兼務。

- [ ] **フォーム状態がVM共有** — `inputURL` / `inputTitle` / `selectedCategory` を Add と Edit が同じ変数で触る。[HomeView.swift:97](Alcove/View/Home/HomeView.swift#L97) が外から書き、[EditBookmarkView.swift:22](Alcove/View/Form/EditBookmarkView.swift#L22) が `onAppear` で上書き。`resetInput()` の呼び忘れで前回入力が漏れる → `struct BookmarkDraft` に切り出す
- [ ] **メタデータ取得タスクがキャンセル不能** — [BookmarkViewModel.swift:163](Alcove/ViewModel/BookmarkViewModel.swift#L163) の `Task {}` が保持されず、連打すると古いレスポンスが後着で上書きする。`isFetchingMetadata` も最後のタスクが勝手に false にする
- [ ] **OGP抽出が正規表現4パターン** — [BookmarkViewModel.swift:286-291](Alcove/ViewModel/BookmarkViewModel.swift#L286-L291)。属性順・改行・余分な属性で全滅する
- [ ] **User-Agent の詐称** — `facebookexternalhit/1.1` を名乗っている [BookmarkViewModel.swift:267](Alcove/ViewModel/BookmarkViewModel.swift#L267)。相手サイト規約的にグレー、審査リスクも非ゼロ
- [ ] **非公式第三者API依存** — `api.fxtwitter.com`。停止すると X 投稿の取り込みが無言で失敗する（`print` のみ）
- [ ] **対応方針**: `MetadataService`（protocol化）と `BookmarkStore` に分離。現状は単体テストが一切書けない

### 5. SwiftData の使い方
- [ ] **手動fetch + 配列キャッシュ** — 全ミューテーション末尾で `fetchBookmarks()` を呼ぶ設計。1箇所忘れるとUIが古いままになる → `@Query` かリポジトリ層へ
- [ ] **`try? modelContext.save()` が7箇所** — 保存失敗が完全に握り潰される。エラーをUIに出す経路が全体で皆無
- [ ] **`id: UUID` に `@Attribute(.unique)` が無い** — [BookmarkItem.swift:6](Alcove/Model/BookmarkItem.swift#L6)。この id は [BlurImageCache](Alcove/View/CardSample/BlurImageCache.swift#L15) がキャッシュファイル名に使う実質的な主キー

---

## 🟡 中（重複・一貫性）

### 6. グルーピングロジックの3重実装
- [ ] `BookmarkGroup` [HomeCarouselView.swift:175-187](Alcove/View/Home/HomeCarouselView.swift#L175-L187) と `BookmarkGroupSmall` [HomeCarouselViewSmall.swift:177-190](Alcove/View/Home/HomeCarouselViewSmall.swift#L177-L190) が `isLocked` 以外完全に同一
- [ ] 同じ分類ループが両カルーセル + [HomeListView.swift:11-19](Alcove/View/Home/HomeListView.swift#L11-L19) のフィルタで3度書かれている
- [ ] 大カルーセルは computed property（再描画のたびに全件走査）、Small は `@State` キャッシュ、と方針も不統一
- [ ] **対応方針**: `BookmarkGroup` 1つに統一し、グルーピングを純粋関数として切り出す（テスト可能になる）

### 7. 状態管理パラダイムが二重
- [ ] `BookmarkViewModel` は `@Observable`、`SubscriptionViewModel` は `ObservableObject` + シングルトン
- [ ] **シングルトンを `@StateObject` で受けているのは誤り**（Viewが生成・所有する意味になる）— [BookmarkFormView:5](Alcove/View/Form/BookmarkFormView.swift#L5) / [SettingsView:6](Alcove/View/Settings/SettingsView.swift#L6) / [CategoryManagementView:7](Alcove/View/Category/CategoryManagementView.swift#L7) / [HomeCarouselViewSmall:6](Alcove/View/Home/HomeCarouselViewSmall.swift#L6)
- [ ] シングルトン固定のため、購入済み状態の Preview・テストが作れない
- [ ] **対応方針**: `@Observable` に統一し `.environment()` 注入へ

### 8. 表示モード設定の真実の源が分散
- [ ] 3つの Bool を個別に `@AppStorage` 保存し、[HomeView:32-34](Alcove/View/Home/HomeView.swift#L32-L34) と [SettingsView:7-9](Alcove/View/Settings/SettingsView.swift#L7-L9) がそれぞれ3つずつ宣言
- [ ] `switch mode` の分岐も両方に重複。case を1つ足すと5〜6箇所の修正が必要
- [ ] **対応方針**: `Set<DisplayMode>` を単一キーで保存する設定ストア1つに

### 9. アセット・バンドルサイズの無駄（合計30MB以上）
- [ ] **imageset の 1x/2x/3x が完全同一ファイル**（md5一致を確認）— 26 imageset すべてで発生、Assets 15MB のうち約10MBが純粋な重複。1x欄のみ（または単一スケール）にする
- [ ] **チュートリアル動画が二重にバンドルされ、しかもどちらもコード未参照** — [project.pbxproj:41-42](Alcove.xcodeproj/project.pbxproj#L41-L42) で `TutorialMovie_480.mov`(6.6MB) と `TutorialMovie.mov`(21MB) の両方が Resources に入っているが、コードが参照するのは `TutorialMovie.mp4` のみ（→ 項目11。mp4 はバンドルされていない）
- [ ] **`.gitignore` が無い** — `.DS_Store` が実際にリポジトリ直下にある。`xcuserdata/` 等も入り込む

### 10. ローカライズが破綻している
- [ ] `Localizable.xcstrings` の `sourceLanguage` は `en` だが、[TutorialView](Alcove/View/Tutorial/TutorialView.swift#L13-L34) と `PaywallView` のキーが日本語（`"Anthologyへようこそ"`, `"始める"`, `"7日間無料で始める"`, `"3つのサムネイルデザイン"`）
- [ ] 他のViewは英語キー（`"Add URL"`, `"All"`）で不統一
- [ ] **英語環境ではチュートリアルとPaywallだけ日本語が表示される** — 最初に見られる画面なので影響大
- [ ] **対応方針**: キーを英語に統一し、ja 翻訳をカタログに入れる

---

## ⚪ 低（整理・衛生）

- [ ] **`View/CardSample/` に本番コードが入っている** — `BookCardView` / `CachedAsyncImage` / `BlurImageCache` はサンプルではなく中核。`View/Card/` と `Service/` に移す
- [ ] **プロダクト名の混在** — プロジェクト名 `Alcove` / UI表記 `Anthology` / エンタイトルメントID `"Anthology Pro"`
- [ ] **本番コードの print デバッグ** — [SubscriptionViewModel.swift:105-107](Alcove/ViewModel/SubscriptionViewModel.swift#L105-L107) がエンタイトルメント全体をコンソールにダンプ → `OSLog` + `#if DEBUG`
- [ ] **`TODO: Replace with your actual...` コメントの残存** — [AlcoveApp.swift:7](Alcove/AlcoveApp.swift#L7) / [SubscriptionViewModel.swift:20](Alcove/ViewModel/SubscriptionViewModel.swift#L20)。実キーは入っているのでコメントのみ削除（RevenueCat の Apple 公開鍵自体はクライアント埋め込み前提なので問題なし）
- [ ] **`hasAgreedToTerms` が2つの意味を兼ねる** — [AlcoveApp.swift:29](Alcove/AlcoveApp.swift#L29) が「規約同意」と「チュートリアル完了」を1つの Bool で表しており、チュートリアルだけ再表示できない
- [ ] **テストが雛形のまま** — `AlcoveTests` は17行のテンプレート。項目4・6を型として切り出せば、グルーピング / ゲート判定 / OGP抽出は純粋関数としてすぐテストできる

---

## 追記: 2次レビューで見つかった問題（2026-08-14）

### 11. 🔴 チュートリアル動画が一切再生されない（ファイル名不一致）
- [ ] [TutorialView.swift:320](Alcove/View/Tutorial/TutorialView.swift#L320) は `Bundle.main.url(forResource: "TutorialMovie", withExtension: "mp4")` をロードするが、Resources にバンドルされているのは `TutorialMovie_480.mov` と `TutorialMovie.mov` の2つだけ（[project.pbxproj:41-42](Alcove.xcodeproj/project.pbxproj#L41-L42)）
- [ ] `guard ... else { return }` で無言で失敗するため、**チュートリアル1ページ目の動画エリアは灰色のまま何も表示されない**。初回起動の最初の画面なので影響大
- [ ] **対応方針**: バンドルするファイルを1つに決めて（サイズ的には mp4 か 480.mov）、コードの参照と一致させる。残り2ファイルは Resources とリポジトリから削除（項目9と同時に解決）

### 12. 🟠 通信エラーで課金状態が「未課金」に巻き戻る
- [ ] [SubscriptionViewModel.swift:49-57](Alcove/ViewModel/SubscriptionViewModel.swift#L49-L57) の `refreshStatus()` は `catch` で `isPremium = false` / `currentPlan = nil` に**リセット**する。一時的なネットワークエラーで課金済みユーザーのロックが復活する
- [ ] `refreshStatus()` はアプリ起動時・設定画面表示のたびに呼ばれるため、発生機会は多い
- [ ] 更新系は起動時と画面表示時の手動リフレッシュのみで、RevenueCat の `customerInfoStream`（自動更新）を使っていない。別端末での購入・期限切れ・返金が反映されるタイミングが不定
- [ ] **対応方針**: エラー時は最後に取得できた状態を保持（何もしない）。`customerInfoStream` を購読して更新を一本化する

### 13. 🟠 「+」ボタン経由でロック中カテゴリにそのまま保存できる（項目1の追加の穴）
- [ ] [HomeView.swift:96-98](Alcove/View/Home/HomeView.swift#L96-L98) が現在表示中のカテゴリを `viewModel.selectedCategory` に無条件でプリセットする。大カルーセル/リストはロック無し（項目1）なので、無料ユーザーが8個目以降のカテゴリを表示中に「+」を押すと、ロック対象カテゴリが選択済みの状態でフォームが開く
- [ ] [BookmarkFormView.swift:130-144](Alcove/View/Form/BookmarkFormView.swift#L130-L144) はメニュー項目を `disabled` にするだけで、**既に選択済みの値は検証しない**。[BookmarkViewModel.addBookmark()](Alcove/ViewModel/BookmarkViewModel.swift#L39-L47) も保存時に検証しない
- [ ] **対応方針**: 項目1の `Entitlements` 集約と同じ。ゲート判定を保存時（ViewModel/Store 層）でも行う

### 14. 🟡 チュートリアルの `try!` がローカライズ文字列に依存
- [ ] [TutorialView.swift:225-227](Alcove/View/Tutorial/TutorialView.swift#L225-L227) — `try! AttributedString(markdown: String(localized: ...))`。翻訳を追加・修正した際に Markdown が壊れていると**初回起動画面でクラッシュ**する
- [ ] クラッシュ有無が翻訳データ次第という構造が問題。`try?` + フォールバック表示にする

### 15. 🟡 TutorialView に死にコード約320行 + Timer駆動アニメーション
- [ ] `GradientCardCarousel`（[TutorialView.swift:338-409](Alcove/View/Tutorial/TutorialView.swift#L338-L409)）と `ExtrudedIconView`（[TutorialView.swift:611-725](Alcove/View/Tutorial/TutorialView.swift#L611-L725)）は**どこからも使われていない**。`import SceneKit` も死にコード専用 → 削除
- [ ] 使用中の `ProCardShowcase` は [Timer 1/60秒](Alcove/View/Tutorial/TutorialView.swift#L471-L480) で `@State` を毎フレーム更新し、ビュー階層全体を60fpsで再構築している。`TimelineView` か `.linear.repeatForever` アニメーション（`CardCollageView` は既にこの方式）へ

### 16. 🟡 Paywall の表示内容がコード側にハードコード
- [ ] **「Save 20%」バッジが固定文字列** — [PaywallView.swift:63](Alcove/View/Subscription/PaywallView.swift#L63)。実際の割引率は RevenueCat ダッシュボードの価格設定次第で、価格変更するとバッジが嘘になる（審査・信頼リスク）→ 月額×12 と年額から計算する
- [ ] **「7日間無料で始める」も固定** — [PaywallView.swift:99](Alcove/View/Subscription/PaywallView.swift#L99)。トライアル条件は `package.storeProduct.introductoryDiscount` から取得でき、オファー変更時にズレる
- [ ] **日本語ヘッダーに Kannada（カンナダ文字）フォントを指定** — [PaywallView.swift:12](Alcove/View/Subscription/PaywallView.swift#L12) の `"NotoSansKannada-Bold"`。日本語グリフを含まないためフォールバック描画になり、指定の意味がない（意図したフォントがあるなら差し替え）

### 17. 🟡 シートをスワイプで閉じると `resetInput()` が走らない
- [ ] Add/Edit シートの `onCancel` はキャンセルボタン経由でのみ呼ばれる。**下スワイプで閉じると共有フォーム状態が残留**し、次に「+」を押すと前回の入力途中の URL・タイトルが表示される
- [ ] 項目4(a) の「フォーム状態がVM共有」の具体的な発現例。`BookmarkDraft` 切り出しで同時に解決するが、暫定なら `.onDisappear` か `interactiveDismissDisabled` で対処
- [ ] 該当: [AddBookmarkView.swift:15-18](Alcove/View/Form/AddBookmarkView.swift#L15-L18) / シート提示側 [HomeView.swift:108-110](Alcove/View/Home/HomeView.swift#L108-L110)

### 18. ⚪ 画像キャッシュまわりの細部
- [ ] **View の init で同期ディスクI/O** — [OGImageCards.swift:20-21](Alcove/View/CardSample/OGImageCards.swift#L20-L21) が `BlurImageCache.loadCached`（`UIImage(contentsOfFile:)`）をカード生成のたびにメインスレッドで実行。カルーセルのスクロール中に毎カードで走る
- [ ] **NSCache に SwiftUI `Image` を格納** — [CachedAsyncImage.swift:60-76](Alcove/View/CardSample/CachedAsyncImage.swift#L60-L76)。`Image` は不透明型でコスト計算できず `countLimit` のみ。`UIImage` で持てばメモリ圧に応じた解放とダウンサンプリングが可能
- [ ] **同一URLの同時リクエストが重複ダウンロードになる** — in-flight タスクの共有が無い

---

## 着手順の推奨

1. [ ] **項目1・13（ゲートの穴）・項目2（hashValue）・項目11（動画不再生）・項目12（課金状態の巻き戻り）** — 現に動作がおかしい／収益に直結
2. [ ] **項目10（ローカライズ）** — リリース前必須、修正コストは低い
3. [ ] **項目9（アセット重複）** — 機械的作業で10MB以上削減
4. [ ] **項目4・5・6・7** — リファクタリング。まず `Entitlements` と `BookmarkDraft` の2型を切り出すだけで、項目1の再発防止と 4(a) の解消が同時に効く