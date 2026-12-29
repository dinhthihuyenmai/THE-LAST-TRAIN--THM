# The Last Train

Game kinh dị nhẹ góc nhìn thứ nhất: bạn lái chuyến tàu đêm và quyết định mở cửa cho ai. Làm bằng Godot 4.7, chạy trên web.

## Chơi và sửa

- Mở thư mục này bằng Godot 4.7 (Import > `project.godot`) rồi bấm F5.
- `scripts/data.gd`: lời thoại, manh mối, số quái vật ở mỗi chặng.
- `scripts/main.gd`: vòng chơi. `scripts/girl.gd`: nhân vật (gió, chớp mắt, biến hình). `scripts/station_view.gd`: cảnh nhà ga và cửa tàu. `scripts/hud.gd`: chữ và nút bấm.
- `scripts/train_car.gd`, `scripts/outside.gd`: toa tàu và phong cảnh 3D khi tàu chạy.
- `assets/characters/<tên>/`: ảnh `idle`, `blink`, `monster`, `scare`. Thay ảnh cùng tên, cùng kích thước là đổi được nhân vật.
- `assets/scenery/`: ảnh nền nhà ga và khung cửa toa tàu.

## Đưa lên web

- `web/` là bản đã xuất sẵn. Render đọc `render.yaml` và phục vụ thẳng thư mục này, không cần bước build.
- Sau khi sửa game: chạy `GODOT=/đường/dẫn/godot shell/build.sh`, rồi chép `build/web/*` vào `web/` và commit.

## Giấy phép phông chữ

Be Vietnam Pro và Playfair Display dùng giấy phép SIL OFL (xem `OFL.txt` trong thư mục phông chữ).
