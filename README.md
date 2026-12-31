# KoineKit

用 Apple Translation 在裝置上翻譯文字的 Swift 套件，支援 iOS／iPadOS 26+ 與 macOS 26+。

在系統的 `TranslationSession` 之上，KoineKit 多做這幾件事：

- 不需要 SwiftUI 畫面，任何 `async` 函式都能呼叫
- 可以在翻譯前查語言包狀態，並取得缺語言包時的說明文字
- 同一組語言重複使用同一個 session，並讓同組的翻譯依序執行
- 每次翻譯都有等待上限（預設 30 秒）；連續 3 次逾時就暫停送出，60 秒後再試
- 判斷一段文字是什麼語言，以及它是否已經是目標語言
- 帶用語表翻譯：固定某些詞的譯法，翻完檢查有沒有留在譯文裡
- 檢查譯文有沒有看得出來的毛病：混進簡體字或台語漢字、留著沒翻的英文、數字或用語不見（`TranslationInspector`）
- 把看得出壞掉的段落交給裝置上的 Apple Intelligence 模型修，其他段落保持原樣（`TranslationRepairer`）

## 安裝

```swift
.package(url: "https://github.com/UnpxreTW/KoineKit.git", revision: "<commit>")
```

目前還沒有版本 tag，請填要使用的 commit。再把 `KoineKit` 加進 target 的 `dependencies`：

```swift
.product(name: "KoineKit", package: "KoineKit")
```

套件掛了 SwiftLint 建置外掛。Xcode 第一次建置會詢問是否信任；命令列的 `xcodebuild` 要加 `-skipPackagePluginValidation`。

## 能翻什麼

一次翻一段純文字，傳入字串、傳回譯文字串。可用的語言由系統決定，用 `supportedLanguages()` 取得代碼：

```swift
let codes: [String] = await AppleTranslationEngine().supportedLanguages()
```

不處理網頁、HTML、Markdown、圖片與語音，請先自行取出文字；格式符號與程式碼會被當成一般文字送翻。

## 系統需求

- iOS／iPadOS 26、macOS 26 以上
- Swift 6.2（Xcode 26）以上；建議用 Xcode 26.4 以上，理由見[語言包](#語言包)

## 使用

```swift
import Foundation
import KoineKit

let engine: AppleTranslationEngine = .init()
let source: Locale.Language = .init(identifier: "en")
let target: Locale.Language = .init(identifier: "zh-Hant")

let status: LanguagePairStatus = await engine.status(from: source, to: target)
if let message: String = status.actionableMessage(from: "en", to: "zh-Hant") {
	print(message)
} else {
	print(try await engine.translate("Hello, world", from: source, to: target))
}
```

不知道原文是什麼語言時，用 `LanguageRecognizerDetector` 判斷；把握不夠時回 `nil`：

```swift
let tag: String? = LanguageRecognizerDetector().detect("Bonjour tout le monde")
```

用 `LanguageTag` 判斷原文是否已經是目標語言，是就不必翻：

```swift
let isAlreadyTarget: Bool = LanguageTag.satisfies(source: "zh-TW", target: "zh-Hant")
```

`TranslationEngine` 與 `LanguageDetecting` 是協定，測試時可以換成自己的實作。

## 用語表

專有名詞要固定譯法時，翻譯時帶一份用語表。內容由 App 決定，套件不內建各領域的詞：

```swift
let shared: Glossary = ["cooldown": "冷卻時間", "raid frames": "團隊框架"]
let own: Glossary = ["bar": "計時條"]
let result: GlossaryTranslation = try await engine.translate(
	"Fix the cooldown bar",
	from: source,
	to: target,
	glossary: .init(stacking: [shared, own])
)
print(result.text)
print(result.missingTerms)
```

- 可以疊好幾份，同一個詞以後面的為準。
- 翻譯前先把原文的詞換成指定的譯法，再送進翻譯引擎。大小寫要相同，英文要整個詞相符；`http://`、`https://` 開頭的網址與反引號包住的程式碼不換詞，但仍會一起送翻。
- 詞可以逐一設定，在一份文件第一次出現時附上原文，例如「冷卻時間（cooldown）」，預設不附；做法見 `GlossaryTerm.showsSource` 與 `annotatingFirstUses()` 的說明。
- 引擎仍可能改寫換好的詞，有換到但沒留住的列在 `missingTerms`；譯文照樣回傳，由 App 決定怎麼處理。

### 台灣用語

譯文是繁體中文時，可以再套一份 `Glossary.taiwanWording`，把引擎寫出的中國用語換成台灣用語，例如「打印」換成「列印」。這份表要自己選用，套在譯文上：

```swift
let text: String = Glossary.taiwanWording.substitute(in: result.text).text
```

只收在台灣少有其他意思的詞，單獨的「數據」「網絡」「信息」這類台灣也用的詞不會換。中文沒有詞界，仍可能換錯；產品名稱這類不能動的詞，擋法見 `Glossary.taiwanWording` 的說明。

## 修壞掉的段落

譯成繁體中文時，可以把看得出壞掉的段落交給裝置上的 Apple Intelligence 模型修：

```swift
let drafts: [TranslationDraft] = [.init(source: "Fix the cooldown bar", translation: result)]
let repaired: [GlossaryTranslation] = await TranslationRepairer().repair(drafts, to: target)
```

- 只送壞掉的那一段與相關用語，內容不會離開裝置；只有數字不見的不送。
- 修完再檢查一次；沒有變好，或動到用語、程式碼、網址、阿拉伯數字，就維持原本的譯文。
- 模型不能用、失敗或逾時，也維持原本的譯文，不會拋錯。
- 一次呼叫預設最多修 5 段、每段最多等 8 秒，兩個數字都能調。請先顯示原本的譯文，修好再換上。
- 要附上原文的話，先修再呼叫 `annotatingFirstUses()`。

模型仍可能把意思改錯，檢查只看得出字面上的問題。不呼叫 `TranslationRepairer` 就不會送修。完整條件見它的說明。

## 語言包

要不要下載語言包，取決於裝置，以及 App 是用哪一版 SDK 編的：

| 情況 | 系統使用的模型 | 語言包 |
|---|---|---|
| SDK 26.4 以上，且裝置已開啟 Apple Intelligence | Apple Intelligence | 通常不必另外下載 |
| SDK 早於 26.4，或裝置不支援或未開啟 Apple Intelligence | 傳統翻譯模型 | 要先下載 |

這是[系統的預設行為](https://developer.apple.com/documentation/translation/translationsession/strategy/lowlatency)，KoineKit 沒有改動它。同一台裝置上，兩個 App 查到的狀態可能因此不同。

用 Xcode 或 `xcodebuild` 建置時，執行檔記錄的就是實際使用的 SDK，不必另外設定。

`swift build` 編出的命令列工具要留意：以 Xcode 27.2 實測，執行檔記錄的 SDK 版本是你的 `Package.swift` 在 `platforms` 宣告的最低版本（實測時為 26.0），系統因此改用傳統模型；沒下載語言包時，翻譯會拋出 `notInstalled`。先查記錄的版本：

```sh
xcrun vtool -show-build <執行檔>
```

`sdk` 小於 26.4 時，建置時把 SDK 版本交給連結器（`26.0` 是最低系統版本，請填自己的）：

```sh
swift build -c release -Xlinker -platform_version -Xlinker macos -Xlinker 26.0 -Xlinker "$(xcrun --show-sdk-version)"
```

也可以改用 `xcodebuild` 建置，或把你的 `platforms` 最低版本提高到 `.macOS("26.4")`。

KoineKit 不會自動下載語言包，也不會改用雲端翻譯。`status(from:to:)` 回 `.supported` 代表系統支援這組語言、但還不能直接翻，要先下載：

- Mac：「系統設定 → 一般 → 語言與地區 → 翻譯語言」
- iPhone、iPad：在系統的「翻譯」App 下載語言；或在自己的畫面用 `translationTask` 取得 session，呼叫 `prepareTranslation()` 請使用者下載

`actionableMessage(from:to:)` 寫的是 Mac 的路徑，iPhone 與 iPad 的 App 請依 `status` 顯示自己的說明。它和逾時錯誤的訊息都是固定的繁體中文，其他語言的 App 也要自備文字。

## 開發

```sh
swift build
swift test
```

CI 在每個 PR 建置 macOS 與 iOS、在 macOS 執行測試，並檢查 REUSE 授權。SwiftLint 在建置時執行；格式用下面的指令套用，加 `--lint` 只檢查：

```sh
swift package --allow-writing-to-package-directory format-source-code
```

## 授權

函式庫原始碼（`Sources`）採 [FSL-1.1-ALv2](LICENSE)：可以使用、修改與散布，但不得用於與本專案競爭的商業產品或服務；每個版本公開滿兩年後改為 Apache-2.0。完整定義見 LICENSE。

測試、設定與文件採 [Apache-2.0](LICENSES/Apache-2.0.txt)。
