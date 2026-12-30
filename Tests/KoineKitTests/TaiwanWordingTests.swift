//
//  KoineKitTests
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Apache License 2.0. See LICENSES/Apache-2.0.txt for details.
//
//  SPDX-License-Identifier: Apache-2.0

import KoineKit
import Testing

// MARK: - TaiwanWordingTests

private final class TaiwanWordingTests {

	/// 表裡每個要換的詞各一句。
	@Test(
		arguments: [
			("更新軟件後重開", "更新軟體後重開"),
			("檢查硬件", "檢查硬體"),
			("修復硬盤問題", "修復硬碟問題"),
			("插入U盤", "插入隨身碟"),
			("插入 U 盤", "插入 隨身碟"),
			("重啟服務器", "重啟伺服器"),
			("連上互聯網", "連上網際網路"),
			("中國互聯網絡中心", "中國網際網路中心"),
			("優化數據庫存取速度", "優化資料庫存取速度"),
			("打印機打印這一頁", "列印機列印這一頁"),
			("3D打印尼龍零件", "3D列印尼龍零件"),
			("鎖定屏幕", "鎖定螢幕"),
			("移動鼠標記錄座標", "移動滑鼠記錄座標"),
			("播放視頻", "播放影片"),
			("明天開視頻會議", "明天開視訊會議"),
			("和家人視頻通話", "和家人視訊通話"),
			("和朋友視頻聊天", "和朋友視訊聊天"),
			("打視頻電話回家", "打視訊電話回家"),
			("和現場視頻連線", "和現場視訊連線"),
			("下午有視頻面試", "下午有視訊面試"),
			("發視頻道歉", "發影片道歉"),
			("從緩存取得資料", "從快取取得資料"),
			("多線程的主線程", "多執行緒的主執行緒"),
			("主線程序列化資料", "主執行緒序列化資料"),
			("空字符串", "空字串"),
			("閱讀源代碼", "閱讀原始碼"),
			("使用開源代碼開發", "使用開源程式碼開發"),
			("公開源代碼", "公開原始碼"),
			("人工智能模型", "人工智慧模型"),
			("一支智能手機", "一支智慧型手機"),
			("打開筆記本電腦", "打開筆記型電腦"),
			("帶著充電寶", "帶著行動電源"),
			("掃描二維碼付款", "掃描 QR Code 付款"),
			("掃描QR二維碼", "掃描QR Code"),
			("掃描 QR 二維碼", "掃描 QR Code"),
			("登出賬號", "登出帳號"),
			("銀行賬戶", "銀行帳戶")
		]
	)
	private func `each term is replaced`(text: String, expected: String) {
		#expect(Glossary.taiwanWording.substitute(in: text).text == expected)
	}

	/// 每個擋字各一句：斷詞不同，整句不動。
	@Test(
		arguments: [
			"警方態度強硬盤查路人",
			"出借服務器材",
			"志工服務器官捐贈者家屬",
			"裝置相互聯網",
			"建立多雲互聯網路",
			"攻打印度",
			"主場打印尼",
			"西班牙人攻打印加帝國",
			"洋基主場打印地安人",
			"騎兵攻打印第安部落",
			"雇主毆打印籍移工",
			"評審先打印象分數",
			"本季主打印花洋裝",
			"滑鼠標示的位置",
			"一件老鼠標本",
			"替小鼠標記編號",
			"博物館展出松鼠標本",
			"倉鼠標準體重",
			"採集小鼠標本",
			"更換小鼠標準飼料",
			"更換大鼠標準飼料",
			"核對大鼠標示編號",
			"替大鼠標記編號",
			"採集大鼠標本",
			"一件飛鼠標本",
			"畫著袋鼠標誌",
			"請鎖定公視頻道",
			"調整電視頻率",
			"減少探視頻次",
			"近視頻繁加深",
			"業者重視頻段分配",
			"無視頻段限制",
			"公視頻段調整",
			"衛視頻段調整",
			"無線電視頻段",
			"釋出電視頻譜",
			"這款服務重視頻寬",
			"無視頻寬限制",
			"視頻訊號線",
			"檢視頻寬使用情形",
			"持續監視頻寬",
			"暫緩存取檔案",
			"減緩存取速度",
			"減緩存貨壓力",
			"減緩存款流失",
			"延緩存款期限",
			"偏離路線程度不一",
			"啟動連線程式",
			"簡化上線程序",
			"填寫來源代碼",
			"輸入貨源代碼",
			"查詢資源代碼",
			"填寫能源代碼",
			"填寫電源代碼"
		]
	)
	private func `words split differently are kept`(text: String) {
		#expect(Glossary.taiwanWording.substitute(in: text).text == text)
	}

	/// 擋字不能太寬：看起來像、但該換的還是要換。
	@Test(
		arguments: [
			("放大鼠標指針", "放大滑鼠指針"),
			("縮減緩存大小", "縮減快取大小"),
			("剪輯視頻段落", "剪輯影片段落"),
			("調整視頻寬度", "調整影片寬度"),
			("鼠標本身沒電", "滑鼠本身沒電"),
			("檢視視頻", "檢視影片"),
			("打印機票與打印機密文件", "列印機票與列印機密文件")
		]
	)
	private func `similar phrases are still replaced`(text: String, expected: String) {
		#expect(Glossary.taiwanWording.substitute(in: text).text == expected)
	}

	/// 在台灣另有用法，或太容易和前後的字湊錯的詞不收。
	@Test
	private func `words with another meaning in taiwan are kept`() {
		let text: String = "數據顯示人際網絡的信息；默認此事、搜索票、法定程序、質量守恆、文件夾、產業鏈接單、差異步驟"
		#expect(Glossary.taiwanWording.substitute(in: text).text == text)
	}

	/// 換好的文字再套一次不變。
	@Test
	private func `applying twice changes nothing`() {
		for term in Glossary.taiwanWording.terms {
			#expect(Glossary.taiwanWording.substitute(in: term.target).text == term.target)
		}
	}

	/// App 自己的詞疊在後面就不會被換。
	@Test
	private func `stacked names are protected`() {
		let wording: Glossary = .init(stacking: [.taiwanWording, ["視頻通": "視頻通"]])
		#expect(wording.substitute(in: "用視頻通看視頻").text == "用視頻通看影片")
	}
}
