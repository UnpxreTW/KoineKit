//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

extension Glossary {

	/// 把中國用語換成台灣用語的表，選用；譯文是繁體中文時，翻完再套。
	///
	/// - Important: 這份表是中文換中文，要套在譯文上，不要當成翻譯前的用語表。
	///
	/// ```swift
	/// let wording: Glossary = .init(stacking: [.taiwanWording, ["視頻通": "視頻通"]])
	/// let text: String = wording.substitute(in: result.text).text
	/// ```
	///
	/// - 只收在台灣少有其他意思的詞。「數據」「網絡」「信息」「默認」「搜索」「程序」「質量」「文件」在台灣各有
	///   用法，不收；「鏈接」「異步」太容易和前後的字湊錯，也不收。要換請自己疊一份。
	/// - 表裡 `source` 與 `target` 相同的詞用來擋下誤換：它們剛好含有要換的字，但斷詞不同，例如「電視頻道」裡的「視頻」。
	///
	/// - Warning: 中文沒有詞界，仍可能換錯。產品名稱等不能動的詞，照上面的寫法再疊一份，`target` 寫成與 `source` 相同。
	public static let taiwanWording: Glossary = .init(replacements + exceptions)

	/// 要換的詞。
	private static let replacements: [GlossaryTerm] = [
		// 台灣說軟體。
		.init(source: "軟件", target: "軟體"),
		// 台灣說硬體。
		.init(source: "硬件", target: "硬體"),
		// 台灣說硬碟。
		.init(source: "硬盤", target: "硬碟"),
		// 台灣說隨身碟。
		.init(source: "U盤", target: "隨身碟"),
		// 同上，中間有空格的寫法。
		.init(source: "U 盤", target: "隨身碟"),
		// 台灣說伺服器。
		.init(source: "服務器", target: "伺服器"),
		// 台灣說網際網路。
		.init(source: "互聯網", target: "網際網路"),
		// 同上；只換前三個字會多出一個「絡」。
		.init(source: "互聯網絡", target: "網際網路"),
		// 台灣說資料庫；單獨的「數據」台灣也用，不收。
		.init(source: "數據庫", target: "資料庫"),
		// 台灣說列印；「打印機」跟著變成「列印機」，不另外換成印表機，否則「打印＋機票」這類會換錯。
		.init(source: "打印", target: "列印"),
		// 「打印尼」會被擋下，所以「打印尼龍」要另外列出才換得到。
		.init(source: "打印尼龍", target: "列印尼龍"),
		// 台灣說螢幕。
		.init(source: "屏幕", target: "螢幕"),
		// 台灣說滑鼠。
		.init(source: "鼠標", target: "滑鼠"),
		// 台灣說影片。
		.init(source: "視頻", target: "影片"),
		// 即時影像在台灣說視訊，不是影片。
		.init(source: "視頻會議", target: "視訊會議"),
		// 同上。
		.init(source: "視頻通話", target: "視訊通話"),
		// 同上。
		.init(source: "視頻聊天", target: "視訊聊天"),
		// 同上。
		.init(source: "視頻電話", target: "視訊電話"),
		// 同上。
		.init(source: "視頻連線", target: "視訊連線"),
		// 同上。
		.init(source: "視頻面試", target: "視訊面試"),
		// 「視頻道」會被擋下，所以「視頻道歉」要另外列出才換得到。
		.init(source: "視頻道歉", target: "影片道歉"),
		// 台灣說快取。
		.init(source: "緩存", target: "快取"),
		// 台灣說執行緒。
		.init(source: "線程", target: "執行緒"),
		// 「線程序」會被擋下，所以「線程序列化」要另外列出才換得到。
		.init(source: "線程序列化", target: "執行緒序列化"),
		// 台灣說字串。
		.init(source: "字符串", target: "字串"),
		// 台灣說原始碼。
		.init(source: "源代碼", target: "原始碼"),
		// 這裡是「開源＋代碼」，不是「開＋源代碼」。
		.init(source: "開源代碼", target: "開源程式碼"),
		// 這裡是「公開＋源代碼」，不是「開源」。
		.init(source: "公開源代碼", target: "公開原始碼"),
		// 台灣說人工智慧。
		.init(source: "人工智能", target: "人工智慧"),
		// 台灣說智慧型手機。
		.init(source: "智能手機", target: "智慧型手機"),
		// 台灣說筆記型電腦；單獨的「筆記本」是紙本，不收。
		.init(source: "筆記本電腦", target: "筆記型電腦"),
		// 台灣說行動電源。
		.init(source: "充電寶", target: "行動電源"),
		// 台灣通稱 QR Code。
		.init(source: "二維碼", target: "QR Code"),
		// 同上；只換後三個字會重複。
		.init(source: "QR二維碼", target: "QR Code"),
		// 同上，中間有空格的寫法。
		.init(source: "QR 二維碼", target: "QR Code"),
		// 台灣的標準寫法是「帳」。
		.init(source: "賬號", target: "帳號"),
		// 同上。
		.init(source: "賬戶", target: "帳戶")
	]

	/// 含有要換的字、但斷詞不同而不能換的詞。
	private static let exceptions: [GlossaryTerm] = [
		// 強硬＋盤查。
		"強硬盤",
		// 服務＋器材。
		"服務器材",
		// 服務＋器官。
		"服務器官",
		// 相互＋聯網。
		"相互聯網",
		// 互聯＋網路。
		"互聯網路",
		// 打＋印度。
		"打印度",
		// 打＋印尼。
		"打印尼",
		// 打＋印加帝國。
		"打印加帝",
		// 打＋印地安。
		"打印地安",
		// 打＋印第安。
		"打印第安",
		// 打＋印籍。
		"打印籍",
		// 打＋印象。
		"打印象",
		// 主打＋印花。
		"主打印花",
		// 滑鼠＋標示。
		"滑鼠標",
		// 老鼠＋標本。
		"老鼠標",
		// 小鼠＋標記。
		"小鼠標記",
		// 松鼠＋標本。
		"松鼠標",
		// 倉鼠＋標準。
		"倉鼠標",
		// 小鼠＋標本。
		"小鼠標本",
		// 小鼠＋標準。
		"小鼠標準",
		// 大鼠＋標準。
		"大鼠標準",
		// 大鼠＋標示。
		"大鼠標示",
		// 大鼠＋標記。
		"大鼠標記",
		// 大鼠＋標本。
		"大鼠標本",
		// 飛鼠＋標本。
		"飛鼠標",
		// 袋鼠＋標誌。
		"袋鼠標",
		// 電視＋頻道。
		"視頻道",
		// 電視＋頻率。
		"視頻率",
		// 探視＋頻次。
		"視頻次",
		// 近視＋頻繁。
		"視頻繁",
		// 重視＋頻段。
		"重視頻段",
		// 無視＋頻段。
		"無視頻段",
		// 公視＋頻段。
		"公視頻段",
		// 衛視＋頻段。
		"衛視頻段",
		// 電視＋頻段。
		"電視頻段",
		// 電視＋頻譜。
		"視頻譜",
		// 重視＋頻寬。
		"重視頻寬",
		// 無視＋頻寬。
		"無視頻寬",
		// 在台灣指影像頻率的訊號。
		"視頻訊號",
		// 檢視＋頻寬。
		"檢視頻",
		// 監視＋頻寬。
		"監視頻",
		// 暫緩＋存取。
		"暫緩存",
		// 減緩＋存取。
		"減緩存取",
		// 減緩＋存貨。
		"減緩存貨",
		// 減緩＋存款。
		"減緩存款",
		// 延緩＋存款。
		"延緩存",
		// 路線＋程度。
		"線程度",
		// 連線＋程式。
		"線程式",
		// 上線＋程序。
		"線程序",
		// 來源＋代碼。
		"來源代碼",
		// 貨源＋代碼。
		"貨源代碼",
		// 資源＋代碼。
		"資源代碼",
		// 能源＋代碼。
		"能源代碼",
		// 電源＋代碼。
		"電源代碼"
	].map { .init(source: $0, target: $0) }
}
