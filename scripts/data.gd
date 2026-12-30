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
	# Chặng 6: Hỷ Nương, cô dâu ma. Lên tàu rồi mới hỏi 3 câu; đúng từ 2 câu thì tặng bùa Hồng Hỷ
	{"girls": ["hy"], "min_monsters": 1, "max_monsters": 1, "clues": 3, "station": "lantern", "name": "Ga Song Hỷ",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 7: Bạch Linh, hồ ly tinh giả dạng mỹ nữ, luôn là quái vật
	{"girls": ["bach"], "min_monsters": 1, "max_monsters": 1, "clues": 3, "station": "lantern", "name": "Ga Phố Đèn Lồng",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 8: Mộ Dung Tuyết, nhạc công ôm đàn (người thật), sân ga cùng nền với Thanh Dao
	{"girls": ["tuyet"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "village", "name": "Ga Cầm Âm",
		"night": "china_night", "dawn": "china_day"},
	# Chặng 9: Victoria, thám tử (người thật), chặng đầu của vùng châu Âu
	{"girls": ["victoria"], "min_monsters": 0, "max_monsters": 0, "clues": 0, "station": "london", "name": "Ga Whitechapel",
		"day": "europe_day", "night": "europe_night",
		"day_line": "Nắng chiều đổ vàng trên mặt kênh. Tàu băng qua một thành phố cổ của châu Âu...",
		"night_line": "Màn đêm lại buông xuống. Ánh đèn từ những ngôi nhà gạch soi bóng dưới dòng kênh."},
	# Chặng 10: Evelyn ở London. Là người thật nhưng là kẻ sát nhân: lên tàu là ra tay, bùa của Thanh Dao vô dụng
	{"girls": ["evelyn"], "min_monsters": 1, "max_monsters": 1, "clues": 2, "station": "london", "name": "Ga London",
		"night": "europe_night", "dawn": "europe_day",
		"night_line": "Thành phố chìm vào bóng tối. Chỉ còn vài ô cửa sổ sáng đèn bên dòng kênh."},
]

const NAMES := {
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
const REAL_NAMES := {"yuki": "Yuki", "dao": "Thanh Dao", "shiro": "Sadako", "kuchi": "Kuchisake-onna", "bach": "Hồ ly tinh Bạch Linh", "hong": "Diệp Hồng", "hy": "Cô dâu ma Hỷ Nương", "tuyet": "Mộ Dung Tuyết", "victoria": "Victoria", "evelyn": "Evelyn"}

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
	"cold": "không cảm nhận được cái lạnh",
	"mask": "luôn che giấu khuôn mặt",
	"beauty": "ám ảnh với vẻ đẹp của mình",
	"forgot": "quên mất mình đang đợi ai",
	"fox": "thích thú khi nhắc tới yêu quái",
	"red_eyes": "đôi mắt màu đỏ",
	"bride": "mặc đồ cưới đứng đợi một mình giữa đêm",
	"face": "không tả nổi khuôn mặt vị hôn phu",
	"waiting": "chờ mãi một người không đến",
	"pocket": "giấu thứ gì đó trong túi",
	"nature": "cứ nhắc tới việc che giấu bản chất thật",
}

## Trò chuyện 3 lượt (kịch bản của chủ dự án). Mỗi lượt:
## ask: câu người chơi hỏi trước (nếu có), whistle: kéo còi khi hỏi,
## clue: điều người chơi nhận ra sau câu trả lời (nếu có)
## line: câu cô ấy nói, choices: [câu người chơi chọn, câu cô ấy đáp, biểu cảm: true là ảnh "smile", hoặc tên ảnh]
const DIALOGS := {
	"victoria": [
		{"line": "Cho tôi lên tàu được không?", "choices": [
			["Cô đang quan sát thứ gì vậy?", "Một vài dấu vết thôi. Có những thứ mắt thường rất dễ bỏ qua."],
			["Cô làm nghề gì?", "Thám tử. Tôi chuyên tìm kiếm những người... không muốn bị tìm thấy.", "smile"],
			["Sao cô lại đến nhà ga này?", "Tôi đang tìm một người. Đáng tiếc là lần nào đến đây, tôi cũng chỉ tìm thấy những dấu vết còn sót lại."],
		]},
		{"line": "Anh đã nghe về những vụ mất tích gần đây ở Whitechapel chưa?", "choices": [
			["Cô biết gì về hung thủ?", "Hắn rất cẩn thận. Không để lại nhiều dấu vết, cũng chẳng bao giờ để ai nhìn thấy rõ mặt."],
			["Cô đã từng gặp hắn chưa?", "Có thể rồi. Nhưng nếu tôi thực sự gặp hắn, có lẽ anh sẽ không còn được nghe tôi kể chuyện này.", "smile"],
			["Tại sao cô lại cầm kính lúp?", "Để tìm những thứ người khác không nhìn thấy. Đôi khi, một vết máu nhỏ cũng có thể kể rất nhiều chuyện."],
		]},
		{"line": "Anh có nghĩ rằng một người có thể trở thành hung thủ mà không ai nhận ra không?", "choices": [
			["Cô đang nghi ngờ ai sao?", "Tôi từng nghi ngờ rất nhiều người. Nhưng điều thú vị là... những kẻ đáng nghi nhất đôi khi lại tỏ ra vô hại nhất."],
			["Cô có từng giết người chưa?", "Một câu hỏi khá bất lịch sự đấy. Nhưng nếu tôi trả lời là chưa, anh có tin không?", "smile"],
			["Tại sao cô cứ nhìn tôi?", "Xin lỗi. Tôi chỉ đang quan sát cách anh phản ứng. Anh biết đấy, thói quen nghề nghiệp.", "smile"],
		]},
	],
	"evelyn": [
		{"line": "Xin lỗi... anh có biết chuyến tàu này còn chỗ không?", "choices": [
			["Cô định đi đâu?", "Đến khu phía Đông London. Tôi có chút việc cần giải quyết."],
			["Sao cô lại đi một mình vào giờ này?", "Tôi đã quen với những chuyến đi muộn. Thành phố ban đêm đôi khi yên tĩnh hơn ban ngày.", "smile"],
			["Cô có vẻ đang vội?", "Một chút thôi. Có những việc nếu để quá lâu sẽ trở nên phiền phức."],
		]},
		{"line": "Anh có thường đi bộ qua những con phố vắng vào ban đêm không?", "choices": [
			["Cô không sợ sao?", "Tôi nghĩ người ta thường sợ những thứ họ không hiểu.", "smile"],
			["Cô có gặp chuyện gì không?", "Không có gì đáng kể. Chỉ là đôi khi có những người không biết nên dừng lại đúng lúc."],
			["Cô đang giấu thứ gì trong túi?", "Một vài món đồ cá nhân thôi. Anh tò mò quá đấy.", "smile"],
		]},
		{"line": "Anh nghĩ một người có thể che giấu bản chất thật của mình trong bao lâu?", "choices": [
			["Cô đang nói về ai?", "Một người mà tôi từng quen. Anh ta luôn nghĩ mình hiểu rõ người khác.", "smile"],
			["Cô có từng làm điều gì khiến mình hối hận không?", "Hối hận ư? Có những chuyện một khi đã xảy ra thì chẳng thể thay đổi được nữa."],
			["Cô có tin con người đáng sợ hơn ma quỷ không?", "Tất nhiên. Ít nhất ma quỷ không cần giả vờ mình là người tốt.", "smile"],
		]},
	],
	"tuyet": [
		{"line": "Công tử... ngài có thích nghe nhạc không? Đêm nay yên tĩnh quá, ta vừa hay muốn tìm người nghe thử một khúc nhạc.", "choices": [
			["Cô là nhạc công sao?", "Đúng vậy. Ta thường biểu diễn ở các tửu lâu trong thành. Có lẽ công tử từng nghe qua tiếng đàn của ta."],
			["Sao cô lại đi một mình vào giờ này?", "Ta vừa kết thúc buổi biểu diễn. Người quen đều đã về trước, chỉ còn ta phải tự mình trở về.", "sad"],
			["Khúc nhạc vừa rồi là gì?", "Một khúc nhạc dành cho người đang đợi ai đó... Ta nghĩ đêm nay có lẽ rất hợp để chơi nó.", "sad"],
		]},
		{"line": "Người ta thường nói, tiếng đàn có thể kể thay những điều mà lời nói không thể diễn đạt. Công tử có tin như vậy không?", "choices": [
			["Cô thường chơi nhạc cho ai nghe?", "Cho những vị khách ở tửu lâu, đôi khi là những người khách chỉ ghé qua một lần rồi không bao giờ trở lại."],
			["Cô có từng chơi nhạc cho người đã khuất không?", "Có chứ... À, ý ta là trong những buổi lễ tưởng niệm. Người sống đôi khi cũng cần một khúc nhạc để nhớ về người đã mất.", "sad"],
			["Sao cô cứ nhìn về phía đường ray?", "Ta đang đợi một người. Chàng từng nói rằng chỉ cần nghe thấy tiếng đàn của ta, chàng sẽ tìm được đường trở về.", "sad"],
		]},
		{"mood": "sad", "line": "Công tử, nếu một người đã lâu không trở về, liệu tiếng đàn có thể đưa người ấy quay lại không?", "choices": [
			["Người cô đang đợi là ai?", "Là một người bạn cũ. Chúng ta đã hứa sẽ cùng nhau đi đến một nơi rất xa.", "sad"],
			["Cô có chắc người đó sẽ đến không?", "Ta không chắc... nhưng ta vẫn muốn giữ lời hứa của mình.", "sad"],
			["Nếu người đó không còn sống thì sao?", "Vậy thì... ít nhất ta cũng muốn chơi cho người ấy nghe khúc nhạc cuối cùng.", "sad"],
		]},
	],
	"yuki": [
		{"line": "Xin lỗi... đây có phải chuyến tàu cuối cùng trong đêm không?", "choices": [
			["Đúng rồi. Cô định đi đâu?", "Tôi muốn về nhà... hôm nay tôi về muộn quá.", "sad"],
			["Cô đã đợi ở đây lâu chưa?", "Khoảng hơn nửa tiếng rồi. May mà cuối cùng cũng có tàu."],
			["Sao cô lại đi một mình vào giờ này?", "Tôi quen đi một mình rồi. Nhà tôi cũng không xa lắm."]]},
		{"mood": "sad", "line": "Anh có thể cho tôi lên tàu được không? Trời lạnh quá...", "choices": [
			["Cô không mang ô sao?", "Tôi để quên ở cửa hàng mất rồi...", "sad"],
			["Cô có ai đang đợi ở nhà không?", "Có. Mẹ tôi chắc đang lo lắm.", "sad"],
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
	"hong": [
		{"line": "Anh cũng đang đợi chuyến tàu cuối cùng sao? Thật trùng hợp.",
			"clue": "Cô có vẻ đang trốn tránh hoặc chờ đợi một thứ gì đó.", "choices": [
			["Cô định đi đâu?", "Đến một nơi mà đáng lẽ tôi không nên quay lại."],
			["Cô đã đợi lâu chưa?", "Không lâu lắm... tôi đã quen với việc chờ đợi rồi."],
			["Sao cô lại mang kiếm?", "Để phòng khi có thứ gì đó đến tìm tôi trong đêm.", true]]},
		{"line": "Đêm nay yên tĩnh thật. Anh không thấy có gì kỳ lạ sao?",
			"clue": "Cô biết những thứ người bình thường không thể nghe hoặc nhìn thấy.", "choices": [
			["Cô đang sợ thứ gì à?", "Sợ ư? Có lẽ thứ nên sợ không phải là tôi.", true],
			["Tay cô có vết máu kìa?", "À... máu của thứ khác thôi. Anh không cần bận tâm."],
			["Cô có nghe thấy tiếng gì không?", "Có. Chúng đang gọi tên tôi... nhưng tôi không định trả lời.", true]]},
		{"line": "Anh có nghĩ một con quái vật có thể sống giữa con người mà không bị phát hiện không?", "choices": [
			["Cô có phải quái vật không?", "Nếu tôi nói không, anh sẽ tin chứ?"],
			["Tại sao cô lại biết nhiều về yêu quái?", "Vì tôi đã dành cả đời để tìm kiếm chúng... và đôi khi, chúng cũng tìm kiếm tôi."],
			["Thanh kiếm của cô dùng để giết ai?", "Những kẻ không còn xứng đáng được gọi là con người.", true]]},
	],
	"hy": [
		{"line": "Xin lỗi công tử... cho ta hỏi, chuyến tàu này có đi qua thành phía trước không?", "choices": [
			["Cô định đến thành phía trước sao?", "Ừm, ta có một người quen đang sống ở đó. Ta muốn đến gặp chàng ấy."],
			["Sao cô lại mặc trang phục đẹp như vậy?", "Hôm nay là ngày đặc biệt đối với ta. Ta vừa tham dự một lễ cưới."],
			["Cô đang đợi ai à?", "Ta đang đợi vị hôn phu. Chàng ấy nói sẽ đến đón ta, nhưng có lẽ đã bị chuyện gì đó giữ chân.", "cry"]]},
		{"line": "Công tử có thường xuyên đi tàu vào ban đêm không? Ta không quen đi xa một mình lắm.", "choices": [
			["Cô đã đợi lâu chưa?", "Khoảng một lúc rồi. Nhưng không sao, ta đã quen với việc chờ chàng ấy.", "cry"],
			["Cô không lo vị hôn phu đến muộn sao?", "Có một chút... nhưng chàng ấy là người rất giữ lời. Ta tin chàng sẽ đến.", "cry"],
			["Cô có người thân đi cùng không?", "Gia đình ta đã về trước rồi. Ta muốn tự mình gặp chàng ấy."]]},
		{"line": "Thật ra... ta hơi phân vân. Nếu công tử là ta, công tử có nên tiếp tục chờ một người đã đến muộn không?", "choices": [
			["Cô có thể gọi điện cho chàng ấy không?", "Ta không mang theo điện thoại. Với lại, chàng ấy biết ta sẽ đợi ở đây."],
			["Cô có nhớ chàng ấy trông như thế nào không?", "Đương nhiên rồi! Chàng có dáng người cao, giọng nói rất ấm áp... Chỉ là ta hơi khó diễn tả khuôn mặt của chàng."],
			["Nếu chàng ấy không đến thì sao?", "Vậy có lẽ ta sẽ phải tự mình tìm chàng. Ta không muốn bỏ lỡ ngày hôm nay.", "cry"]]},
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
	"victoria": "Một cô gái mặc áo choàng nâu đang soi kính lúp, như thể tìm kiếm thứ gì đó trên sân ga.",
	"evelyn": "Một cô gái đội mũ vải, mặc áo choàng đen, đứng chờ một mình trên sân ga vắng.",
	"tuyet": "Tiếng đàn văng vẳng trong đêm. Một cô gái ôm đàn đứng dưới tán hoa.",
	"yuki": "Một cô gái đang chờ tàu. Hãy hỏi chuyện và quan sát kỹ trước khi mở cửa.",
	"dao": "Một nữ đạo sĩ cầm kiếm đang đứng chờ dưới tán hoa.",
	"hong": "Một cô gái mặc đồ đen đỏ đứng đợi trong đêm, tay cầm thanh kiếm lạ.",
	"hy": "Một cô dâu đội khăn hỷ đỏ đứng đợi một mình giữa phố đèn lồng.",
	"bach": "Một mỹ nữ tóc trắng đứng giữa phố đèn lồng, khẽ mỉm cười với bạn.",
	"shiro": "Một cô gái váy trắng đứng bất động ở cuối sân ga. Tóc che gần hết khuôn mặt.",
	"kuchi": "Một cô gái đeo khẩu trang, mặc áo khoác dài, đứng một mình trước nhà ga.",
}
## Sau lượt cuối, cô ấy tự xin lên tàu
const CLOSING := {"dao": ["Tôi muốn đi cùng chuyến tàu này.", "Anh có thể cho tôi lên được không?"],
	"kuchi": ["Tàu sắp đi rồi...", "Anh có thể cho tôi lên cùng được không?"]}
## Evelyn (kịch bản của chủ dự án)
const EVE_WELCOME := "Cảm ơn anh. Tôi không muốn phải đứng ngoài sân ga thêm nữa."
const EVE_ABOARD := ["Anh biết không... người ta thường nhớ đến những kẻ sát nhân qua những gì họ đã làm.",
	"Nhưng ít ai tự hỏi... họ đã từng ngồi cạnh ai trước khi mọi chuyện xảy ra.",
	"Anh có vẻ là một người rất dễ tin người."]
const EVE_LAST := "Thật đáng tiếc... tôi lại không phải người tốt."
## Hỷ Nương (kịch bản của chủ dự án)
const HY_WELCOME := ["Thật sao? Công tử tốt bụng quá. Cảm ơn công tử đã cho ta đi nhờ.",
	"Ta hy vọng... chuyến đi này sẽ giúp ta gặp lại người mình đang chờ."]
const HY_REFUSED := ["Vậy sao... không sao đâu, ta hiểu mà.",
	"Cảm ơn công tử đã dành thời gian trò chuyện với ta. Chúc công tử thượng lộ bình an."]
const HY_SIT := "Công tử... chàng có thể ngồi lại đây với thiếp một lát không?"
const HY_OPENING := ["Cảm ơn công tử đã cho ta đi nhờ.",
	"Nhưng... nhìn công tử, ta lại có cảm giác chúng ta đã từng gặp nhau.",
	"Hay là... chàng vẫn còn nhớ những chuyện trước đây?"]
## right: thứ tự đáp án đúng (0 là A). good, bad: câu cô ấy nói khi đúng, khi sai
const HY_QUIZ := [
	{"ask": "Chàng còn nhớ hôm nay là ngày gì không?", "right": 0,
		"choices": ["Ngày thành thân của chúng ta.", "Ngày đầu tiên chúng ta gặp nhau.", "Ngày chàng rời khỏi thiếp."],
		"good": "Chàng vẫn còn nhớ sao? Thiếp cứ tưởng chàng đã quên mất rồi.",
		"bad": "Ồ... vậy sao? Có lẽ thiếp đã nhớ nhầm."},
	{"ask": "Vậy chàng còn nhớ đêm tân hôn, thiếp đã chờ chàng ở đâu không?", "right": 1,
		"choices": ["Bên bờ sông.", "Trong phòng tân hôn.", "Trước cổng thành."],
		"good": "Đúng rồi... đêm ấy thiếp đã đợi chàng rất lâu.",
		"bad": "Không phải nơi đó... chàng thật sự không nhớ sao?"},
	{"ask": "Trước khi rời đi, chàng đã hứa với thiếp điều gì?", "right": 2,
		"choices": ["Sẽ đưa thiếp đến một nơi thật xa.", "Sẽ tặng thiếp một chiếc trâm vàng.", "Sẽ không bao giờ rời bỏ thiếp."],
		"good": "Thiếp biết mà... chàng vẫn nhớ lời hứa ấy.", "bad": ""},
]
const HY_PASS := 2  # đúng từ bấy nhiêu câu thì được tặng bùa
const HY_CALM := ["Cuối cùng... thiếp cũng không phải chờ đợi nữa.",
	"Chàng vẫn nhớ tất cả... thiếp không còn gì phải lo lắng nữa."]
const HY_GIFT := "Đây là vật mẹ đã trao cho thiếp trước ngày thành thân. Thiếp muốn gửi nó cho chàng."
const HY_WRONG := "Chàng... không phải phu quân của thiếp."
## Bùa Hồng Hỷ: tự động chặn một đòn chí mạng, dùng một lần rồi biến mất
const CHARM_NAME := "Hồng Hỷ"
const CHARM_GOT := "Bạn nhận được Hồng Hỷ, bùa hộ mệnh: tự động chặn một đòn tấn công chí mạng, chỉ một lần."
const CHARM_USED := "Bùa Hồng Hỷ phát sáng, chặn đứng đòn chí mạng!"
## Câu nói khi được đón lên tàu, và cảnh hoặc câu nói khi bị bỏ lại
const BOARD_LINES := {
	"victoria": ["Cảm ơn anh. Tôi nghĩ mình sẽ nghỉ ngơi một chút."],
	"tuyet": ["Cảm ơn công tử đã cho ta đi cùng."],
	"yuki": ["Cảm ơn anh đã cho tôi lên tàu."],
	"dao": ["Cảm ơn anh. Tôi sẽ giúp anh nếu gặp phải tà vật."],
	"hong": ["Anh thực sự không sợ tôi sao?", "Thú vị thật..."],
}
const LEFT_LINES := {
	"victoria": "Tàu rời ga. Victoria nâng kính lúp lên, lặng lẽ dõi theo toa tàu của bạn.",
	"dao": "Thanh Dao bình tĩnh gật đầu, tiếp tục tìm cách rời khỏi nhà ga.",
	"tuyet": "Tàu rời ga. Sau lưng bạn, tiếng đàn lại cất lên, như đang gọi ai đó quay về.",
}
const LEFT_SAYS := {
	"hong": ["Tôi không có thói quen ép buộc người khác."],
	"victoria": ["Không muốn cho tôi lên sao? Được thôi, tôi không ép anh.",
		"Nhưng hãy nhớ... đừng vội kết luận ai đó vô tội chỉ vì họ trông có vẻ tử tế."],
}
## Trực Giác Thám Tử của Victoria: khi có hành khách đáng ngờ, đôi khi cô buông một nhận xét,
## không hề xác nhận người đó là quái vật hay con người
const VIC_CHANCE := 0.33
const VIC_REMARKS := ["Cô ấy có vẻ rất quen thuộc với nơi này nhỉ?",
	"Tôi cứ cảm thấy mình đã bỏ sót một chi tiết nào đó.",
	"Đừng vội vàng. Đôi khi điều quan trọng nhất lại nằm ở những thứ rất nhỏ."]
## Loa báo trước khi vào ga của vùng đất mới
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
