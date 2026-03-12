## TrapResource.gd
## Resource chứa dữ liệu cấu hình cho bẫy (Trap)
## Sử dụng: Tạo file .tres mới từ Resource > TrapResource

extends Resource
class_name TrapResource

enum TrapType {
	STATIC,      # Bẫy tĩnh, đứng yên một chỗ
	ROTATING,    # Bẫy xoay quanh tâm
	MOVING,      # Bẫy di chuyển theo path
	PULSE,       # Bẫy phát sóng định kỳ
}

@export_group("Trap Configuration")
@export var trap_type: TrapType = TrapType.STATIC

## Tốc độ di chuyển/xoay của bẫy
@export var speed: float = 100.0

## Hướng xoay: 1 = clockwise, -1 = counter-clockwise
@export var rotation_direction: int = 1

## Hình dạng bẫy (dùng cho Polygon2D)
## VD: Triangle = [Vector2(0, -30), Vector2(30, 30), Vector2(-30, 30)]
@export var shape_points: PackedVector2Array = []

## Màu sắc của bẫy (dùng cho Polygon2D)
@export var trap_color: Color = Color.RED

## Kích thước scale của bẫy
@export var trap_scale: Vector2 = Vector2.ONE

## Thời gian delay trước khi bẫy hoạt động (giây)
@export var activation_delay: float = 0.0

## Khoảng cách di chuyển tối đa (cho MOVING type)
@export var move_distance: float = 200.0

## Hướng di chuyển (vector pháp tuyến)
@export var move_direction: Vector2 = Vector2.RIGHT


func _init(
	p_trap_type: TrapType = TrapType.STATIC,
	p_speed: float = 100.0,
	p_rotation_direction: int = 1,
	p_shape_points: PackedVector2Array = PackedVector2Array(),
	p_trap_color: Color = Color.RED,
	p_trap_scale: Vector2 = Vector2.ONE,
	p_activation_delay: float = 0.0,
	p_move_distance: float = 200.0,
	p_move_direction: Vector2 = Vector2.RIGHT
) -> void:
	trap_type = p_trap_type
	speed = p_speed
	rotation_direction = p_rotation_direction
	shape_points = p_shape_points
	trap_color = p_trap_color
	trap_scale = p_trap_scale
	activation_delay = p_activation_delay
	move_distance = p_move_distance
	move_direction = p_move_direction
