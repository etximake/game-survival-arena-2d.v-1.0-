## GameManager.gd
## Autoload Singleton - Quản lý hàng đợi ArenaResource và điều khiển game flow
## Sử dụng: Đăng ký trong Project Settings > Autoloads > Add GameManager

extends Node

signal arena_loaded(arena_resource: ArenaResource)
signal arena_started(arena_resource: ArenaResource)
signal arena_ended(winner_ball: Node)
signal batch_complete(arena_resource: ArenaResource)

## Danh sách các ArenaResource cần chạy theo thứ tự
var arena_queue: Array[ArenaResource] = []

## Resource hiện tại đang chạy
var current_arena: ArenaResource = null

## Danh sách các viên bi đang trong arena
var active_balls: Array[Node] = []

## Node Arena hiện tại
var arena_node: Node2D = null

## Trạng thái game
var is_arena_running: bool = false

## Số thứ tự batch hiện tại
var current_batch_index: int = 0


func _ready() -> void:
	print("[GameManager] Initialized")


## Thêm một ArenaResource vào hàng đợi
func add_arena_to_queue(arena_res: ArenaResource) -> void:
	arena_queue.append(arena_res)
	print("[GameManager] Added arena to queue: ", arena_res.theme_name)


## Thêm nhiều ArenaResource vào hàng đợi
func add_arenas_to_queue(arenas: Array[ArenaResource]) -> void:
	for arena in arenas:
		add_arena_to_queue(arena)


## Xóa toàn bộ hàng đợi
func clear_queue() -> void:
	arena_queue.clear()
	print("[GameManager] Queue cleared")


## Bắt đầu chạy hàng đợi
func start_batch() -> void:
	if arena_queue.is_empty():
		print("[GameManager] Queue is empty!")
		return
	
	current_batch_index = 0
	load_next_arena()


## Load arena tiếp theo trong hàng đợi
func load_next_arena() -> void:
	if current_batch_index >= arena_queue.size():
		print("[GameManager] Batch complete!")
		emit_signal("batch_complete", current_arena)
		return
	
	current_arena = arena_queue[current_batch_index]
	emit_signal("arena_loaded", current_arena)
	
	print("[GameManager] Loaded arena: ", current_arena.theme_name)


## Thiết lập arena (gọi từ Arena scene sau khi nhận signal arena_loaded)
func setup_arena(arena: Node2D) -> void:
	arena_node = arena
	
	# Reset balls array
	active_balls.clear()
	is_arena_running = true
	
	# Setup background color via CanvasModulate
	var canvas_modulate = arena.get_node_or_null("CanvasModulate")
	if canvas_modulate:
		canvas_modulate.color = current_arena.background_color
	
	# Setup Environment glow
	var env = arena.get_node_or_null("WorldEnvironment")
	if env and env.environment:
		env.environment.glow_intensity = current_arena.glow_intensity
	
	# Setup physics (gravity multiplier)
	PhysicsServer2D.area_set_param(
		arena.get_world_2d().space,
		PhysicsServer2D.AREA_PARAM_GRAVITY,
		980.0 * current_arena.gravity_multiplier
	)
	
	print("[GameManager] Arena setup complete: ", current_arena.theme_name)


## Đăng ký một ball vào danh sách theo dõi
func register_ball(ball: Node) -> void:
	active_balls.append(ball)
	
	# Kết nối signal tree_exited để detect khi ball bị xóa
	if ball.tree_exited.is_connected(_on_ball_tree_exited):
		ball.tree_exited.disconnect(_on_ball_tree_exited)
	ball.tree_exited.connect(_on_ball_tree_exited.bind(ball))
	
	print("[GameManager] Ball registered. Active balls: ", active_balls.size())


## Xử lý khi một ball bị xóa (chết hoặc thắng)
func _on_ball_tree_exited(ball: Node) -> void:
	# Remove from active balls
	if ball in active_balls:
		active_balls.erase(ball)
	
	print("[GameManager] Ball removed. Active balls: ", active_balls.size())
	
	# Kiểm tra điều kiện kết thúc game
	check_game_end()


## Kiểm tra xem game đã kết thúc chưa
func check_game_end() -> void:
	if not is_arena_running:
		return
	
	# Game kết thúc khi chỉ còn 1 ball hoặc không còn ball nào
	if active_balls.size() <= 1:
		end_arena()


## Kết thúc arena hiện tại
func end_arena() -> void:
	is_arena_running = false
	
	var winner: Node = null
	if active_balls.size() == 1:
		winner = active_balls[0]
		print("[GameManager] Winner: ", winner.name)
	
	emit_signal("arena_ended", winner)
	
	# Chuyển sang arena tiếp theo sau delay ngắn
	await get_tree().create_timer(2.0).timeout
	current_batch_index += 1
	load_next_arena()


## Lấy thông tin arena hiện tại
func get_current_arena() -> ArenaResource:
	return current_arena


## Lấy số lượng arena trong hàng đợi
func get_queue_size() -> int:
	return arena_queue.size()


## Lấy index hiện tại trong batch
func get_current_index() -> int:
	return current_batch_index


## Bỏ qua arena hiện tại, chuyển sang tiếp theo
func skip_current_arena() -> void:
	current_batch_index += 1
	load_next_arena()


## Dừng batch hiện tại
func stop_batch() -> void:
	is_arena_running = false
	print("[GameManager] Batch stopped")
