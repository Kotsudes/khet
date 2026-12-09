class_name PieceView
extends Node2D

const RED_COLOR := Color("#AD4841")
const SILVER_COLOR := Color("#A4B5C5")
const MIRROR_COLOR := Color("#EFFFFF")
const OUTLINE_COLOR := Color("#20252E")

var piece: Piece
var cell_size: float = 64.0


func setup(
    p_piece: Piece,
    p_cell_size: float
) -> void:
    piece = p_piece
    cell_size = p_cell_size

    update_view()


func update_view() -> void:
    if piece == null:
        return

    rotation = int(piece.orientation) * PI / 2.0

    queue_redraw()


func _draw() -> void:
    if piece == null:
        return

    var half := cell_size * 0.4

    var body_color := (
        RED_COLOR
        if piece.team == Piece.Team.RED
        else SILVER_COLOR
    )

    var rect := Rect2(
        Vector2(-half, -half),
        Vector2(half * 2.0, half * 2.0)
    )

    draw_rect(rect, body_color)
    draw_rect(rect, OUTLINE_COLOR, false, 2.0)

    match piece.type:
        Piece.Type.PHARAOH:
            _draw_pharaoh(half)

        Piece.Type.PYRAMID:
            _draw_pyramid(half)

        Piece.Type.SCARAB:
            _draw_scarab(half)

        Piece.Type.ANUBIS:
            _draw_anubis(half)

        Piece.Type.SPHINX:
            _draw_sphinx(half)


func _draw_pharaoh(half: float) -> void:
    var s := half * 0.7

    var points := PackedVector2Array([
        Vector2(-s, -s),
        Vector2(-s * 0.5, 0),
        Vector2(0, -s),
        Vector2(s * 0.5, 0),
        Vector2(s, -s),
        Vector2(s * 0.7, s),
        Vector2(-s * 0.7, s)
    ])

    draw_colored_polygon(points, Color("#EDCE85"))


func _draw_pyramid(half: float) -> void:
    var s := half * 0.75

    var points := PackedVector2Array([
        Vector2(-s, -s),
        Vector2(-s, s),
        Vector2(s, s)
    ])

    draw_colored_polygon(
        points,
        Color("#526476")
    )

    draw_line(
        Vector2(-s, -s),
        Vector2(s, s),
        MIRROR_COLOR,
        4.0,
        true
    )


func _draw_scarab(half: float) -> void:
    var s := half * 0.75

    draw_line(
        Vector2(-s, -s),
        Vector2(s, s),
        MIRROR_COLOR,
        8.0,
        true
    )


func _draw_anubis(half: float) -> void:
    var s := half * 0.75

    var points := PackedVector2Array([
        Vector2(-s, -s),
        Vector2(s, -s),
        Vector2(s, 0),
        Vector2(0, s),
        Vector2(-s, 0)
    ])

    draw_colored_polygon(
        points,
        Color("#526476")
    )

    draw_line(
        Vector2(-s, -s),
        Vector2(s, -s),
        Color.WHITE,
        4.0,
        true
    )


func _draw_sphinx(half: float) -> void:
    var s := half * 0.75

    var points := PackedVector2Array([
        Vector2(0, -s),
        Vector2(s, s),
        Vector2(-s, s)
    ])

    draw_colored_polygon(
        points,
        Color.WHITE
    )

    draw_circle(
        Vector2(0, -s),
        4.0,
        Color.RED
    )