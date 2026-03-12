## TrapBase.gd
## Script cho trap.tscn (StaticBody2D)
## Sử dụng _draw() để vẽ hình dạng từ shape_points trong TrapResource
## Hỗ trợ xoay và di chuyển dựa trên speed

extends StaticBody2D

## TrapResource chứa cấu hình bẫy
var trap_data: TrapResource = null

## Polygon2D để vẽ hình dạng bẫy
@onready var polygon: Polygon2D = $Polygon2D

## CollisionPolygon2D để tạo vùng va chạm
@onready var collision_polygon: CollisionPolygon2D = $CollisionPolygon2D

## KillZone Area2D để detect ball và xóa ball
@onready var kill_zone: Area2D = $KillZone

## Vị trí ban đầu (dùng cho di chuyển)
var start_position: Vector2 = Vector2.ZERO

## Timer cho các hiệu ứng định kỳ
var pulse_timer: float = 0.0

## Hướng di chuyển hiện tại (1 hoặc -1)
var move_direction_current: int = 1


func _ready() -> void:
	start_position = global_position
	
	# Kết nối signal area_entered để detect ball (BallArea của ball.tscn)
	if kill_zone:
		kill_zone.monitorable = true
		kill_zone.monitoring = true
		# Area2D trong ball.tscn sẽ trigger signal này
		kill_zone.area_entered.connect(_on_kill_zone_area_entered)


## Xử lý khi ball (RigidBody2D) enter kill zone
func _on_kill_zone_body_entered(body: Node) -> void:
	if body is RigidBody2D:
		body.queue_free()
		print("[TrapBase] Ball killed! (body_entered)")


## Xử lý khi ball Area2D enter kill zone
func _on_kill_zone_area_entered(area: Area2D) -> void:
	var ball = area.get_parent()
	if ball is RigidBody2D:
		ball.queue_free()
		print("[TrapBase] Ball killed! (area_entered)")


## Thiết lập bẫy từ TrapResource
## @param data: TrapResource chứa cấu hình bẫy
func setup(data: TrapResource) -> void:
	trap_data = data
	
	# Áp dụng màu sắc
	if polygon:
		polygon.color = data.trap_color
	
	# Áp dụng scale
	scale = data.trap_scale
	
	# Vẽ hình dạng từ shape_points
	_draw_from_points(data.shape_points)
	
	# Xử lý activation delay
	if data.activation_delay > 0:
		set_physics_process(false)
		await get_tree().create_timer(data.activation_delay).timeout
		set_physics_process(true)
	
	print("[TrapBase] Setup complete: ", TrapResource.TrapType.keys()[data.trap_type])


## Vẽ hình dạng bẫy từ shape_points
func _draw_from_points(points: PackedVector2Array) -> void:
	if points.is_empty():
		# Default: vẽ hình tam giác nếu không có shape_points
		points = PackedVector2Array([
			Vector2(0, -30),
			Vector2(30, 30),
			Vector2(-30, 30)
		])
	
	# Vẽ bằng _draw()
	queue_redraw()
	
	# Cập nhật collision polygon
	if collision_polygon:
		collision_polygon.polygon = points


func _draw() -> void:
	if trap_data and not trap_data.shape_points.is_empty():
		# Vẽ polygon với màu từ trap_data
		draw_colored_polygon(trap_data.shape_points, trap_data.trap_color)
		
		# Vẽ viền
		if trap_data.shape_points.size() >= 3:
			for i in range(trap_data.shape_points.size()):
				var p1 = trap_data.shape_points[i]
				var p2 = trap_data.shape_points[(i + 1) % trap_data.shape_points.size()]
				draw_line(p1, p2, trap_data.trap_color.darkened(0.3), 2.0)


func _physics_process(delta: float) -> void:
	if trap_data == null:
		return
	
	match trap_data.trap_type:
		TrapResource.TrapType.ROTATING:
			_rotate_trap(delta)
		
		TrapResource.TrapType.MOVING:
			_move_trap(delta)
		
		TrapResource.TrapType.PULSE:
			_pulse_trap(delta)


## Xoay bẫy quanh tâm
func _rotate_trap(delta: float) -> void:
	var rotation_speed = trap_data.speed * trap_data.rotation_direction * delta
	rotate(deg_to_rad(rotation_speed))


## Di chuyển bẫy qua lại
func _move_trap(delta: float) -> void:
	var distance = trap_data.speed * move_direction_current * delta
	global_position += trap_data.move_direction * distance
	
	# Kiểm tra giới hạn di chuyển
	var moved_distance = global_position.distance_to(start_position)
	if moved_distance >= trap_data.move_distance:
		move_direction_current *= -1  # Đảo ngược hướng


## Bẫy phát sóng định kỳ
func _pulse_trap(delta: float) -> void:
	pulse_timer += delta
	
	# Tính toán chu kỳ pulse dựa trên speed (speed = pulses per second)
	var pulse_interval = 1.0 / max(trap_data.speed, 0.1)
	
	if pulse_timer >= pulse_interval:
		pulse_timer = 0.0
		_play_pulse_effect()


## Hiệu ứng pulse (thay đổi scale)
func _play_pulse_effect() -> void:
	var tween = create_tween()
	var original_scale = trap_data.trap_scale
	var pulsed_scale = original_scale * 1.3
	
	# Scale lên rồi về
	tween.tween_property(self, "scale", pulsed_scale, 0.2)
	tween.tween_property(self, "scale", original_scale, 0.2)


## Lấy thông tin bẫy
func get_trap_data() -> TrapResource:
	return trap_data


## Kiểm tra xem bẫy có đang hoạt động không
func is_active() -> bool:
	return trap_data != null
