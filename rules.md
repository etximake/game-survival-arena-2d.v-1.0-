# Survival Arena 2D - Game Design & Development Guide
**Dành cho Godot 4.5 | Hệ thống sản xuất Video Batch-Driven (Resource-based)**
**Phiên bản:** 1.4 (Tối ưu cho Quy trình Quay màn hình OBS)
**Ngày cập nhật:** 12/03/2026
**Mục tiêu:** 1 Scene duy nhất + N kịch bản (Resource) → OBS Auto-Record.

---

## 1. Mục tiêu cuối cùng
- **Kiến trúc:** Data-driven (100% Resource). Tách biệt hoàn toàn giữa Logic (Scene) và Dữ liệu (Theme).
- **Video:** Raw physics 1080×1920 (9:16) @ 60 fps.
- **Quy trình:** Godot nạp Resource → Gửi tín hiệu Start OBS → Chạy Physics → Kết thúc & Stop OBS.

## 2. Luật chơi (Core Physics)
- 15–30 bi di chuyển tự do (`RigidBody2D`).
- Chạm bẫy (`Area2D`) → `queue_free()`.
- Boundary thu nhỏ theo thông số từ `ArenaResource` (Dùng `Tween` để nội suy mượt mà).
- Bi còn lại cuối cùng thắng → Gửi tín hiệu dừng quay.

## 3. Module (Kiến trúc tối ưu)

### Module 1: Core – GameManager (Autoload)
- `autoloads/game_manager.gd`
- Quản lý hàng đợi: Nhận danh sách `Array[ArenaResource]`.
- Logic Batch: Tự động chuyển Resource tiếp theo sau khi OBS đã lưu file cũ thành công.

### Module 2: Arena (Main Scene duy nhất)
- `arena/arena.tscn`
- Chứa `CanvasModulate` để đổi màu toàn không gian dựa trên Resource.
- Chứa `Environment2D` (Bật Glow) để tạo hiệu ứng ánh sáng Neon mà không cần Texture.

### Module 3: Ball System (Multi-Visual)
- **Visual Logic:** Hỗ trợ 2 chế độ:
  1. **Color Mode:** Dùng Sprite trắng + Modulate màu (Tối ưu cho ASMR).
  2. **Brand Mode:** Dùng Texture ảnh Logo (Tối ưu cho Viral Battle).
- **Resource Data:** `ArenaResource` chứa mảng `ball_textures` hoặc `ball_colors`.

### Module 4: Trap System (Resource-Inject)
- `traps/trap_base.gd`: Nhận dữ liệu từ `trap_data_list` (Array of Resources) để tự động tạo (Spawn) bẫy khi vào màn.
- Sử dụng `Polygon2D` để vẽ bẫy từ code, giúp thay đổi hình dạng bẫy tức thì mà không cần asset.

### Module 5: Debug & OBS Control (Minimalist)
- **Overlay:** Chỉ hiện tên Resource hiện tại để bạn dễ quản lý file khi xem lại trong folder OBS.
- **Clean Mode:** Tự động ẩn toàn bộ UI khi GameManager gửi lệnh quay.

### Module 6: OBS Integration (Thay thế VideoExporter)
- `autoloads/obs_controller.gd`
- Sử dụng lệnh hệ thống (`OS.execute`) hoặc giả lập phím tắt (Hotkey) để:
  - Bắt đầu quay (VD: Phím `F10`).
  - Dừng quay (VD: Phím `F11`).
- Đảm bảo có khoảng trễ (Delay) 1s sau khi bắt đầu quay để OBS kịp bắt khung hình.

### Module 7: Resource Management
- **Thư mục:** `resources/themes/` và `resources/traps/`.
- Mỗi kịch bản video là 1 file `.tres` chứa: `Colors`, `Gravity`, `Trap_Layout`, `Shrink_Speed`.

---

## 4. Cấu trúc thư mục chuẩn
Survival_Arena_2D/
├── autoloads/          # game_manager.gd, obs_controller.gd
├── arena/              # arena.tscn (Scene gốc tích hợp WorldEnvironment)
├── objects/            # ball.tscn
├── traps/              # trap_base.gd + các loại trap_resource.gd
├── resources/          # Danh sách file .tres (Kịch bản video)
├── debug/              # debug_overlay.tscn
└── project.godot

---

## 5. Arena Themes (Data-Driven Resources)
*Lưu ý: Bạn chỉ cần tạo file .tres và chỉnh màu, không cần vẽ.*

| # | Tên Resource | Cấu hình dữ liệu | Vibe mục tiêu |
|---|----------------------|---------------------------|-----------------|
| 1 | `neon_void.tres` | BG: Black, Border: Cyan, Glow: 2.0 | High-Tech |
| 2 | `lava_hell.tres` | BG: Dark Red, Border: Orange, Gravity: 1.5 | Căng thẳng |
| 3 | `zen_garden.tres` | BG: Soft White, Border: Grey, Speed: 0.8 | Thư giãn |
| 4 | `cyber_pink.tres` | BG: Purple, Border: Pink, Glow: 3.0 | Viral/Trendy |

---

## 6. Quy tắc tối ưu hiệu năng cho Quay màn hình
- **Sync:** Bật `V-Sync` trong Project Settings để khớp với tần số quét của OBS (60fps), tránh tình trạng xé hình (tearing).
- **Physics:** Đặt `Physics Ticks Per Second` lên 120 (gấp đôi fps quay) để vật lý cực kỳ chính xác và mượt mà khi xem chậm.
- **Cleanup:** Xóa triệt để các bi đã chết để tránh cộng dồn tính toán vật lý qua các lượt quay batch.