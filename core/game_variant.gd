class_name GameVariant
extends RefCounted

enum Edition {
    KHET_CLASSIC,
    KHET_2
}


static func is_supported(edition: Edition) -> bool:
    return edition in [
        Edition.KHET_CLASSIC,
        Edition.KHET_2
    ]


static func get_name(edition: Edition) -> String:
    match edition:
        Edition.KHET_CLASSIC:
            return "Khet 1.0"
        Edition.KHET_2:
            return "Khet 2.0"

    return "Unknown"


static func uses_sphinx(edition: Edition) -> bool:
    return edition == Edition.KHET_2


static func uses_fixed_laser(edition: Edition) -> bool:
    return edition == Edition.KHET_CLASSIC


static func supports_stacking(edition: Edition) -> bool:
    return edition == Edition.KHET_CLASSIC


static func supports_piece(
    edition: Edition,
    type: Piece.Type
) -> bool:
    match edition:
        Edition.KHET_CLASSIC:
            return type in [
                Piece.Type.PHARAOH,
                Piece.Type.PYRAMID,
                Piece.Type.SCARAB,
                Piece.Type.OBELISK
            ]

        Edition.KHET_2:
            return type in [
                Piece.Type.PHARAOH,
                Piece.Type.PYRAMID,
                Piece.Type.SCARAB,
                Piece.Type.ANUBIS,
                Piece.Type.SPHINX
            ]

    return false


static func get_inventory(edition: Edition) -> Dictionary:
    match edition:
        Edition.KHET_CLASSIC:
            return {
                Piece.Type.PHARAOH: 1,
                Piece.Type.PYRAMID: 7,
                Piece.Type.SCARAB: 2,
                Piece.Type.OBELISK: 4
            }

        Edition.KHET_2:
            return {
                Piece.Type.PHARAOH: 1,
                Piece.Type.PYRAMID: 7,
                Piece.Type.SCARAB: 2,
                Piece.Type.ANUBIS: 2,
                Piece.Type.SPHINX: 1
            }

    return {}


static func get_piece_count(edition: Edition) -> int:
    var count: int = 0

    for amount: int in get_inventory(edition).values():
        count += amount

    return count


static func get_piece_name(
    edition: Edition,
    type: Piece.Type
) -> String:
    match type:
        Piece.Type.PHARAOH:
            return "Pharaoh"

        Piece.Type.PYRAMID:
            return "Pyramid"

        Piece.Type.SCARAB:
            return (
                "Djed"
                if edition == Edition.KHET_CLASSIC
                else "Scarab"
            )

        Piece.Type.ANUBIS:
            return "Anubis"

        Piece.Type.SPHINX:
            return "Sphinx"

        Piece.Type.OBELISK:
            return "Obelisk"

    return "Unknown"


static func get_fixed_laser_origin(
    team: Piece.Team
) -> Vector2i:
    match team:
        Piece.Team.RED:
            return Vector2i(0, Board.HEIGHT)

        Piece.Team.SILVER:
            return Vector2i(Board.WIDTH - 1, -1)

    return Vector2i(-1, -1)


static func get_fixed_laser_direction(
    team: Piece.Team
) -> Vector2i:
    match team:
        Piece.Team.RED:
            return Vector2i.UP

        Piece.Team.SILVER:
            return Vector2i.DOWN

    return Vector2i.ZERO