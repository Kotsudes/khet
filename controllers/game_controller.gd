class_name GameController
extends Node

signal game_started
signal board_changed
signal selection_changed(position: Vector2i)
signal legal_destinations_changed(destinations: Array[Vector2i])
signal turn_changed(team: Piece.Team)
signal laser_fired(result: LaserEngine.LaserResult)
signal game_finished(status: GameState.Status)
signal invalid_action
signal animation_state_changed(is_animating: bool)

@export var initial_layout: BoardLayout
var active_layout: BoardLayout

const NO_SELECTION := Vector2i(-1, -1)

var state: GameState
var selected_position: Vector2i = NO_SELECTION

var is_animating: bool = false


func _ready() -> void:
    start_game()


func start_game(layout: BoardLayout = null) -> void:
    if is_animating:
        return

    if layout == null:
        layout = initial_layout

    if layout == null:
        layout = LayoutRegistry.get_layout(
            LayoutRegistry.Layout.CLASSIC
        )

    if layout == null:
        push_error("No valid starting layout")
        return

    var board := layout.create_board()

    if board == null:
        push_error("Unable to create board")
        return

    active_layout = layout.duplicate(true) as BoardLayout

    state = GameState.new(
        board,
        active_layout.edition
    )

    clear_selection()

    game_started.emit()
    board_changed.emit()
    turn_changed.emit(state.current_team)


func select_cell(position: Vector2i) -> void:
    if state == null or state.is_finished() or is_animating:
        return

    if not state.board.is_inside(position):
        clear_selection()
        return

    if position == selected_position:
        clear_selection()
        return

    if selected_position != NO_SELECTION:
        var possible_moves := get_moves_to(position)

        if not possible_moves.is_empty():
            request_move(position)
            return

    var piece := state.board.get_piece(position)

    if piece == null or piece.team != state.current_team:
        clear_selection()
        return

    selected_position = position

    selection_changed.emit(selected_position)

    legal_destinations_changed.emit(
        get_legal_destinations()
    )

func clear_selection() -> void:
    selected_position = NO_SELECTION

    selection_changed.emit(NO_SELECTION)

    var empty_destinations: Array[Vector2i] = []

    legal_destinations_changed.emit(empty_destinations)


func get_legal_destinations() -> Array[Vector2i]:
    if state == null or selected_position == NO_SELECTION:
        return []

    return GameRules.get_legal_destinations(
        state.board,
        selected_position,
        state.current_team,
        state.edition
    )

func request_move(destination: Vector2i) -> void:
    if is_animating or state == null:
        return

    if selected_position == NO_SELECTION:
        return

    var moves := get_moves_to(destination)

    if moves.is_empty():
        invalid_action.emit()
        return

    var prefer_unstack := Input.is_key_pressed(KEY_SHIFT)

    if prefer_unstack:
        for move in moves:
            if move.kind == Move.Kind.UNSTACK:
                execute_move(move)
                return

    # A normal click moves the complete stack.
    for move in moves:
        if move.kind == Move.Kind.TRANSLATION:
            execute_move(move)
            return

    # Stacking or any other unique legal action.
    execute_move(moves[0])


func request_rotation(clockwise: bool = true) -> void:
    if is_animating:
        return
    if selected_position == NO_SELECTION:
        return

    execute_move(
        Move.rotate(
            selected_position,
            clockwise
        )
    )


func execute_move(move: Move) -> bool:
    if state == null or state.is_finished() or is_animating:
        return false

    if not state.play_move(move, true):
        invalid_action.emit()
        return false

    is_animating = true

    clear_selection()

    animation_state_changed.emit(true)
    laser_fired.emit(state.last_laser)

    return true


func request_draw() -> bool:
    if is_animating:
        return false

    if state == null:
        return false

    if not state.claim_draw():
        return false

    clear_selection()
    game_finished.emit(state.status)

    return true


func finish_animation() -> void:
    if not is_animating:
        return

    state.board_before_laser = null

    board_changed.emit()

    if state.is_finished():
        game_finished.emit(state.status)
    else:
        turn_changed.emit(state.current_team)

    is_animating = false
    animation_state_changed.emit(false)


func restart_game() -> void:
    if is_animating:
        return

    start_game(active_layout)

func start_layout(
    layout: LayoutRegistry.Layout,
    edition: GameVariant.Edition = GameVariant.Edition.KHET_2
) -> void:
    if is_animating:
        return

    var configuration := LayoutRegistry.get_layout(
        layout,
        edition
    )

    if configuration == null:
        return

    start_game(configuration)


func get_moves_to(destination: Vector2i) -> Array[Move]:
    var moves: Array[Move] = []

    if state == null or selected_position == NO_SELECTION:
        return moves

    var legal_moves := state.get_legal_moves_for_piece(
        selected_position
    )

    for move in legal_moves:
        if move.kind == Move.Kind.ROTATION:
            continue

        if move.destination == destination:
            moves.append(move)

    return moves