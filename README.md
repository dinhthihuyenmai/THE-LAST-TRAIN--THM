# The Last Train

Game kinh dị nhẹ góc nhìn thứ nhất: bạn lái chuyến tàu đêm và quyết định mở cửa cho ai. Làm bằng Godot 4.7, chạy trên web.

## Các chặng

1. Yuki (con người), 2. Sadako, 3. Kuchisake-onna, 4. Thanh Dao (con người, đạo sĩ), 5. Diệp Hồng (con người, săn yêu quái), 6. Hỷ Nương (cô dâu ma), 7. Bạch Linh (hồ ly tinh), 8. Mộ Dung Tuyết (con người, nhạc công), 9. Victoria (con người, thám tử), 10. Evelyn (con người, kẻ sát nhân).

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
