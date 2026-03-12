## ArenaResource.gd
## Resource chứa toàn bộ cấu hình Arena (Theme)
## Sử dụng: Tạo file .tres mới từ Resource > ArenaResource

extends Resource
class_name ArenaResource

@export_group("Arena Theme")
## Tên hiển thị của theme
@export var theme_name: String = "New Arena"

## Màu nền của Arena (dùng cho CanvasModulate)
@export var background_color: Color = Color.BLACK

## Màu viền boundary
@export var border_color: Color = Color.CYAN

## Cường độ glow (Environment2D)
@export var glow_intensity: float = 1.0

@export_group("Ball Configuration")
## Chế độ hiển thị bi: true = Logo, false = Color
@export var use_logo_mode: bool = false

## Danh sách màu sắc của bi (dùng khi use_logo_mode = false)
@export var ball_colors: Array[Color] = []

## Danh sách texture logo của bi (dùng khi use_logo_mode = true)
@export var ball_logos: Array[Texture2D] = []

## Số lượng bi trong arena
@export var ball_count: int = 20

## Kích thước bi
@export var ball_radius: float = 20.0

@export_group("Physics")
## Tốc độ thu nhỏ boundary (pixels/second)
@export var shrink_speed: float = 10.0

## Khoảng cách thu nhỏ tối thiểu từ tâm
@export var min_shrink_radius: float = 100.0

## Trọng lực (nhân với ProjectSettings default)
@export var gravity_multiplier: float = 1.0

@export_group("Traps")
## Danh sách cấu hình bẫy trong arena
@export var trap_configs: Array[TrapResource] = []

## Khoảng cách tối thiểu giữa các bẫy khi spawn
@export var trap_min_distance: float = 150.0


func _init(
	p_theme_name: String = "New Arena",
	p_background_color: Color = Color.BLACK,
	p_border_color: Color = Color.CYAN,
	p_glow_intensity: float = 1.0,
	p_use_logo_mode: bool = false,
	p_ball_colors: Array[Color] = [],
	p_ball_logos: Array[Texture2D] = [],
	p_ball_count: int = 20,
	p_ball_radius: float = 20.0,
	p_shrink_speed: float = 10.0,
	p_min_shrink_radius: float = 100.0,
	p_gravity_multiplier: float = 1.0,
	p_trap_configs: Array[TrapResource] = [],
	p_trap_min_distance: float = 150.0
) -> void:
	theme_name = p_theme_name
	background_color = p_background_color
	border_color = p_border_color
	glow_intensity = p_glow_intensity
	use_logo_mode = p_use_logo_mode
	ball_colors = p_ball_colors
	ball_logos = p_ball_logos
	ball_count = p_ball_count
	ball_radius = p_ball_radius
	shrink_speed = p_shrink_speed
	min_shrink_radius = p_min_shrink_radius
	gravity_multiplier = p_gravity_multiplier
	trap_configs = p_trap_configs
	trap_min_distance = p_trap_min_distance
