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

    if piece.type == Piece.Type.OBELISK:
        rotation = 0.0
    else:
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

        Piece.Type.OBELISK:
            _draw_obelisk(half) 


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

func _draw_obelisk(half: float) -> void:
    var s := half * 0.75
    var inner := s * 0.65
    var center := s * 0.3

    var body_color := (
        RED_COLOR
        if piece.team == Piece.Team.RED
        else SILVER_COLOR
    )

    var outer_rect := Rect2(
        Vector2(-s, -s),
        Vector2(s * 2.0, s * 2.0)
    )

    var inner_rect := Rect2(
        Vector2(-inner, -inner),
        Vector2(inner * 2.0, inner * 2.0)
    )

    var center_rect := Rect2(
        Vector2(-center, -center),
        Vector2(center * 2.0, center * 2.0)
    )

    draw_rect(
        outer_rect,
        body_color.lightened(0.15)
    )

    draw_rect(
        inner_rect,
        body_color.darkened(0.25)
    )

    draw_rect(
        center_rect,
        Color("#E9C46A")
        if piece.is_stacked()
        else body_color.lightened(0.2)
    )

    draw_rect(outer_rect, OUTLINE_COLOR, false, 2.0)
    draw_rect(inner_rect, OUTLINE_COLOR, false, 2.0)
    draw_rect(center_rect, OUTLINE_COLOR, false, 2.0)

    # Obelisk edges
    for direction: Vector2 in [
        Vector2(-1, -1),
        Vector2(1, -1),
        Vector2(1, 1),
        Vector2(-1, 1)
    ]:
        draw_line(
            direction * s,
            direction * center,
            OUTLINE_COLOR,
            2.0,
            true
        )

    # Distinguish single and double obelisks.
    draw_line(
        Vector2(-center, -center),
        Vector2(center, center),
        OUTLINE_COLOR,
        2.0,
        true
    )

    draw_line(
        Vector2(center, -center),
        Vector2(-center, center),
        OUTLINE_COLOR,
        2.0,
        true
    )

    if piece.is_stacked():
        var badge_position := Vector2(s, -s)
        var badge_radius := cell_size * 0.12

        draw_circle(
            badge_position,
            badge_radius,
            OUTLINE_COLOR
        )

        var font: Font = ThemeDB.fallback_font
        var font_size := int(cell_size * 0.18)

        var text_size := font.get_string_size(
            "2",
            HORIZONTAL_ALIGNMENT_LEFT,
            -1,
            font_size
        )

        draw_string(
            font,
            badge_position + Vector2(
                -text_size.x / 2.0,
                font_size * 0.35
            ),
            "2",
            HORIZONTAL_ALIGNMENT_LEFT,
            -1,
            font_size,
            Color.WHITE
        )