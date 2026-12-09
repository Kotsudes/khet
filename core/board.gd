class_name Board
extends RefCounted

const WIDTH: int = 10
const HEIGHT: int = 8

var _cells: Array[Piece] = []


func _init() -> void:
	_cells.resize(WIDTH * HEIGHT)


func is_inside(position: Vector2i) -> bool:
	return (
		position.x >= 0	
		and position.x < WIDTH
		and position.y >= 0
		and position.y < HEIGHT
	)


func _get_index(position: Vector2i) -> int:
	return position.y * WIDTH + position.x


func get_piece(position: Vector2i) -> Piece:
	if not is_inside(position):
		return null

	return _cells[_get_index(position)]


func is_empty(position: Vector2i) -> bool:
	return is_inside(position) and get_piece(position) == null


func place_piece(position: Vector2i, piece: Piece) -> bool:
	if piece == null or not is_empty(position):
		return false

	if _cells.has(piece):
		return false

	_cells[_get_index(position)] = piece
	return true


func remove_piece(position: Vector2i) -> Piece:
	if not is_inside(position):
		return null

	var piece := get_piece(position)
	_cells[_get_index(position)] = null

	return piece


func move_piece(from: Vector2i, to: Vector2i) -> bool:
	if not is_inside(from) or not is_empty(to):
		return false

	var piece := get_piece(from)

	if piece == null:
		return false

	_cells[_get_index(to)] = piece
	_cells[_get_index(from)] = null

	return true


func swap_pieces(first: Vector2i, second: Vector2i) -> bool:
	if not is_inside(first) or not is_inside(second):
		return false

	if is_empty(first) or is_empty(second):
		return false

	var first_index := _get_index(first)
	var second_index := _get_index(second)

	var temporary := _cells[first_index]
	_cells[first_index] = _cells[second_index]
	_cells[second_index] = temporary

	return true


func clear() -> void:
	_cells.fill(null)


func copy() -> Board:
	var new_board := Board.new()

	for i in range(_cells.size()):
		if _cells[i] != null:
			new_board._cells[i] = _cells[i].copy()

	return new_board
