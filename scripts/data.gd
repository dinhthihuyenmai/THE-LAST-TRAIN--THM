class_name GameData
## Nội dung và các con số cân bằng. Muốn đổi lời thoại hay độ khó thì sửa ở đây.

const TRAVEL_TIME := 8.0

## Mỗi lần dừng: ai có thể đứng chờ, tối thiểu/tối đa bao nhiêu quái vật,
## và mỗi quái vật lộ bao nhiêu manh mối. Quái vật luôn có ít nhất một manh mối.
const STOPS := [
	# Chặng 1: cô gái Nhật Bản bình thường
	{"girls": ["yuki"], "min_monsters": 0, "max_monsters": 0, "clues": 0},
	# Chặng 2: cô gái váy trắng (Sadako), luôn là quái vật
	{"girls": ["shiro"], "min_monsters": 1, "max_monsters": 1, "clues": 2},
	{"girls": ["sora", "elise", "gin"], "min_monsters": 1, "max_monsters": 2, "clues": 1},
]

const NAMES := {
	"yuki": "Cô gái Nhật Bản",
	"shiro": "Cô gái váy trắng",
	"sora": "Cô gái đeo kính",
	"elise": "Cô gái tóc vàng",
	"gin": "Cô gái tóc bạc",
}

## shadow: không có bóng. wind: tóc không bay theo gió.
## whistle: không phản ứng với còi tàu. speech: lời nói mâu thuẫn.
## blink: không bao giờ chớp mắt (chỉ dùng cho nhân vật có ảnh nhắm mắt).
const CLUES := ["shadow", "wind", "whistle", "speech"]
const CAN_BLINK := ["yuki"]
const CLUE_TEXT := {
	"shadow": "không có bóng dưới chân",
	"wind": "tóc không chuyển động theo gió",
	"whistle": "không giật mình khi nghe còi tàu",
	"blink": "không hề chớp mắt",
	"speech": "lời nói tự mâu thuẫn",
}

## Lời thoại riêng của cô gái váy trắng
const SHIRO_WAIT := [
	"Xin lỗi... chuyến tàu này có đi qua thành phố không?",
	"Tôi đã đợi ở đây rất lâu rồi...",
	"Anh có thể cho tôi lên tàu được không?",
]
## Cô ấy tự nói khi bị nhìn lâu
const SHIRO_STARE := [
	"Anh đang nhìn tôi sao?",
	"Tôi có gì bất thường à?",
	"Đừng nhìn vào mắt tôi...",
]
const STARE_TIME := 6.0

const TALK_OK := [
	["Em lỡ chuyến tàu lúc chín giờ. Em đợi ở đây ba tiếng rồi.", "Bây giờ là nửa đêm rồi phải không? Em lạnh quá."],
	["Em đang về nhà mẹ. Mẹ em ở ga kế tiếp.", "Mẹ dặn em đừng về muộn, vậy mà..."],
	["Em đi một mình. Ở đây vắng quá, em hơi sợ.", "Nãy giờ em chẳng thấy ai đi qua cả."],
	["Chân em mỏi lắm. Em đi bộ từ trong làng ra đây.", "Làng em ở sau ngọn đồi kia, đi bộ mất một tiếng."],
]
const TALK_BAD := [
	["Em vừa mới tới đây thôi.", "Em đã đứng ở sân ga này... một trăm năm rồi."],
	["Em đi cùng em gái. Nó đứng ngay cạnh em đây.", "Em gái nào? Em luôn chỉ có một mình."],
	["Nắng trưa nay đẹp quá, phải không?", "Mặt trời... lúc nào cũng nhìn em."],
	["Trên tàu có mấy người? Họ có... ấm không?", "Em không đói. Em không đói đâu."],
]
const WHISTLE_REACT := ["Á! Giật cả mình...", "Ôi! To quá!", "Hả? Tàu sắp chạy rồi sao?"]
