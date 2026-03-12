## Arena.gd
## Script cho arena.tscn (Main Scene)
## Nhận ArenaResource từ GameManager và spawn Trap/Ball

extends Node2D

## CanvasModulate để đổi màu nền
@onready var canvas_modulate: CanvasModulate = $CanvasModulate

## WorldEnvironment để điều chỉnh glow
@onready var world_env: WorldEnvironment = $WorldEnvironment

## Boundary (StaticBody2D) thu nhỏ dần
@onready var boundary: StaticBody2D = $Boundary

## CollisionShape2D của boundary
@onready var boundary_shape: CollisionShape2D = $Boundary/CollisionShape2D

## Polygon2D vẽ boundary
@onready var boundary_polygon: Polygon2D = $Boundary/Polygon2D

## Container chứa các ball
@onready var ball_container: Node2D = $BallContainer

## Container chứa các trap
@onready var trap_container: Node2D = $TrapContainer

## ArenaResource hiện tại
var current_arena_data: ArenaResource = null

## Scene ball để instantiate
var ball_scene: PackedScene = null

## Scene trap để instantiate
var trap_scene: PackedScene = null

## Kích thước boundary hiện tại
var current_boundary_radius: float = 0.0

## Timer cho việc thu nhỏ boundary
var shrink_timer: float = 0.0


func _ready() -> void:
	# Load scene ball và trap
	ball_scene = load("res://scenes/ball.tscn")
	trap_scene = load("res://scenes/trap.tscn")
	
	# Kết nối signal từ GameManager
	GameManager.arena_loaded.connect(_on_arena_loaded)
	
	# Lấy kích thước boundary ban đầu
	if boundary_shape and boundary_shape.shape is CircleShape2D:
		current_boundary_radius = boundary_shape.shape.radius
	
	print("[Arena] Ready")


## Xử lý khi GameManager gửi arena mới
func _on_arena_loaded(arena_resource: ArenaResource) -> void:
	current_arena_data = arena_resource
	
	# Setup background color
	_setup_background(arena_resource)
	
	# Setup environment glow
	_setup_environment(arena_resource)
	
	# Spawn balls
	_spawn_balls(arena_resource)
	
	# Spawn traps
	_spawn_traps(arena_resource)
	
	# Reset boundary
	_reset_boundary(arena_resource)
	
	# Báo cho GameManager là arena đã setup xong
	GameManager.setup_arena(self)
	
	print("[Arena] Arena loaded: ", arena_resource.theme_name)


## Thiết lập màu nền
func _setup_background(data: ArenaResource) -> void:
	if canvas_modulate:
		canvas_modulate.color = data.background_color
		print("[Arena] Background color set: ", data.background_color)


## Thiết lập environment (glow) - Tối ưu cho OBS 60fps
func _setup_environment(data: ArenaResource) -> void:
	if world_env:
		# Tạo environment mới nếu chưa có
		if world_env.environment == null:
			world_env.environment = Environment.new()
		
		var env = world_env.environment
		
		# Cấu hình Glow tối ưu cho hiệu năng
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color.BLACK
		
		# Glow settings - tối ưu cho 60fps OBS
		env.glow_enabled = true
		env.glow_intensity = data.glow_intensity  # Điều chỉnh từ ArenaResource
		env.glow_strength = 1.1  # Nhẹ hơn để tránh overexposure
		env.glow_bloom = 0.2     # Bloom nhẹ
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE  # Additive blend tốt hơn cho neon
		env.glow_hdr_threshold = 0.8  # Chỉ glow những pixel sáng
		
		# Tắt các tính năng nặng không cần thiết
		env.sdfgi_enabled = false
		env.voxelfog_enabled = false
		env.fog_enabled = false
		env.tonemap_mode = Environment.TONE_MAPPER_ACES  # ACES nhẹ hơn Filmic
		
		# Anti-aliasing - để mặc định của Godot
		# env.msaa_2d = 0  # Có thể bật nếu cần
		
		print("[Arena] Glow setup: intensity=", data.glow_intensity)


## Điều chỉnh glow động (có thể gọi từ UI)
## @param intensity: Cường độ glow (0.0 - 3.0)
func set_glow_intensity(intensity: float) -> void:
	if world_env and world_env.environment:
		world_env.environment.glow_intensity = intensity
		print("[Arena] Glow intensity changed to: ", intensity)


## Lấy cường độ glow hiện tại
func get_glow_intensity() -> float:
	if world_env and world_env.environment:
		return world_env.environment.glow_intensity
	return 0.0


## Spawn các ball từ ArenaResource
func _spawn_balls(data: ArenaResource) -> void:
	# Xóa ball cũ nếu có
	for child in ball_container.get_children():
		child.queue_free()
	
	# Spawn ball mới
	for i in range(data.ball_count):
		var ball = ball_scene.instantiate()
		ball_container.add_child(ball)
		
		# Đặt vị trí ngẫu nhiên trong boundary
		var random_pos = _get_random_position_in_boundary(data.ball_radius)
		ball.global_position = random_pos
		
		# Gọi setup để truyền data
		ball.setup(data, i)
	
	print("[Arena] Spawned ", data.ball_count, " balls")


## Spawn các trap từ ArenaResource
func _spawn_traps(data: ArenaResource) -> void:
	# Xóa trap cũ nếu có
	for child in trap_container.get_children():
		child.queue_free()
	
	# Spawn trap mới từ trap_configs
	for i in range(data.trap_configs.size()):
		var trap_data = data.trap_configs[i]
		
		if trap_scene:
			var trap = trap_scene.instantiate()
			trap_container.add_child(trap)
			
			# Đặt vị trí ngẫu nhiên trong boundary
			var random_pos = _get_random_position_in_boundary(50.0)
			trap.global_position = random_pos
			
			# Gọi setup để truyền data
			trap.setup(trap_data)
	
	print("[Arena] Spawned ", data.trap_configs.size(), " traps")


## Reset boundary về kích thước ban đầu
func _reset_boundary(data: ArenaResource) -> void:
	# Reset kích thước boundary
	if boundary_shape and boundary_shape.shape is CircleShape2D:
		# Kích thước màn hình 1080x1920, boundary radius = 440 (để lại margin)
		current_boundary_radius = 440.0
		boundary_shape.shape.radius = current_boundary_radius
		boundary_shape.position = Vector2(540, 960)  # Center của màn hình
	
	# Hiển thị boundary polygon
	if boundary_polygon:
		boundary_polygon.visible = true
	
	# Update polygon
	_update_boundary_polygon()


## Cập nhật polygon của boundary
func _update_boundary_polygon() -> void:
	if boundary_polygon:
		var points: PackedVector2Array = []
		var segments = 64
		
		for i in range(segments):
			var angle = (float(i) / segments) * TAU
			var point = Vector2(cos(angle), sin(angle)) * current_boundary_radius
			points.append(point)
		
		boundary_polygon.polygon = points


## Lấy vị trí ngẫu nhiên trong boundary (tính từ center màn hình)
func _get_random_position_in_boundary(margin: float) -> Vector2:
	var max_attempts = 50
	var center = Vector2(540, 960)  # Center của màn hình 1080x1920
	
	for i in range(max_attempts):
		var random_angle = randf() * TAU
		var random_radius = randf() * (current_boundary_radius - margin)
		var offset = Vector2(cos(random_angle), sin(random_angle)) * random_radius
		var pos = center + offset
		
		# Kiểm tra có trong màn hình không
		if pos.x >= 0 and pos.x <= 1080 and pos.y >= 0 and pos.y <= 1920:
			return pos
	
	# Fallback: return center
	return center


func _physics_process(delta: float) -> void:
	if current_arena_data == null:
		return
	
	# Logic thu nhỏ boundary
	if current_arena_data.shrink_speed > 0:
		_shrink_boundary(delta)


## Thu nhỏ boundary theo thời gian
func _shrink_boundary(delta: float) -> void:
	var shrink_amount = current_arena_data.shrink_speed * delta
	current_boundary_radius -= shrink_amount
	
	# Giới hạn tối thiểu
	if current_boundary_radius < current_arena_data.min_shrink_radius:
		current_boundary_radius = current_arena_data.min_shrink_radius
	
	# Cập nhật collision shape
	if boundary_shape and boundary_shape.shape is CircleShape2D:
		boundary_shape.shape.radius = current_boundary_radius
	
	# Cập nhật polygon
	_update_boundary_polygon()
