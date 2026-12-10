extends SceneTree

const ITERATIONS: int = 10000


func _initialize() -> void:
    run_test()
    quit.call_deferred()


func run_test() -> void:
    var released: int = 0

    for i in range(ITERATIONS):
        var piece := Piece.new(
            Piece.Type.OBELISK,
            Piece.Team.SILVER
        )

        var clone := piece.copy()

        var reference: WeakRef = weakref(piece)
        var clone_reference: WeakRef = weakref(clone)

        piece = null
        clone = null

        if (
            reference.get_ref() == null
            and clone_reference.get_ref() == null
        ):
            released += 1

    print("Iterations: ", ITERATIONS)
    print("Released pairs: ", released)
    print("Failures: ", ITERATIONS - released)