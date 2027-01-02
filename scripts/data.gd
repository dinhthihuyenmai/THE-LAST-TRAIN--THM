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
	# Chặng 5: Diệp Hồng, người săn yêu quái (người thật)
	{"girls": ["hong"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "moonlit", "name": "Ga Nguyệt Dạ",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 6: Mộ Dung Tuyết, nhạc công ôm đàn (người thật), sân ga cùng nền với Thanh Dao
	{"girls": ["tuyet"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "village", "name": "Ga Cầm Âm",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 7: Hỷ Nương, cô dâu ma. Lên tàu rồi mới hỏi 3 câu; đúng cả 3 câu thì tặng bùa Hồng Hỷ
	{"girls": ["hy"], "min_monsters": 1, "max_monsters": 1, "clues": 3, "station": "wedding", "name": "Ga Song Hỷ",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 8: Bạch Linh, hồ ly tinh giả dạng mỹ nữ, luôn là quái vật
	{"girls": ["bach"], "min_monsters": 1, "max_monsters": 1, "clues": 3, "station": "lantern", "name": "Ga Phố Đèn Lồng",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 9: Victoria, thám tử (người thật), chặng đầu của vùng châu Âu
	{"girls": ["victoria"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "london", "name": "Ga Whitechapel",
		"day": "europe_day", "night": "europe_night",
		"day_line": "Nắng chiều đổ vàng trên mặt kênh. Tàu băng qua một thành phố cổ của châu Âu...",
		"night_line": "Màn đêm lại buông xuống. Ánh đèn từ những ngôi nhà gạch soi bóng dưới dòng kênh."},
	# Chặng 10: lần dừng đầu ở Ga Thánh Đường
	{"girls": ["amelia"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "chapel", "name": "Ga Thánh Đường",
		"night": "europe_night", "night_line": "Ga Thánh Đường. Những hàng nến hắt ánh sáng ấm áp lên ô cửa kính màu."},
	# Chặng 11: Agnes là người. Chỉ thực thể được triệu hồi mới là quỷ.
	{"girls": ["agnes"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "cathedral", "name": "Ga Thánh Đường",
		"night": "europe_night", "night_line": "Ga Thánh Đường… Tàu vừa rời khỏi nơi này. Sao chúng ta lại quay về đây?"},
	# Chặng 12: Evelyn ở London. Là người thật nhưng là kẻ sát nhân: lên tàu là ra tay, bùa của Thanh Dao vô dụng
	{"girls": ["evelyn"], "min_monsters": 1, "max_monsters": 1, "clues": 2, "station": "london", "name": "Ga London",
		"night": "europe_night", "dawn": "europe_day",
		"night_line": "Thành phố chìm vào bóng tối. Chỉ còn vài ô cửa sổ sáng đèn bên dòng kênh."},
	{"girls": ["eleanor"], "min_monsters": 0, "max_monsters": 0, "clues": 0,
		"station": "sunset", "name": "Ga Hoàng Hôn", "night": "europe_night", "dawn": "europe_day",
		"night_line": "Đã gần sáng, vậy mà bên kia đường ray, mặt trời đang lặn."},
	# Chặng cuối: Ngọc Liên, linh hồn thiện ý. Sau Eleanor, trở về miền quê Việt Nam.
	{"girls": ["lien"], "min_monsters": 0, "max_monsters": 0, "clues": 0,
		"station": "vietnam", "name": "Ga Đồi Thông", "night": "vietnam_night", "dawn": "vietnam_day",
		"night_line": "Ngoài cửa kính, những cánh đồng và mái nhà thân thuộc hiện ra dưới ánh trăng. Hình như chúng ta sắp về đến nhà."},
]

const TICKET_LINES := {
	"lien": "Chiếc vé này… có đưa em về nhà không ạ?",
	"yuki": "Ơ… Nhưng em đâu có được phát vé?",
	"dao": "Khoan đã… Cô ta không phải tà linh. Nhưng tại sao…",
	"hong": "Bỏ thứ đó xuống!",
	"tuyet": "Công tử… Chuyện này là sao?",
	"victoria": "Những tấm vé đó… Sao cô lại biết tên của tất cả chúng tôi?",
	"amelia": "Viên pha lê vẫn im lặng… Mọi người đâu rồi?"
}
const HANDOVER := [
	["Được rồi. Nhưng cô phải đảm bảo an toàn cho mọi người."],
	["Tôi muốn xuống tàu cùng những hành khách khác."],
	["Cô có thể kiểm tra vé. Tôi sẽ tiếp tục phụ trách cửa tàu."]
]

const NAMES := {
	"lien": "Ngọc Liên",
	"eleanor": "Eleanor",
	"amelia": "Amelia Everly",
	"agnes": "Sister Agnes",
	"yuki": "Cô gái Nhật Bản",
	"dao": "Thanh Dao",
	"shiro": "Cô gái váy trắng",
	"kuchi": "Cô gái đeo khẩu trang",
	"bach": "Bạch Linh",
	"hong": "Diệp Hồng",
	"hy": "Hỷ Nương",
	"tuyet": "Mộ Dung Tuyết",
	"victoria": "Victoria",
	"evelyn": "Evelyn",
}

## Tên thật chỉ hiện sau khi đã biết cô ấy là ai
const REAL_NAMES := {"lien": "Ngọc Liên", "eleanor": "Eleanor", "amelia": "Amelia Everly", "agnes": "Sister Agnes", "yuki": "Yuki", "dao": "Thanh Dao", "shiro": "Sadako", "kuchi": "Kuchisake-onna", "bach": "Hồ ly tinh Bạch Linh", "hong": "Diệp Hồng", "hy": "Cô dâu ma Hỷ Nương", "tuyet": "Mộ Dung Tuyết", "victoria": "Victoria", "evelyn": "Evelyn"}

## shadow: không có bóng. wind: tóc không bay theo gió.
## whistle: không nghe thấy còi tàu. speech: lời nói mâu thuẫn.
## blink: không bao giờ chớp mắt (chỉ dùng cho nhân vật có ảnh nhắm mắt).
const CLUES := ["shadow", "wind", "whistle", "speech"]
const CAN_BLINK := []
const CLUE_TEXT := {
	"shadow": "không có bóng dưới chân",
	"wind": "tóc không chuyển động theo gió",
	"whistle": "không nghe thấy tiếng còi tàu",
	"blink": "không hề chớp mắt",
	"speech": "lời nói tự mâu thuẫn",
	"cold": "không còn cảm thấy lạnh",
	"mask": "luôn che giấu khuôn mặt",
	"beauty": "ám ảnh với vẻ đẹp của mình",
	"forgot": "quên mất mình đang đợi ai",
	"fox": "gọi người khác là “con người”",
	"red_eyes": "đôi mắt màu đỏ",
	"bride": "mặc đồ cưới đứng đợi một mình giữa đêm",
	"face": "không tả nổi khuôn mặt vị hôn phu",
	"waiting": "chờ mãi một người không đến",
	"pocket": "né tránh khi được hỏi về vật trong túi",
	"nature": "thăm dò việc đi đêm",
}

## Trò chuyện 3 lượt (kịch bản của chủ dự án). Mỗi lượt:
## ask: câu người chơi hỏi trước (nếu có), whistle: kéo còi khi hỏi,
## clue: điều người chơi nhận ra sau câu trả lời (nếu có)
## line: câu cô ấy nói, choices: [câu người chơi chọn, câu cô ấy đáp, biểu cảm: true là ảnh "smile", hoặc tên ảnh]
const DIALOGS := {
	"lien": [
		{"line": "Anh ơi, cho em hỏi chuyến tàu này có đi qua một làng nhỏ bên kia sông không ạ?", "mood": "",
			"choices": [
				["Em muốn về làng đó sao?", "Dạ, quê em ở đó. Em xa nhà cũng lâu rồi, muốn về thăm mẹ một chút.", ""],
				["Sao em lại đi một mình vào giờ này?", "Em không muốn làm phiền ai nên định tự mình về. Không ngờ đường lại xa đến vậy.", ""],
				["Em đã đợi tàu lâu chưa?", "Cũng khá lâu rồi ạ. Em cứ nghĩ đêm nay sẽ chẳng còn chuyến nào nữa.", ""]
			]},
		{"line": "May mà chiếc đèn vẫn còn sáng, nếu không em cũng chẳng biết phải đi về hướng nào.", "mood": "",
			"choices": [
				["Chiếc đèn hoa sen là của em sao?", "Dạ. Mẹ làm cho em đấy ạ. Tuy đã cũ nhưng em vẫn luôn giữ gìn cẩn thận.", ""],
				["Em không thấy lạnh sao?", "Có lẽ vì đã đứng ngoài này lâu nên em quen rồi. Anh cũng nhớ giữ ấm nhé.", ""],
				["Nhà em có còn xa không?", "Trước đây chỉ cần đi qua một cánh đồng rồi qua con sông nhỏ là đến. Nhưng lâu quá rồi, em không chắc đường còn như cũ.", "sad"]
			]},
		{"line": "Nếu trên tàu vẫn còn chỗ trống, anh cho em đi cùng một đoạn được không ạ?", "mood": "",
			"choices": [
				["Mẹ em vẫn đang đợi em sao?", "Em mong là vậy… Lần cuối gặp mẹ, em đã hứa sẽ sớm trở về.", "sad"],
				["Em có nghe chuyện ma nữ áo trắng trên con đường này không?", "Dạ, em cũng từng nghe. Có lẽ người ta sợ vì không biết cô ấy muốn gì. Biết đâu cô ấy chỉ đang tìm đường về nhà thôi.", "sad"],
				["Trên tàu có thể có những thứ rất nguy hiểm. Em vẫn muốn lên sao?", "Vậy ạ? Nếu mọi người gặp khó khăn, em cũng muốn góp chút sức mình. Em không muốn chỉ nhận sự giúp đỡ của người khác.", ""]
			]}
	],
	"eleanor": [
		{
			"line": "Chậm mất ba phút rồi đấy… À, xin lỗi. Thói quen nghề nghiệp của tôi thôi.",
			"choices": [
				["Cô là nhân viên đường sắt sao?", "Vâng. Tôi từng phụ trách kiểm tra vé trên chính tuyến đường này."],
				["Cô định đi đâu?", "Tôi muốn trở về nơi mình từng làm việc. Đã khá lâu rồi tôi chưa có dịp quay lại."],
				["Cô đã đợi lâu chưa?", "Cũng khá lâu. Người thay ca cho tôi có vẻ rất tận tâm với công việc của mình."]
			]
		},
		{
			"line": "Anh kiểm tra hành khách bằng cách trò chuyện với họ sao? Thú vị thật đấy.",
			"choices": [
				["Trước đây cô kiểm tra bằng cách nào?", "Đơn giản hơn nhiều. Mỗi hành khách đều có một tấm vé mang tên mình."],
				["Nếu có người không mang vé thì sao?", "Theo quy định, họ không được phép ở lại trên tàu. Tất nhiên, những người đang làm nhiệm vụ là ngoại lệ.", "serious"],
				["Sao cô vẫn giữ chiếc kìm bấm vé?", "Tôi vẫn chưa chính thức nghỉ việc mà. Chỉ là hiện tại đã có người thay tôi đảm nhận công việc ấy."]
			]
		},
		{
			"line": "Anh đã làm việc liên tục như thế này bao lâu rồi? Không có ai đến thay anh sao?",
			"choices": [
				["Một người có thể làm việc trên tàu bao lâu?", "Cho đến khi họ đồng ý bàn giao công việc cho người tiếp theo."],
				["Nếu tôi không muốn nghỉ thì sao?", "Đó là quyền của anh. Chẳng ai có thể bắt một nhân viên rời vị trí khi họ vẫn đang làm nhiệm vụ.", "serious"],
				["Cô muốn thay tôi sao?", "Nếu anh cảm thấy mệt thì tôi rất sẵn lòng. Dù sao đây cũng từng là công việc của tôi."]
			]
		}
	],
	"amelia": [
		{"line": "Xin chào… May quá, tôi còn tưởng mình đã bỏ lỡ chuyến tàu cuối cùng rồi.", "mood": "welcome",
			"choices": [
				["Cô định đi đâu?", "Đến một thị trấn nhỏ phía Bắc. Một người quen đã viết thư nhờ tôi giúp đỡ.", "smile"],
				["Cô là pháp sư sao?", "Vâng, nhưng tôi không giỏi những phép thuật chiến đấu đâu.", "smile"],
				["Sao cô lại đi một mình vào giờ này?", "Tôi vừa ghé qua nhà nguyện để gặp một người. Không ngờ lại ở đó lâu đến vậy.", ""]]},
		{"line": "Đêm nay yên tĩnh thật… Lâu rồi tôi mới có dịp được nghỉ ngơi một chút.", "mood": "",
			"choices": [
				["Công việc của cô bận lắm sao?", "Gần đây có khá nhiều gia đình tìm đến tôi. Phần lớn đều vì chuyện của những người thân đã mất.", ""],
				["Cô đến nhà nguyện gặp ai vậy?", "Một cô bé. Em ấy cứ nhất quyết đợi mẹ đến đón nên tôi đã ở lại trò chuyện cùng em ấy một lát.", "smile"],
				["Viên pha lê trên trượng có gì đặc biệt không?", "Nó là món quà thầy tôi để lại. Đôi khi nó có thể cảm nhận được những thứ mà mắt thường không nhìn thấy.", ""]]},
		{"line": "Anh có tin rằng những người đã khuất đôi khi vẫn quanh quẩn bên cạnh người thân của mình không?", "mood": "",
			"choices": [
				["Cô có thể nhìn thấy họ sao?", "Thỉnh thoảng thôi. Có những người trông chẳng khác gì lúc họ còn sống cả.", ""],
				["Cô bé lúc nãy đã về nhà chưa?", "Mẹ em ấy đã đến rồi. Bà ấy mang theo một bó hoa trắng… Tôi nghĩ em ấy sẽ rất vui.", ""],
				["Cô không sợ những linh hồn đó sao?", "Cũng có chứ. Nhưng không phải linh hồn nào cũng muốn làm hại người khác mà.", "smile"]]}
	],
	"agnes": [
		{"line": "Xin Chúa phù hộ cho anh. Anh có thể cho tôi đi nhờ chuyến tàu này không?", "mood": "smile",
			"choices": [
				["Cô định đi đâu?", "Đến một giáo đường bỏ hoang ở phía bên kia thị trấn. Tôi có một buổi lễ cần hoàn thành.", ""],
				["Sao cô lại đi một mình?", "Những chị em khác không đồng tình với việc tôi đang làm. Thật đáng tiếc.", "pray"],
				["Cô đã đợi lâu chưa?", "Từ khi mặt trời lặn. May mà ngài đã dẫn anh đến đây.", "smile"]]},
		{"line": "Trên tàu có đủ chỗ cho tôi và... à, chỉ mình tôi thôi.",
			"choices": [
				["Cô đang đi cùng ai sao?", "Không, anh không nhìn thấy ngài đâu... Ý tôi là, Chúa luôn ở bên chúng ta.", "smile"],
				["Có thể cho tôi xem cuốn sách cô cầm trên tay không?", "Đây không phải loại kinh được phép lưu hành trong giáo hội. Nhưng anh không cần bận tâm.", ""],
				["Cô có thể giúp tôi xua đuổi tà linh không?", "Tôi từng được dạy cách xua đuổi chúng. Nhưng sau nhiều năm, tôi nhận ra rằng không phải lúc nào chống lại chúng cũng là lựa chọn đúng đắn.", "pray"]]},
		{"line": "Trên tàu có nơi nào yên tĩnh không? Tôi còn một lời cầu nguyện chưa hoàn thành.",
			"choices": [
				["Tại sao cô không cầu nguyện ngay tại đây?", "Lời cầu nguyện này không thể thực hiện ngoài trời. Tôi cần một nơi kín đáo và có ít nhất một người chứng kiến.", ""],
				["Tại sao giáo đường của cô bị đóng cửa?", "Một vài người đã biến mất sau buổi lễ cuối cùng. Giáo hội cho rằng chúng tôi đã làm điều gì đó sai trái.", "pray"],
				["Cô đang cầu nguyện với ai?", "Người đã đáp lại lời cầu xin của tôi khi tất cả những lời cầu nguyện khác đều vô ích. Kể từ đó, tôi chưa từng nghi ngờ ngài.", "pray"]]}
	],
	"yuki": [
		{
			"line": "Xin lỗi… đây có phải chuyến tàu cuối cùng trong đêm không ạ?",
			"choices": [
				[
					"Đúng rồi. Cô định đi đâu?",
					"Em muốn về nhà. Hôm nay em tan làm muộn quá.",
					"sad"
				],
				[
					"Cô đợi lâu chưa?",
					"Hơn nửa tiếng rồi ạ. Em cứ tưởng mình lỡ chuyến cuối mất rồi."
				],
				[
					"Sao cô lại đi một mình vào giờ này?",
					"Bình thường mẹ đến đón em. Hôm nay em bảo mẹ cứ nghỉ trước."
				]
			]
		},
		{
			"line": "May quá… bánh vẫn chưa bị ướt.",
			"choices": [
				[
					"Cô làm ở tiệm bánh à?",
					"Vâng. Tiệm bánh nhỏ ở đầu phố ấy ạ. Hôm nay đông khách nên em phải ở lại phụ thêm.",
					"sad"
				],
				[
					"Cô mang bánh về cho ai thế?",
					"Cho mẹ với em trai em. Thằng bé cứ nhắn hỏi bao giờ chị về suốt.",
					"sad"
				],
				[
					"Trời mưa thế này mà cô không mang ô sao?",
					"Em để quên ở cửa hàng mất rồi. Lúc chạy đến đây, em chỉ lo túi bánh bị ướt thôi."
				]
			]
		},
		{
			"line": "Có chứ ạ! To đến mức em giật cả mình.",
			"choices": [
				[
					"Cô có sợ đi tàu đêm không?",
					"Một chút thôi… Chắc tại sân ga hôm nay vắng quá."
				],
				[
					"Cô thường đi chuyến tàu này à?",
					"Em thường đi chuyến sớm hơn. Đây là lần đầu em về muộn thế này."
				],
				[
					"Cô muốn ngồi gần cửa sổ không?",
					"Được ạ! Em thích ngắm cảnh bên ngoài lắm."
				]
			],
			"ask": "Cô có nghe thấy tiếng còi tàu không?",
			"whistle": true
		}
	],
	"shiro": [
		{
			"line": "Xin lỗi… anh có thể cho tôi lên tàu được không?",
			"choices": [
				[
					"Cô định đi đâu?",
					"Một nơi thật xa… Càng xa nơi này càng tốt."
				],
				[
					"Cô đã đứng đây lâu chưa?",
					"Lâu lắm rồi… Tôi không nhớ nữa."
				],
				[
					"Sao cô không tìm chỗ trú mưa?",
					"Không cần đâu. Dù sao tôi cũng ướt hết rồi."
				]
			]
		},
		{
			"line": "Có lẽ… đã từng có.",
			"choices": [
				[
					"Ý cô là sao?",
					"Tôi đã đi lâu quá rồi. Có lẽ họ cũng quên tôi rồi."
				],
				[
					"Cô không nhớ gia đình mình sao?",
					"Tôi vẫn nhớ giọng nói của mẹ… Chỉ là không còn nhớ rõ khuôn mặt bà ấy nữa."
				],
				[
					"Cô có muốn tôi giúp tìm họ không?",
					"Thật sao…? Anh sẽ giúp tôi chứ?",
					true
				]
			],
			"ask": "Có ai đang đợi cô ở nhà không?"
		},
		{
			"line": "Không… Nhưng tôi vừa nghe thấy tiếng gì đó.",
			"choices": [
				[
					"Tiếng gì vậy?",
					"Hình như có ai đó đang gọi tên tôi… từ dưới nước.",
					true
				],
				[
					"Cô chắc là không nghe thấy tiếng còi tàu chứ?",
					"Ừm… Tôi chỉ nghe thấy tiếng nước nhỏ giọt thôi.",
					true
				],
				[
					"Cô vẫn ổn chứ?",
					"Tôi vẫn ổn… Chỉ là giọng nói ấy nghe quen lắm.",
					true
				]
			],
			"ask": "Cô có nghe thấy tiếng còi tàu không?",
			"whistle": true
		}
	],
	"kuchi": [
		{
			"line": "Xin lỗi… chuyến tàu này có đi qua thành phố không?",
			"choices": [
				[
					"Cô muốn đến đâu?",
					"Một nơi mà không ai quen biết tôi. Tôi muốn bắt đầu lại từ đầu."
				],
				[
					"Cô đợi lâu chưa?",
					"Tôi cũng không để ý nữa. Có lẽ lâu hơn tôi nghĩ."
				],
				[
					"Sao cô lại đi một mình?",
					"Người từng đi cùng tôi… giờ không còn ở đây nữa.",
					true
				]
			]
		},
		{
			"line": "Đêm nay lạnh thật nhỉ…",
			"choices": [
				[
					"Cô không thấy lạnh sao?",
					"Lúc đầu thì có. Nhưng lâu dần cũng chẳng còn cảm giác gì nữa.",
					true
				],
				[
					"Tại sao cô luôn đeo khẩu trang vậy?",
					"Tôi không thích người khác nhìn chằm chằm vào mặt mình.",
					true
				],
				[
					"Cô bị thương à?",
					"Chỉ là một vết thương cũ thôi. Đáng tiếc là nó chẳng bao giờ lành được.",
					true
				]
			]
		},
		{
			"line": "Anh cho tôi hỏi một chuyện được không? Anh thấy tôi… có đẹp không?",
			"choices": [
				[
					"Có, cô trông rất xinh đẹp.",
					"Thật sao…? Nếu nhìn thấy toàn bộ khuôn mặt tôi, anh vẫn nghĩ như vậy chứ?",
					true
				],
				[
					"Sao cô lại quan tâm đến điều đó?",
					"Trước đây cũng có người khen tôi đẹp. Nhưng sau đó… họ lại bỏ chạy.",
					true
				],
				[
					"Cô đang cố che giấu điều gì à?",
					"Anh tò mò đến vậy sao? Nếu được lên tàu… tôi sẽ cho anh xem.",
					true
				]
			],
			"clue": "Cô ấy vẫn giữ tay trên mép khẩu trang, chờ bạn trả lời."
		}
	],
	"dao": [
		{
			"line": "Xin chào. Cho tôi hỏi, chuyến tàu này có đi qua thị trấn phía trước không?",
			"choices": [
				[
					"Cô đến đó làm gì?",
					"Có người nhờ tôi đến xem xét vài chuyện kỳ lạ trong một ngôi làng gần đó."
				],
				[
					"Cô làm nghề gì vậy?",
					"Tôi là đạo sĩ. Thỉnh thoảng cũng giúp người ta giải quyết những chuyện khó giải thích."
				],
				[
					"Sao cô lại đi một mình?",
					"Sư phụ tôi tuổi đã cao rồi. Những việc thế này, tôi tự mình đi là được."
				]
			]
		},
		{
			"line": "Nhà ga này… có vẻ không được sạch sẽ cho lắm.",
			"choices": [
				[
					"Ý cô là sao?",
					"Âm khí ở đây rất nặng. Có lẽ gần đây từng xảy ra chuyện chẳng lành."
				],
				[
					"Cô thấy gì phía sau tôi à?",
					"Vừa rồi hình như có một cái bóng lướt qua. Có lẽ tôi nhìn nhầm.",
					true
				],
				[
					"Cô không sợ những thứ đó sao?",
					"Có chứ. Người không biết sợ thường là người gặp nguy hiểm đầu tiên."
				]
			]
		},
		{
			"line": "Anh thường xuyên gặp những hành khách kỳ lạ trên chuyến tàu này sao?",
			"choices": [
				[
					"Cô có thể nhận ra yêu quái không?",
					"Không phải lúc nào cũng được. Có những thứ đã sống giữa con người quá lâu rồi."
				],
				[
					"Những lá bùa kia dùng để làm gì?",
					"Tạm thời phong ấn tà vật. Nếu gặp thứ quá mạnh, tôi cũng chỉ giữ chân nó được một lát."
				],
				[
					"Gặp nguy hiểm, cô giúp tôi được chứ?",
					"Tôi sẽ cố hết sức. Chỉ mong chúng ta không phải dùng đến những lá bùa này.",
					true
				]
			]
		}
	],
	"hong": [
		{
			"line": "Không ngờ giờ này vẫn còn tàu. Xem ra vận may của tôi chưa tệ đến thế.",
			"choices": [
				[
					"Cô định đi đâu?",
					"Đến một nơi mà đáng lẽ tôi không nên quay lại."
				],
				[
					"Cô đã đợi lâu chưa?",
					"Không lâu. Tôi vừa giải quyết xong chút chuyện ở gần đây."
				],
				[
					"Sao cô lại mang theo kiếm?",
					"Đi đường ban đêm, có thứ này bên người vẫn yên tâm hơn."
				]
			]
		},
		{
			"line": "Đêm nay yên tĩnh thật… Anh không thấy có gì kỳ lạ sao?",
			"choices": [
				[
					"Cô đang sợ thứ gì à?",
					"Sợ ư? Có lẽ thứ nên sợ là chúng mới phải."
				],
				[
					"Trên tay cô có máu kìa.",
					"À… Vẫn chưa lau sạch sao? Không phải máu của tôi đâu."
				],
				[
					"Cô có nghe thấy tiếng gì không?",
					"Có. Chúng đã gọi tên tôi từ lúc anh đến đây rồi."
				]
			]
		},
		{
			"line": "Anh nghĩ một con quái vật có thể sống giữa con người bao lâu mà không bị phát hiện?",
			"choices": [
				[
					"Cô cũng là quái vật sao?",
					"Nếu tôi nói không, anh sẽ tin chứ?",
					"reply"
				],
				[
					"Sao cô biết nhiều về yêu quái vậy?",
					"Tôi đã dành gần hết cuộc đời để tìm kiếm chúng. Dần dần cũng thành quen."
				],
				[
					"Kiếm của cô từng giết người chưa?",
					"Đã từng. Ít nhất thì trước khi rút kiếm, tôi vẫn nghĩ họ là người.",
					"reply"
				]
			]
		}
	],
	"hy": [
		{
			"line": "Xin lỗi công tử… Chuyến tàu này có đi qua thành phía trước không?",
			"choices": [
				[
					"Cô định đến đó gặp ai sao?",
					"Ừm. Vị hôn phu của ta sống trong thành. Ta muốn đến gặp chàng."
				],
				[
					"Sao cô lại mặc hỷ phục?",
					"Hôm nay là ngày thành thân của ta. Bộ hỷ phục này do mẫu thân tự tay may đấy."
				],
				[
					"Sao cô lại xuống kiệu một mình?",
					"Ta vừa rời kiệu để đi tìm chàng. Lẽ ra chàng đã đến đón ta từ lâu rồi.",
					"cry"
				]
			]
		},
		{
			"line": "Công tử có thường xuyên đi xa một mình không? Ta có chút không quen…",
			"choices": [
				[
					"Cô đã đợi lâu chưa?",
					"Cũng chưa lâu lắm… Lúc ta đến, những ngọn đèn kia vừa được thắp lên.",
					"cry"
				],
				[
					"Cô không lo chàng ấy thất hẹn sao?",
					"Chàng là người rất giữ lời. Hẳn là có chuyện gì đó khiến chàng chậm trễ.",
					"cry"
				],
				[
					"Người nhà cô đâu cả rồi?",
					"Lúc nãy vẫn còn rất đông người… Có lẽ mọi người đã vào trong dự tiệc rồi."
				]
			]
		},
		{
			"line": "Công tử… Nếu là ngài, ngài có tiếp tục chờ một người đã đến muộn không?",
			"choices": [
				[
					"Hai người đã hẹn gặp nhau ở đâu?",
					"Ban đầu là ở đây. Sau đó, chàng bảo ta cứ về phòng tân hôn đợi trước…"
				],
				[
					"Cô còn nhớ dáng vẻ chàng ấy không?",
					"Đương nhiên rồi! Chàng cao lắm, giọng nói rất ấm áp… Còn khuôn mặt… Sao ta lại…"
				],
				[
					"Nếu chàng ấy không đến thì sao?",
					"Không đâu. Chàng đã hứa sẽ không bao giờ bỏ ta lại một mình.",
					"cry"
				]
			]
		}
	],
	"bach": [
		{
			"line": "Chào anh~ Cho tôi đi nhờ chuyến tàu này được không?",
			"choices": [
				[
					"Cô muốn đi đâu?",
					"Một nơi thật xa, nơi tôi có thể gặp lại người mình yêu."
				],
				[
					"Cô đợi ở đây lâu chưa?",
					"Lâu đến mức tôi suýt quên mất mình đang đợi ai rồi đấy."
				],
				[
					"Cô sống ở thị trấn này sao?",
					"Không. Tôi sống trong một ngôi làng nhỏ sâu trong rừng. Chắc anh chưa từng nghe đến đâu."
				]
			]
		},
		{
			"line": "Anh có thích nghe những câu chuyện kỳ lạ không?",
			"choices": [
				[
					"Cô nghĩ yêu quái có thật không?",
					"Ai biết được? Biết đâu anh đã từng gặp rồi mà chẳng nhận ra đấy.",
					true
				],
				[
					"Sao cô lại quan tâm đến chuyện đó?",
					"Tôi thích nghe con người kể về những thứ họ sợ. Thú vị lắm~",
					true
				],
				[
					"Cô từng gặp yêu quái chưa?",
					"Có chứ. Chúng thường không đáng sợ như lời đồn đâu."
				]
			]
		},
		{
			"line": "Anh có thích những cô gái đẹp không?",
			"choices": [
				[
					"Cô đang tự khen mình đấy à?",
					"Hì hì… Vậy anh thấy tôi nói có đúng không?",
					true
				],
				[
					"Tôi có thể tin tưởng cô không?",
					"Nếu tôi nói mình rất đáng tin, anh sẽ mở cửa ngay chứ?",
					true
				],
				[
					"Sao mắt cô lại có màu đỏ?",
					"Ồ? Anh nhìn kỹ đến thế cơ à? Những người trước đây chẳng mấy ai nhận ra đâu."
				]
			]
		}
	],
	"tuyet": [
		{
			"line": "Công tử… Ngài có thích nghe đàn không? Ta đang tranh thủ luyện tập một chút, hy vọng không làm phiền ngài.",
			"choices": [
				[
					"Cô là nhạc công sao?",
					"Đúng vậy. Ta thường biểu diễn ở các tửu lâu trong thành."
				],
				[
					"Sao giờ này cô lại đi một mình?",
					"Buổi diễn hôm nay kết thúc muộn quá. Những người khác đã về trước cả rồi."
				],
				[
					"Khúc nhạc vừa rồi tên là gì?",
					"Ta cũng không rõ nữa. Ta tình cờ nghe được trong một lần đến vùng núi phía Nam."
				]
			]
		},
		{
			"line": "Làm nghề này lâu rồi, ta cũng gặp không ít chuyện kỳ lạ.",
			"choices": [
				[
					"Chuyện kỳ lạ thế nào?",
					"Có lần ta đàn suốt buổi cho một vị khách. Đến khi tan tiệc, chủ quán lại bảo bàn ấy để trống cả đêm.",
					"sad"
				],
				[
					"Cô thường biểu diễn vào ban đêm sao?",
					"Ừm. Đôi khi đến tận canh ba vẫn có khách muốn nghe thêm vài khúc."
				],
				[
					"Cô từng đàn cho người đã khuất chưa?",
					"Có chứ. Thỉnh thoảng cũng có gia đình thuê ta đến đàn trong những buổi lễ tưởng niệm.",
					"sad"
				]
			]
		},
		{
			"line": "Công tử… Vừa rồi ngài có nghe thấy tiếng đàn nào khác không?",
			"choices": [
				[
					"Chẳng phải cô vừa đàn sao?",
					"Ta đã dừng lại được một lúc rồi mà.",
					"sad"
				],
				[
					"Ở đây còn nhạc công nào khác à?",
					"Ta cũng đang thắc mắc. Từ lúc đến đây, ta chưa gặp ai ngoài ngài."
				],
				[
					"Có khi chỉ là tiếng vọng thôi?",
					"Có lẽ vậy… Nhưng hình như người đó đàn sai mất một nốt.",
					"sad"
				]
			]
		}
	],
	"victoria": [
		{
			"line": "Ồ, xin chào. May quá, tôi cứ tưởng mình đã bỏ lỡ chuyến tàu cuối cùng rồi.",
			"choices": [
				[
					"Cô đang quan sát thứ gì vậy?",
					"Một vài dấu chân thôi. Trời vừa mưa nên chúng vẫn còn khá rõ."
				],
				[
					"Cô làm nghề gì?",
					"Thám tử tư. Phần lớn thời gian của tôi dành cho việc tìm kiếm những người không muốn bị tìm thấy.",
					"smile"
				],
				[
					"Sao cô lại đến nhà ga này?",
					"Tôi đang tìm một người. Có người nói đã nhìn thấy cô ấy ở gần đây."
				]
			]
		},
		{
			"line": "Anh đã nghe nói đến những vụ mất tích gần đây ở Whitechapel chưa?",
			"choices": [
				[
					"Cô biết gì về hung thủ?",
					"Rất cẩn thận, hiểu rõ những con phố quanh đây và dường như chẳng bao giờ phải vội vàng."
				],
				[
					"Cô từng gặp hung thủ chưa?",
					"Có lẽ rồi. Biết đâu chúng tôi còn từng ngồi uống trà cùng nhau.",
					"smile"
				],
				[
					"Cô đang điều tra vụ án đó sao?",
					"Ừm. Cảnh sát cho rằng hung thủ là một người đàn ông. Cá nhân tôi lại không nghĩ vậy."
				]
			]
		},
		{
			"line": "Anh nghĩ một người có thể che giấu bản chất thật của mình trong bao lâu?",
			"choices": [
				[
					"Cô đang nghi ngờ ai sao?",
					"Khá nhiều người. Tiếc là nghi ngờ một người và chứng minh được họ có tội là hai chuyện khác nhau."
				],
				[
					"Cô từng giết người chưa?",
					"Một câu hỏi khá bất lịch sự đấy. Nhưng nếu tôi trả lời là chưa, anh có tin không?",
					"smile"
				],
				[
					"Sao cô cứ nhìn tôi vậy?",
					"Xin lỗi. Tôi đang quan sát phản ứng của anh. Thói quen nghề nghiệp ấy mà.",
					"smile"
				]
			]
		}
	],
	"evelyn": [
		{
			"line": "Xin lỗi… Anh có biết chuyến tàu này còn chỗ không?",
			"choices": [
				[
					"Cô định đi đâu?",
					"Đến khu phía Đông London. Tôi có chút việc cần giải quyết."
				],
				[
					"Sao cô lại đi một mình vào giờ này?",
					"Tôi đã quen với những chuyến đi muộn. Thành phố ban đêm đôi khi yên tĩnh hơn ban ngày.",
					"smile"
				],
				[
					"Cô có vẻ đang vội?",
					"Một chút thôi. Có những việc nếu để quá lâu sẽ trở nên phiền phức."
				]
			]
		},
		{
			"line": "Anh có thường đi bộ qua những con phố vắng vào ban đêm không?",
			"choices": [
				[
					"Cô không sợ sao?",
					"Tôi nghĩ người ta thường sợ những thứ họ không hiểu.",
					"smile"
				],
				[
					"Cô có gặp chuyện gì không?",
					"Không có gì đáng kể. Chỉ là đôi khi có những người không biết nên dừng lại đúng lúc."
				],
				[
					"Cô đang giấu thứ gì trong túi?",
					"Một vài món đồ cá nhân thôi. Anh tò mò quá đấy.",
					"smile"
				]
			]
		},
		{
			"line": "Anh nghĩ một người có thể che giấu bản chất thật của mình trong bao lâu?",
			"choices": [
				[
					"Cô đang nói về ai?",
					"Một người mà tôi từng quen. Anh ta luôn nghĩ mình hiểu rõ người khác.",
					"smile"
				],
				[
					"Cô từng làm gì khiến mình hối hận chưa?",
					"Hối hận ư? Có những chuyện một khi đã xảy ra thì chẳng thể thay đổi được nữa."
				],
				[
					"Cô tin con người đáng sợ hơn ma quỷ không?",
					"Tất nhiên. Ít nhất ma quỷ không cần giả vờ mình là người tốt.",
					"smile"
				]
			]
		}
	]
}

const ARRIVAL := {
	"lien": "Dưới ánh trăng, một cô gái mặc áo dài trắng đứng bên đường đèo, hai tay nâng chiếc đèn hoa sen đang tỏa sáng.",
	"eleanor": "Một cô gái mặc đồng phục đường sắt nhìn đồng hồ quả quýt rồi mỉm cười với bạn.",
	"amelia": "Một cô gái áo trắng đứng cạnh bậc thềm. Ánh nến phản chiếu trên viên pha lê ở đầu trượng.",
	"agnes": "Dưới ô cửa kính màu, một nữ tu đang chắp tay cầu nguyện. Chuỗi hạt khẽ chạm vào bìa sách.",
	"yuki": "Một cô gái mặc kimono hồng đứng dưới mái hiên, hai tay ôm túi bánh giấy trước ngực.",
	"shiro": "Một cô gái mặc váy trắng đứng dưới mưa. Nước nhỏ xuống từ những lọn tóc che gần hết khuôn mặt cô.",
	"kuchi": "Một phụ nữ mặc áo khoác màu be đứng dưới ánh đèn sân ga. Cô liên tục chỉnh lại chiếc khẩu trang.",
	"dao": "Một cô gái mặc đạo phục đứng trên sân ga. Bên hông cô là một thanh kiếm và vài lá bùa vàng.",
	"hong": "Một nữ kiếm khách vận đồ đỏ đen đứng dưới ánh trăng. Đầu ngón tay cô còn vương chút máu.",
	"hy": "Kiệu hoa đã dừng bên sân ga. Dưới ánh đèn lồng, chỉ còn cô dâu đứng đợi.",
	"bach": "Một thiếu nữ tóc trắng đứng giữa con phố đèn lồng. Vừa bắt gặp ánh mắt bạn, cô đã mỉm cười.",
	"tuyet": "Dưới mái hiên, một cô gái áo xanh đang gảy đàn tỳ bà. Tiếng đàn bỗng ngắt giữa chừng.",
	"victoria": "Cô gái đội mũ kẻ ô cúi xuống quan sát nền sân ga. Thấy tàu dừng, cô đứng dậy, phủi nhẹ tay áo.",
	"evelyn": "Một cô gái đội mũ nồi, mặc áo choàng đen, đứng chờ một mình trên sân ga vắng."
}
const CLOSING := {
	"lien": ["Anh cho em đi cùng một đoạn được không ạ?"],
	"eleanor": ["Chúng ta đã nói chuyện khá lâu rồi. Anh không định để đoàn tàu tiếp tục trễ giờ đấy chứ?"],
	"yuki": [
		"Anh cho em lên tàu được không? Mẹ em chắc đang lo lắm rồi."
	],
	"shiro": [
		"Anh sẽ cho tôi đi cùng chứ? Tôi không muốn ở lại đây thêm nữa."
	],
	"kuchi": [
		"Tàu sắp đi rồi nhỉ? Anh cho tôi lên cùng được không?"
	],
	"dao": [
		"Nếu tiện, cho tôi đi cùng một đoạn được không?"
	],
	"hong": [
		"Thế nào? Anh còn định để tôi đứng đây đến sáng sao?"
	],
	"hy": [
		"Có lẽ ta nên tự mình đi tìm chàng. Công tử cho ta đi nhờ một đoạn được không?"
	],
	"bach": [
		"Chúng ta nói chuyện cũng khá lâu rồi. Anh không định mời tôi vào sao?"
	],
	"tuyet": [
		"Thôi, cũng muộn rồi. Công tử có thể cho ta đi cùng được không?"
	],
	"victoria": [
		"Có vẻ chúng ta đã nói chuyện hơi lâu rồi. Anh cho tôi lên tàu được không?"
	],
	"evelyn": [
		"Thế nào? Anh đã quyết định cho tôi lên tàu chưa?"
	]
}
const EVE_WELCOME := "Cảm ơn anh. Tôi không muốn phải đứng ngoài sân ga thêm nữa."
const EVE_ABOARD := ["Anh biết không… Người ta thường nhớ đến những kẻ sát nhân qua những gì họ đã làm.", "Nhưng ít ai tự hỏi… họ đã từng ngồi cạnh ai trước khi mọi chuyện xảy ra.", "Anh có vẻ là một người rất dễ tin người."]
const EVE_LAST := "Tôi lại không phải người tốt."
const HY_WELCOME := ["Thật sao? Đa tạ công tử. Hy vọng lần này ta có thể gặp được chàng."]
const HY_REFUSED := ["Vậy sao… Không sao đâu, ta hiểu mà.", "Có lẽ chỉ cần đợi thêm một lát nữa thôi."]
const HY_SIT := "Công tử… Thứ lỗi cho ta cứ nhìn ngài như vậy."
const HY_OPENING := ["Chỉ là… càng nhìn, ta càng cảm thấy ngài rất giống một người.", "Phu quân… Là chàng phải không?"]
const HY_QUIZ := [{"ask": "Chàng còn nhớ hôm nay là ngày gì không?", "right": 0, "choices": ["Ngày thành thân của chúng ta.", "Ngày đầu tiên chúng ta gặp nhau.", "Ngày ta rời khỏi nàng."], "good": "Chàng vẫn còn nhớ sao? Thiếp cứ tưởng chàng đã quên mất rồi.", "bad": "Vậy sao…? Nhưng thiếp đã mặc hỷ phục rồi mà."}, {"ask": "Đêm ấy, sau khi rời khỏi kiệu hoa, thiếp đã chờ chàng ở đâu?", "right": 1, "choices": ["Bên bờ sông.", "Trong phòng tân hôn.", "Trước cổng thành."], "good": "Đúng rồi… Thiếp đã ngồi đó, đợi đến khi đôi nến đỏ cháy hết.", "bad": "Không phải nơi đó… Chàng thử nhớ lại xem."}, {"ask": "Trước khi rời đi, chàng đã hứa điều gì?", "right": 2, "choices": ["Sẽ đưa nàng đến một nơi thật xa.", "Sẽ tặng nàng một chiếc trâm vàng.", "Sẽ không bao giờ bỏ nàng lại một mình."], "good": "Thiếp biết mà… chàng vẫn nhớ lời hứa ấy.", "bad": "Không… Đó không phải điều chàng đã hứa với thiếp."}]
const HY_PASS := 3
const HY_CALM := ["Cuối cùng… thiếp cũng không phải chờ đợi nữa."]
const HY_GIFT := "Đây là vật mẫu thân trao cho thiếp trước ngày thành thân. Chặng đường phía trước… chàng nhớ giữ gìn bản thân."
const HY_WRONG := "Chàng... không phải phu quân của thiếp."
const STORY_OPEN := {
	"shiro": [
		"Cảm ơn anh… Lâu lắm rồi mới có người chịu lắng nghe tôi.",
		"Bây giờ… anh có nghe thấy chưa?"
	],
	"bach": [
		"Quả nhiên anh rất tốt bụng. Trước đây cũng có một người đối xử tốt với tôi như vậy.",
		"Đáng tiếc… con người chẳng bao giờ giữ được lời hứa của mình.",
		"Anh sẽ ở lại với tôi chứ? Lần này… tôi sẽ không để ai rời đi nữa."
	]
}
const STORY_REFUSE := {
	"shiro": "Vậy sao… Cuối cùng vẫn chẳng có ai đến đón tôi.",
	"bach": "Ôi… Tôi cứ tưởng anh thích tôi cơ mà. Hay là anh đã nhận ra rồi?"
}
const CHARM_NAME := "Hồng Hỷ"
const CHARM_GOT := "Bạn nhận được Hồng Hỷ, bùa hộ mệnh: tự động chặn một đòn tấn công chí mạng, chỉ một lần."
const CHARM_USED := "Bùa Hồng Hỷ phát sáng, chặn đứng đòn chí mạng!"
## Câu nói khi được đón lên tàu, và cảnh hoặc câu nói khi bị bỏ lại
const BOARD_LINES := {
	"lien": ["Em cảm ơn anh nhiều lắm. Mong rằng chuyến đi của chúng ta sẽ bình an."],
	"amelia": ["Cảm ơn anh. Nếu có chuyện gì cần giúp đỡ, cứ gọi tôi nhé."],
	"yuki": [
		"Em cảm ơn anh! May mà vẫn còn chuyến này."
	],
	"dao": [
		"Đa tạ. Nếu phát hiện điều gì bất thường, tôi sẽ báo cho anh."
	],
	"hong": [
		"Anh thực sự không sợ tôi à? Thú vị thật…"
	],
	"tuyet": [
		"Đa tạ công tử. Ta sẽ tìm một chỗ ngồi, không làm phiền ngài đâu."
	],
	"victoria": [
		"Cảm ơn anh. Cuối cùng tôi cũng có thể ngồi nghỉ một lát.",
		"Đôi giày này thực sự không thích hợp để chạy khắp London."
	]
}
const LEFT_LINES := {"lien": "Ngọc Liên khẽ cúi đầu. Ánh đèn hoa sen nhỏ dần khi tàu rời đi.", "amelia": "Amelia quay về phía nhà nguyện. Ánh pha lê khuất dần sau cánh cửa.", "victoria": "Victoria khép sổ, lùi lại dưới ánh đèn."}
const LEFT_SAYS := {
	"lien": ["Dạ, em hiểu mà. Anh nhớ cẩn thận trên đường nhé."],
	"amelia": ["Không sao đâu. Tôi sẽ quay lại nhà nguyện nghỉ tạm vậy. Chúc anh thượng lộ bình an."],
	"yuki": [
		"Vậy ạ… Không sao đâu. Để em gọi mẹ đến đón vậy."
	],
	"dao": [
		"Được thôi. Tôi sẽ tìm đường khác.",
		"Có điều… đêm nay anh nên cẩn thận khi mở cửa."
	],
	"hong": [
		"Cũng phải. Ai lại tùy tiện cho một kẻ mang kiếm lên tàu chứ? Bảo trọng."
	],
	"tuyet": [
		"Vậy sao… Thật đáng tiếc. Xem ra đêm nay ta phải tìm một khách điếm rồi."
	],
	"victoria": [
		"Không muốn cho tôi lên sao? Được thôi, tôi không ép anh.",
		"Nếu gặp một cô gái mặc đồ đen ở ga London… hãy để ý xem cô ấy giấu gì trong túi."
	]
}
const VIC_CHANCE := 0.33
const AGNES_HINT := "Tôi nhớ địa chỉ ấy. Giáo đường đã bị niêm phong sau một vụ mất tích. Ai đã cho phép họ làm lễ trở lại?"
const VIC_REMARKS := ["Tôi nghĩ… chúng ta nên hỏi thêm vài câu.", "Anh thử hỏi xem tối nay cô ấy đã đi những đâu.", "Lạ thật. Cô ấy cứ nhìn về phía toa tàu của chúng ta."]
const ANNOUNCE := "Ga tiếp theo: %s. Tàu sắp vào ga."
## Lối vào riêng ở màn hình đầu: bắt đầu từ chặng của Diệp Hồng, Thanh Dao đã có sẵn trên tàu,
## và khi có cả hai người thì cú phối hợp chắc chắn xảy ra
## (trừ ga của Hỷ Nương: Thanh Dao không ra tay để xem trọn đoạn cô ấy lên tàu)
const SHORTCUT_GIRL := "hong"
const SHORTCUT_ABOARD := ["dao"]
const SHORTCUT_TEXT := "Vào thẳng chặng Diệp Hồng"
## Kỹ năng của Thanh Dao: nhiều ga cô ấy không ra tay; nếu có thì chọn ngẫu nhiên một trong hai
## warn: cảnh báo ở sân ga. seal: lá bùa giữ quái vật bất động vài giây (chưa cứu được người chơi).
const DAO_CHANCE := 0.33
const DAO_SKILLS := ["warn", "seal"]
const DAO_WARNING := "Khoan đã... người đó có gì đó không đúng."
const SEAL_TIME := 3.0
## Diệp Hồng: chỉ ra tay khi lá bùa ngẫu nhiên của Thanh Dao đã giữ quái vật lại, và cứu được
## người chơi. Lá bùa không xuất hiện, hoặc không có Thanh Dao, thì cô không dùng kỹ năng.
const HONG_DRAWS := "Diệp Hồng lập tức đứng dậy, rút kiếm."
const HONG_LINE := "Cuối cùng cũng chịu xuất hiện rồi sao?"
const HONG_SAVED := "Lưỡi kiếm chém trúng tà linh đang bị lá bùa ghim chặt. Nó gào lên, tan vào bóng đêm. Bạn thoát chết!"
## Kuchisake-onna trong toa tàu (kịch bản của chủ dự án)
const KUCHI_ABOARD := ["Cảm ơn anh đã cho tôi lên.", "Anh nhìn kỹ nhé.", "Vậy… bây giờ thì sao?", "Tôi đẹp chứ?"]
const KUCHI_REFUSED := "Vậy sao… Thật đáng tiếc."
const SHIRO_STARE := ["Anh vẫn ở đó chứ?", "Tôi cứ tưởng anh cũng đi rồi."]
const STARE_TIME := 6.0

static func agnes_hint(victoria_aboard: bool, roll: float) -> bool:
	return victoria_aboard and roll < VIC_CHANCE
