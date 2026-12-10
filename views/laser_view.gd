class_name LaserView
extends Line2D

@export var speed: float = 900.0
@export var hold_duration: float = 0.4
@export var fade_duration: float = 0.2


func _ready() -> void:
    width = 4.0
    default_color = Color("#FF453A")
    antialiased = true
    z_index = 100

    clear_points()


func play(
    path: Array[Vector2i],
    board_view: BoardView
) -> void:
    clear_points()
    modulate.a = 1.0

    if path.size() < 2:
        return

    var trajectory := PackedVector2Array()

    for i in range(path.size()):
        var cell := path[i]
        var point := board_view.cell_to_center(cell)

        if i == 0:
            point = board_view.get_laser_point(cell)

        trajectory.append(
            to_local(board_view.to_global(point))
        )

    # Arrêter le laser au bord du plateau.
    var last_cell := path[path.size() - 1]

    if not board_view.board.is_inside(last_cell):
        var last_index := trajectory.size() - 1

        trajectory[last_index] = (
            trajectory[last_index - 1]
            + trajectory[last_index]
        ) / 2.0

    add_point(trajectory[0])

    for i in range(1, trajectory.size()):
        var start := trajectory[i - 1]
        var target := trajectory[i]

        var duration := start.distance_to(target) / speed

        add_point(start)

        var point_index := get_point_count() - 1

        var tween := create_tween()

        tween.tween_method(
            _update_point.bind(point_index),
            start,
            target,
            duration
        )

        await tween.finished

    await get_tree().create_timer(hold_duration).timeout

    var fade := create_tween()

    fade.tween_property(
        self,
        "modulate:a",
        0.0,
        fade_duration
    )

    await fade.finished

    clear_points()
    modulate.a = 1.0


func _update_point(
    point: Vector2,
    index: int
) -> void:
    set_point_position(index, point)