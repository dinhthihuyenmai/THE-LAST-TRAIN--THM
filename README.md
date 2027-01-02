# The Last Train

Game kinh dị nhẹ góc nhìn thứ nhất: bạn lái chuyến tàu đêm và quyết định mở cửa cho ai. Làm bằng Godot 4.7, chạy trên web.

## Các chặng

Story Mode gồm 14 chặng:

1. Yuki
2. Sadako
3. Kuchisake-onna
4. Thanh Dao — Ga Trấn Cổ
5. Diệp Hồng — Ga Nguyệt Dạ
6. Mộ Dung Tuyết — Ga Cầm Âm
7. Hỷ Nương — Ga Song Hỷ
8. Bạch Linh — Ga Phố Đèn Lồng
9. Victoria — Ga Whitechapel
10. Amelia Everly — Ga Thánh Đường
11. Sister Agnes — Ga Thánh Đường (lần trở lại)
12. Evelyn — Ga London
13. Eleanor — Ga Hoàng Hôn
14. Ngọc Liên — Ga Đồi Thông, Việt Nam

Victoria có thể nhận xét về lời khai của Agnes nếu đang trên tàu. Hỏi lại không tăng cơ hội nhận gợi ý. Khi thua, bạn có thể chơi lại ngay tại ga đó.

Có thể cứu 7 hành khách. An Hồn Khúc có 15% cơ hội giúp oan hồn bình tâm (33% với Hỷ Nương). Thánh Quang Thanh Tẩy có 20% cơ hội trục xuất tà linh (33% với quỷ do Agnes triệu hồi), chỉ tiêu lượt khi Amelia thực sự ra tay. Các kỹ năng xét độc lập và dừng sau lần cứu thành công đầu tiên: Tuyết, Thanh Dao và Diệp Hồng, Amelia, rồi Hồng Hỷ.

Kiểm thử sau khi nhập dự án: `godot --headless --script tests/story_defense.gd` và `godot --headless --script tests/agnes_story.gd`.

## Chơi và sửa

- Mở thư mục này bằng Godot 4.7 (Import > `project.godot`) rồi bấm F5.
- `scripts/data.gd`: các lượt trò chuyện (`DIALOGS`), manh mối, số quái vật ở mỗi chặng.
- `scripts/main.gd`: vòng chơi. `scripts/girl.gd`: nhân vật (gió, chớp mắt, biến hình). `scripts/station_view.gd`: cảnh nhà ga và cửa tàu. `scripts/hud.gd`: chữ và nút bấm.
- `scripts/ride_view.gd`: trong toa lúc tàu chạy (`car`), nhìn ra cửa trong đêm mưa (`night`), trời sáng ở đoạn kết (`dawn`).
- `assets/characters/<tên>/`: ảnh `idle`, `blink`, `smile`, `monster`, `scare`. Thay ảnh cùng tên, cùng kích thước là đổi được nhân vật.
- `assets/scenery/`: ảnh nền nhà ga, khung cửa và ba cảnh trong toa. `ride_car_mask.png` đánh dấu phần kính cửa sổ của ảnh toa tàu.

## Đưa lên web

- `web/` là bản đã xuất sẵn. Render đọc `render.yaml` và phục vụ thẳng thư mục này, không cần bước build.
- Sau khi sửa game: chạy `GODOT=/đường/dẫn/godot shell/build.sh`, rồi chép `build/web/*` vào `web/` và commit.

## Giấy phép phông chữ

Be Vietnam Pro và Playfair Display dùng giấy phép SIL OFL (xem `OFL.txt` trong thư mục phông chữ).

## Ngọc Liên — chặng cuối
- Sau Eleanor, tàu đi qua làng quê Việt Nam dưới trăng, dừng tại Ga Đồi Thông, rồi đón bình minh. Ngọc Liên là linh hồn thiện ý.
- Ba nền WebP 1152×648 đã được giảm chi tiết nhẹ, giữ nguyên ảnh biểu cảm nhân vật.
- Lưu Hồn Đăng: mã quy tắc trong `scripts/luu_hon_dang.gd` cho hệ thống HP đường hầm. Một lần mỗi đường hầm, bảo vệ 3 giây, hồi 5 HP ngay và 5 HP sau 15 giây nếu sống; bản giả có hiệu lực không hoàn chỉnh hoặc phá hoại. Amelia có 2 lần Thánh Quang Trị Liệu trong thiết kế chiến đấu đường hầm. Story Mode hiện tại chưa có vòng chiến đấu HP, nên quy tắc mới chưa được gọi bởi StoryDefense.
- Kiểm thử quy tắc và thứ tự chặng: `godot --headless --script tests/ngoc_lien_skill.gd`.
