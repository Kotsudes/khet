class_name Move
extends RefCounted

enum Kind {
    TRANSLATION,
    ROTATION,
    STACK,
    UNSTACK
}

var kind: Kind
var origin: Vector2i
var destination: Vector2i
var clockwise: bool


func _init(
    p_kind: Kind,
    p_origin: Vector2i,
    p_destination: Vector2i = Vector2i.ZERO,
    p_clockwise: bool = true
) -> void:
    kind = p_kind
    origin = p_origin
    destination = p_destination
    clockwise = p_clockwise


static func translate(
    p_origin: Vector2i,
    p_destination: Vector2i
) -> Move:
    return Move.new(
        Kind.TRANSLATION,
        p_origin,
        p_destination
    )


static func rotate(
    p_origin: Vector2i,
    p_clockwise: bool = true
) -> Move:
    return Move.new(
        Kind.ROTATION,
        p_origin,
        p_origin,
        p_clockwise
    )


static func stack(
    p_origin: Vector2i,
    p_destination: Vector2i
) -> Move:
    return Move.new(
        Kind.STACK,
        p_origin,
        p_destination
    )


static func unstack(
    p_origin: Vector2i,
    p_destination: Vector2i
) -> Move:
    return Move.new(
        Kind.UNSTACK,
        p_origin,
        p_destination
    )


func copy() -> Move:
    return Move.new(
        kind,
        origin,
        destination,
        clockwise
    )