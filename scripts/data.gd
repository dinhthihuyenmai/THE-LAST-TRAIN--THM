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
	# Chặng 3: cô gái đeo khẩu trang (Kuchisake-onna) ở ga Sakuragawa, luôn là quái vật
	{"girls": ["kuchi"], "min_monsters": 1, "max_monsters": 1, "clues": 3, "station": "sakuragawa", "name": "Ga Sakuragawa"},
	# Chặng 4: sang vùng đất mới, gặp Thanh Dao, nữ đạo sĩ (người thật)
	{"girls": ["dao"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "village", "name": "Ga Trấn Cổ",
		"day": "china_day", "night": "china_night"},
	# Chặng 5: Bạch Linh, hồ ly tinh giả dạng mỹ nữ, luôn là quái vật
	{"girls": ["bach"], "min_monsters": 1, "max_monsters": 1, "clues": 3, "station": "lantern", "name": "Ga Phố Đèn Lồng",
		"night": "china_night", "dawn": "china_day"},
]

const NAMES := {
	"yuki": "Cô gái Nhật Bản",
	"dao": "Thanh Dao",
	"shiro": "Cô gái váy trắng",
	"kuchi": "Cô gái đeo khẩu trang",
	"bach": "Bạch Linh",
}

## Tên thật chỉ hiện sau khi đã biết cô ấy là ai
const REAL_NAMES := {"yuki": "Yuki", "dao": "Thanh Dao", "shiro": "Sadako", "kuchi": "Kuchisake-onna", "bach": "Hồ ly tinh Bạch Linh"}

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
	"cold": "không cảm nhận được cái lạnh",
	"mask": "luôn che giấu khuôn mặt",
	"beauty": "ám ảnh với vẻ đẹp của mình",
	"forgot": "quên mất mình đang đợi ai",
	"fox": "thích thú khi nhắc tới yêu quái",
	"red_eyes": "đôi mắt màu đỏ",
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
	"dao": [
		{"line": "Xin chào. Đây có phải chuyến tàu đi qua thị trấn phía trước không?", "choices": [
			["Cô đang đi đâu?", "Tôi đang đến một ngôi làng gần đây để tìm hiểu vài chuyện kỳ lạ."],
			["Cô làm nghề gì?", "Tôi là một đạo sĩ. Công việc của tôi là xử lý những chuyện mà người bình thường không thể giải thích."],
			["Sao cô lại đi một mình?", "Đôi khi có những việc không thể nhờ người khác làm thay."]]},
		{"line": "Nhà ga này có vẻ không bình thường. Anh không cảm thấy vậy sao?", "choices": [
			["Cô nhận ra điều gì à?", "Âm khí ở đây rất nặng. Có thứ gì đó đang ẩn mình gần chúng ta."],
			["Cô có thể trừ tà thật sao?", "Tôi không dám nhận mình giỏi, nhưng ít nhất tôi biết cách tự bảo vệ bản thân.", true],
			["Cô có sợ những thứ đó không?", "Có chứ. Biết sợ mới có thể sống sót lâu dài."]]},
		{"line": "Anh có thường xuyên gặp những chuyện kỳ lạ như thế này không?", "choices": [
			["Cô có thể nhận ra quái vật không?", "Không phải lúc nào cũng được. Một số tà vật có thể che giấu khí tức rất tốt."],
			["Những lá bùa kia dùng để làm gì?", "Phong ấn tà khí, ngăn linh thể tiếp cận. Nhưng mỗi lá bùa chỉ có thể sử dụng một lần."],
			["Cô có thể giúp tôi trên chuyến tàu không?", "Nếu anh cho tôi lên, tôi sẽ không để những thứ kia dễ dàng tiếp cận anh.", true]]},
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
	"bach": [
		{"line": "Chào anh~ Anh có thể cho tôi đi nhờ chuyến tàu này không?", "choices": [
			["Cô muốn đi đâu?", "Một nơi thật xa, nơi tôi có thể gặp lại người mình yêu."],
			["Cô đã đợi ở đây lâu chưa?", "Lâu đến mức tôi gần như quên mất mình đang đợi ai rồi."],
			["Cô đến từ thị trấn này sao?", "Một ngôi làng nhỏ trong rừng. Có lẽ anh chưa từng nghe đến đâu."]]},
		{"line": "Anh có tin vào những câu chuyện về yêu quái không?", "choices": [
			["Anh nghĩ hồ ly có thật không?", "Ai biết được? Có khi chúng đang đứng ngay trước mặt anh đấy.", true],
			["Sao cô lại quan tâm đến yêu quái?", "Tôi thích nghe con người kể về những thứ họ sợ. Thú vị lắm~", true],
			["Cô đã từng gặp yêu quái chưa?", "Có chứ... chúng thường không đáng sợ như lời đồn đâu."]]},
		{"line": "Anh có thích những cô gái đẹp không?", "choices": [
			["Cô đang tự khen mình đấy à?", "Hì hì... anh nghĩ sao cũng được.", true],
			["Tôi có thể tin tưởng cô không?", "Nếu tôi nói mình rất đáng tin, anh có tin không?", true],
			["Sao mắt cô lại có màu đỏ?", "Thật kỳ lạ... anh là người đầu tiên nhận ra điều đó."]]},
	],
	"kuchi": [
		{"line": "Xin lỗi... chuyến tàu này có đi qua thành phố không?", "choices": [
			["Cô muốn đến đâu?", "Một nơi thật xa... nơi không ai biết tôi là ai."],
			["Cô đã đợi lâu chưa?", "Tôi không nhớ nữa. Có lẽ lâu hơn tôi nghĩ."],
			["Sao cô lại đi một mình?", "Vì người đi cùng tôi... đã không còn ở đây nữa.", true]]},
		{"line": "Đêm nay lạnh thật nhỉ...", "choices": [
			["Cô không thấy lạnh sao?", "Không... tôi gần như chẳng còn cảm nhận được cái lạnh nữa.", true],
			["Tại sao cô luôn đeo khẩu trang?", "Tôi không muốn người khác nhìn thấy khuôn mặt mình.", true],
			["Cô có bị thương không?", "Chỉ là một vết thương cũ thôi. Nhưng nó chưa bao giờ thực sự biến mất.", true]]},
		{"line": "Anh có nghĩ tôi là một cô gái xinh đẹp không?", "choices": [
			["Có, cô trông khá xinh.", "Thật sao...? Vậy nếu nhìn thấy toàn bộ khuôn mặt tôi, anh vẫn nghĩ như thế chứ?", true],
			["Tại sao cô lại quan tâm đến điều đó?", "Vì trước đây có người từng nói tôi rất xinh... nhưng sau đó họ lại bỏ chạy.", true],
			["Cô đang cố che giấu điều gì à?", "Anh tò mò quá đấy... Có những thứ tốt nhất là không nên nhìn thấy.", true]]},
	],
}
## Câu mở đầu khi tàu dừng
const ARRIVAL := {
	"yuki": "Một cô gái đang chờ tàu. Hãy hỏi chuyện và quan sát kỹ trước khi mở cửa.",
	"dao": "Một nữ đạo sĩ cầm kiếm đang đứng chờ dưới tán hoa.",
	"bach": "Một mỹ nữ tóc trắng đứng giữa phố đèn lồng, khẽ mỉm cười với bạn.",
	"shiro": "Một cô gái váy trắng đứng bất động ở cuối sân ga. Tóc che gần hết khuôn mặt.",
	"kuchi": "Một cô gái đeo khẩu trang, mặc áo khoác dài, đứng một mình trước nhà ga.",
}
## Sau lượt cuối, cô ấy tự xin lên tàu
const CLOSING := {"dao": ["Tôi muốn đi cùng chuyến tàu này.", "Anh có thể cho tôi lên được không?"],
	"kuchi": ["Tàu sắp đi rồi...", "Anh có thể cho tôi lên cùng được không?"]}
## Câu nói khi được đón lên tàu, và cảnh khi bị bỏ lại
const BOARD_LINES := {
	"yuki": "Cảm ơn anh đã cho tôi lên tàu.",
	"dao": "Cảm ơn anh. Tôi sẽ giúp anh nếu gặp phải tà vật.",
}
const LEFT_LINES := {"dao": "Thanh Dao bình tĩnh gật đầu, tiếp tục tìm cách rời khỏi nhà ga."}
## Loa báo trước khi vào ga của vùng đất mới
const ANNOUNCE := "Ga tiếp theo: %s. Tàu sắp vào ga."
## Kỹ năng của Thanh Dao: nhiều ga cô ấy không ra tay; nếu có thì chọn ngẫu nhiên một trong hai
## warn: cảnh báo ở sân ga. seal: lá bùa giữ quái vật bất động vài giây (chưa cứu được người chơi).
const DAO_CHANCE := 0.33
const DAO_SKILLS := ["warn", "seal"]
const DAO_WARNING := "Khoan đã... người đó có gì đó không đúng."
const SEAL_TIME := 3.0
## Kuchisake-onna trong toa tàu (kịch bản của chủ dự án)
const KUCHI_ABOARD := [
	"Cảm ơn anh đã cho tôi lên...",
	"Lúc nãy anh nói tôi xinh đẹp... anh có chắc không?",
	"Vậy... bây giờ thì sao?",
	"Tôi đẹp chứ?",
]
const KUCHI_REFUSED := "Vậy sao... thật đáng tiếc."
## Cô ấy tự nói khi bị nhìn lâu
const SHIRO_STARE := [
	"Anh đang nhìn tôi sao?",
	"Tôi có gì bất thường à?",
	"Đừng nhìn vào mắt tôi...",
]
const STARE_TIME := 6.0
