//
//  KoineKit
//
//  Copyright © 2026 Unpxre (GitHub: UnpxreTW)
//  Licensed under the Functional Source License 1.1. See LICENSE for details.
//
//  SPDX-License-Identifier: FSL-1.1-ALv2

extension Character {

	/// 文字、數字或底線；圈數字與上標（`①`、`²`）是符號，不算。
	internal var isWord: Bool {
		isLetter || self == "_" || unicodeScalars.first?.properties.generalCategory == .decimalNumber
	}

	/// 韓文字。助詞直接接在名詞後面，所以詞的右邊是韓文字時仍算詞界。
	internal var isHangul: Bool {
		guard let scalar: Unicode.Scalar = unicodeScalars.first else { return false }
		return (0xAC00 ... 0xD7A3).contains(scalar.value) || (0x1100 ... 0x11FF).contains(scalar.value)
	}

	/// 屬於以空格分詞的文字（英文、數字等）；漢字、假名與泰文這類不以空格分詞的不算。
	internal var isSpacedWord: Bool {
		guard
			isWord,
			let scalar: Unicode.Scalar = unicodeScalars.first
		else { return false }
		if scalar.properties.isIdeographic { return false }
		switch scalar.value {
		// 泰文、寮文、緬甸文、高棉文。
		case 0x0E00 ... 0x0EFF, 0x1000 ... 0x109F, 0x1780 ... 0x17FF:
			return false
		// 々、〆、〇、假名與注音，含半形假名。
		case 0x3005 ... 0x3007, 0x3040 ... 0x312F, 0x31A0 ... 0x31FF, 0xFF66 ... 0xFF9F:
			return false
		default:
			return true
		}
	}
}
