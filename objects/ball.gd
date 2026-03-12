## Ball.gd
## Script cho ball.tscn (RigidBody2D)
## Hỗ trợ 2 chế độ hiển thị: Logo Mode và Color Mode
## Thêm hiệu ứng Glow khi va chạm

extends RigidBody2D

## Sprite2D hiển thị hình ảnh ball
@onready var sprite: Sprite2D = $Sprite2D

## Ball Area2D để detect với trap
@onready var ball_area: Area2D = $BallArea

## Tween cho hiệu ứng glow
var glow_tween: Tween = null

## Màu gốc của ball
var base_color: Color = Color.WHITE

## Cường độ glow mặc định
var default_glow_intensity: float = 1.0


func _ready() -> void:
	# Kết nối signal va chạm
	body_entered.connect(_on_body_entered)
	contact_monitor = true
	max_contacts_reported = 4
	
	# Kết nối signal tree_exited để cleanup
	tree_exited.connect(_on_tree_exited)


## Thiết lập ball từ ArenaResource
## @param data: ArenaResource chứa cấu hình ball
## @param index: Thứ tự của ball trong danh sách (dùng để chọn màu/logo)
func setup(data: ArenaResource, index: int) -> void:
	if data.use_logo_mode:
		_setup_logo_mode(data, index)
	else:
		_setup_color_mode(data, index)
	
	# Đăng ký ball với GameManager
	if GameManager:
		GameManager.register_ball(self)


## Thiết lập chế độ Logo (dùng texture)
func _setup_logo_mode(data: ArenaResource, index: int) -> void:
	if data.ball_logos.is_empty():
		# Fallback về color mode nếu không có logo
		_setup_color_mode(data, index)
		return
	
	# Chọn logo theo index (loop nếu vượt quá số lượng)
	var logo_index = index % data.ball_logos.size()
	var texture: Texture2D = data.ball_logos[logo_index]
	
	# Clear texture cũ và set texture mới
	sprite.texture = texture
	sprite.modulate = Color.WHITE  # Logo hiển thị màu gốc
	base_color = Color.WHITE


## Thiết lập chế độ Color (dùng màu đơn sắc)
func _setup_color_mode(data: ArenaResource, index: int) -> void:
	# XÓA TEXTURE để hiển thị màu đơn sắc
	sprite.texture = null
	
	if data.ball_colors.is_empty():
		# Fallback: random color
		sprite.modulate = Color(randf(), randf(), randf())
		base_color = sprite.modulate
		return
	
	# Chọn màu theo index (loop nếu vượt quá số lượng)
	var color_index = index % data.ball_colors.size()
	base_color = data.ball_colors[color_index]
	
	# Sprite trắng + self_modulate để tô màu
	sprite.modulate = base_color


## Xử lý va chạm với body khác
func _on_body_entered(body: Node) -> void:
	_play_glow_effect()


## Xử lý va chạm với area (bẫy)
func _on_area_entered(area: Area2D) -> void:
	# Nếu chạm bẫy, ball sẽ bị xóa bởi trap
	# Không cần làm gì thêm
	pass


## Hiệu ứng glow khi va chạm (dùng modulate để tăng độ sáng)
func _play_glow_effect() -> void:
	# Cancel tween cũ nếu đang chạy
	if glow_tween and glow_tween.is_valid():
		glow_tween.kill()
	
	glow_tween = create_tween()
	
	# Lưu lại màu gốc trước khi glow
	var original_modulate := sprite.modulate
	
	# Animation: tăng độ sáng (multiply màu lên) rồi giảm về
	# Bằng cách nhân màu với hệ số > 1, ta tạo hiệu ứng glow
	var brightened_color := base_color * 2.5  # Tăng độ sáng gấp 2.5 lần
	
	glow_tween.tween_property(sprite, "modulate", brightened_color, 0.1)
	glow_tween.tween_property(sprite, "modulate", original_modulate, 0.3)


## Xử lý khi ball bị xóa khỏi cây scene
func _on_tree_exited() -> void:
	if glow_tween and glow_tween.is_valid():
		glow_tween.kill()
