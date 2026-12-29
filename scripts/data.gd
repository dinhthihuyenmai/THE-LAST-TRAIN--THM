class_name GameData
## Nội dung và các con số cân bằng. Muốn đổi lời thoại hay độ khó thì sửa ở đây.

## Mỗi chặng: ngồi trong toa bấy nhiêu giây, rồi nhìn ra cửa trong mưa bấy nhiêu giây
const CAR_TIME := 5.0
const RAIN_TIME := 3.5

## Mỗi lần dừng: ai có thể đứng chờ, tối thiểu/tối đa bao nhiêu quái vật,
## và mỗi quái vật lộ bao nhiêu manh mối. Quái vật luôn có ít nhất một manh mối.
const STOPS := [
	# Chặng 1: cô gái Nhật Bản bình thường
	{"girls": ["yuki"], "min_monsters": 0, "max_monsters": 0, "clues": 0},
	# Chặng 2: cô gái váy trắng (Sadako), luôn là quái vật
	{"girls": ["shiro"], "min_monsters": 1, "max_monsters": 1, "clues": 2},
]

const NAMES := {
	"yuki": "Cô gái Nhật Bản",
	"shiro": "Cô gái váy trắng",
}

## Tên thật chỉ hiện sau khi đã biết cô ấy là ai
const REAL_NAMES := {"yuki": "Yuki", "shiro": "Sadako"}

## shadow: không có bóng. wind: tóc không bay theo gió.
## whistle: không nghe thấy còi tàu. speech: lời nói mâu thuẫn.
## blink: không bao giờ chớp mắt (chỉ dùng cho nhân vật có ảnh nhắm mắt).
const CLUES := ["shadow", "wind", "whistle", "speech"]
const CAN_BLINK := ["yuki"]
const CLUE_TEXT := {
	"shadow": "không có bóng dưới chân",
	"wind": "tóc không chuyển động theo gió",
	"whistle": "không nghe thấy tiếng còi tàu",
	"blink": "không hề chớp mắt",
	"speech": "lời nói tự mâu thuẫn",
}

## Trò chuyện 3 lượt (kịch bản của chủ dự án). Mỗi lượt:
## ask: câu người chơi hỏi trước (nếu có), whistle: kéo còi khi hỏi,
## line: câu cô ấy nói, choices: [câu người chơi chọn, câu cô ấy đáp, cô ấy có mỉm cười không]
const DIALOGS := {
	"yuki": [
		{"line": "Xin lỗi... đây có phải chuyến tàu cuối cùng trong đêm không?", "choices": [
			["Đúng rồi. Cô định đi đâu?", "Tôi muốn về nhà... hôm nay tôi về muộn quá."],
			["Cô đã đợi ở đây lâu chưa?", "Khoảng hơn nửa tiếng rồi. May mà cuối cùng cũng có tàu."],
			["Sao cô lại đi một mình vào giờ này?", "Tôi quen đi một mình rồi. Nhà tôi cũng không xa lắm."]]},
		{"line": "Anh có thể cho tôi lên tàu được không? Trời lạnh quá...", "choices": [
			["Cô không mang ô sao?", "Tôi để quên ở cửa hàng mất rồi..."],
			["Cô có ai đang đợi ở nhà không?", "Có. Mẹ tôi chắc đang lo lắm."],
			["Cô có chắc mình muốn lên chuyến tàu này không?", "Tất nhiên rồi. Tôi chỉ muốn về nhà thôi."]]},
		{"ask": "Cô có nghe thấy tiếng còi tàu không?", "whistle": true,
			"line": "Có chứ! Tiếng còi lớn đến mức tôi giật mình.", "choices": [
			["Cô có sợ đi tàu đêm không?", "Một chút thôi... nhưng chắc không sao đâu."],
			["Cô có muốn ngồi gần cửa sổ không?", "Được ạ. Tôi thích ngắm cảnh bên ngoài."],
			["Cô cứ bình tĩnh, tàu sắp chạy rồi.", "Cảm ơn anh. Anh thật tốt bụng."]]},
	],
	"shiro": [
		{"line": "Xin lỗi... anh có thể cho tôi lên tàu được không?", "choices": [
			["Cô định đi đâu?", "Một nơi... rất xa."],
			["Cô đã đứng đây lâu chưa?", "Lâu lắm rồi... tôi không nhớ nữa."],
			["Sao cô không tìm chỗ trú?", "Tôi không cần trú mưa."]]},
		{"ask": "Cô có ai đang đợi ở nhà không?",
			"line": "Có lẽ... đã từng có.", "choices": [
			["Ý cô là sao?", "Anh không cần biết đâu."],
			["Cô không nhớ gia đình mình à?", "Ký ức... đã biến mất từ lâu rồi."],
			["Cô có muốn tôi giúp tìm họ không?", "Anh sẽ giúp tôi chứ?", true]]},
		{"ask": "Cô có nghe thấy tiếng còi tàu không?", "whistle": true,
			"line": "Không... tôi chỉ nghe thấy tiếng gì đó.", "choices": [
			["Tiếng gì vậy?", "Tiếng người gọi tôi... từ dưới nước.", true],
			["Cô đang nói đến tiếng còi tàu sao?", "Không. Một âm thanh khác.", true],
			["Cô có ổn không?", "Tôi vẫn ổn... anh đừng lo.", true]]},
	],
}
## Câu mở đầu khi tàu dừng
const ARRIVAL := {
	"yuki": "Một cô gái đang chờ tàu. Hãy hỏi chuyện và quan sát kỹ trước khi mở cửa.",
	"shiro": "Một cô gái váy trắng đứng bất động ở cuối sân ga. Tóc che gần hết khuôn mặt.",
}
## Cô ấy tự nói khi bị nhìn lâu
const SHIRO_STARE := [
	"Anh đang nhìn tôi sao?",
	"Tôi có gì bất thường à?",
	"Đừng nhìn vào mắt tôi...",
]
const STARE_TIME := 6.0
