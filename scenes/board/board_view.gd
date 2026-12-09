class_name BoardView
extends Node2D

signal cell_clicked(cell: Vector2i)

const LIGHT_CELL := Color("#303B46")
const DARK_CELL := Color("#28313B")
const RED_CELL := Color("#683936")
const SILVER_CELL := Color("#566472")

const GRID_COLOR := Color("#526071")
const SELECTION_COLOR := Color("#E9C46A")
const LEGAL_MOVE_COLOR := Color("#79BD9D")

const NO_SELECTION := Vector2i(-1, -1)

@export var cell_size: float = 64.0

var board: Board

var selected_cell: Vector2i = NO_SELECTION
var legal_destinations: Array[Vector2i] = []

var _piece_views: Dictionary = {}
var _pieces_container: Node2D


func _ready() -> void:
    _pieces_container = Node2D.new()
    _pieces_container.name = "Pieces"

    add_child(_pieces_container)

    refresh()


func set_board(p_board: Board) -> void:
    board = p_board
    refresh()


func refresh() -> void:
    if _pieces_container == null:
        return

    _refresh_pieces()
    queue_redraw()


func _draw() -> void:
    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var cell := Vector2i(x, y)

            _draw_cell(cell)

    _draw_selection()
    _draw_legal_destinations()


func _draw_cell(cell: Vector2i) -> void:
    var rect := Rect2(
        cell_to_local(cell),
        Vector2(cell_size, cell_size)
    )

    draw_rect(rect, _get_cell_color(cell))

    draw_rect(
        rect,
        GRID_COLOR,
        false,
        1.0
    )


func _get_cell_color(cell: Vector2i) -> Color:
    if not GameRules.can_occupy(
        cell,
        Piece.Team.SILVER
    ):
        return RED_CELL

    if not GameRules.can_occupy(
        cell,
        Piece.Team.RED
    ):
        return SILVER_CELL

    if (cell.x + cell.y) % 2 == 0:
        return LIGHT_CELL

    return DARK_CELL


func _draw_selection() -> void:
    if selected_cell == NO_SELECTION:
        return

    var rect := Rect2(
        cell_to_local(selected_cell),
        Vector2(cell_size, cell_size)
    )

    draw_rect(
        rect.grow(-2.0),
        SELECTION_COLOR,
        false,
        3.0
    )


func _draw_legal_destinations() -> void:
    if selected_cell == NO_SELECTION:
        return

    for cell in legal_destinations:
        var center := cell_to_center(cell)

        draw_circle(
            center,
            cell_size * 0.12,
            LEGAL_MOVE_COLOR
        )

        var rect := Rect2(
            cell_to_local(cell),
            Vector2(cell_size, cell_size)
        )

        draw_rect(
            rect.grow(-2.0),
            LEGAL_MOVE_COLOR,
            false,
            2.0
        )


func _refresh_pieces() -> void:
    for child in _pieces_container.get_children():
        _pieces_container.remove_child(child)
        child.queue_free()

    _piece_views.clear()

    if board == null:
        return

    for y in range(Board.HEIGHT):
        for x in range(Board.WIDTH):
            var cell := Vector2i(x, y)
            var piece := board.get_piece(cell)

            if piece == null:
                continue

            _create_piece_view(cell, piece)


func _create_piece_view(
    cell: Vector2i,
    piece: Piece
) -> void:
    var view := PieceView.new()

    view.position = cell_to_center(cell)
    view.setup(piece, cell_size)

    _pieces_container.add_child(view)

    _piece_views[cell] = view


func get_piece_view(cell: Vector2i) -> PieceView:
    return _piece_views.get(cell) as PieceView


func set_selection(cell: Vector2i) -> void:
    selected_cell = cell

    if cell == NO_SELECTION:
        legal_destinations.clear()

    queue_redraw()

func set_legal_destinations(
    destinations: Array[Vector2i]
) -> void:
    legal_destinations = destinations.duplicate()
    queue_redraw()


func cell_to_local(cell: Vector2i) -> Vector2:
    return Vector2(cell) * cell_size


func cell_to_center(cell: Vector2i) -> Vector2:
    return cell_to_local(cell) + Vector2.ONE * cell_size / 2.0


func local_to_cell(point: Vector2) -> Vector2i:
    return Vector2i(
        floori(point.x / cell_size),
        floori(point.y / cell_size)
    )


func get_board_size() -> Vector2:
    return Vector2(
        Board.WIDTH * cell_size,
        Board.HEIGHT * cell_size
    )


func _input(event: InputEvent) -> void:
    if board == null:
        return

    if event is not InputEventMouseButton:
        return

    if event.button_index != MOUSE_BUTTON_LEFT:
        return

    if not event.pressed:
        return

    var cell := local_to_cell(
        get_local_mouse_position()
    )

    cell_clicked.emit(cell)

    if board.is_inside(cell):
        get_viewport().set_input_as_handled()