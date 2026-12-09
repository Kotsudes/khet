extends Node


func _ready() -> void:
    var layout := BoardLayout.demo()
    var board := layout.create_board()
    var state := GameState.new(board)

    for i in range(100):
        if state.is_finished():
            break

        var moves := state.get_legal_moves()

        if moves.is_empty():
            break

        var move: Move = moves.pick_random()

        assert(state.play_move(move))

        print(
            "Turn: ", state.turn_number,
            " | Status: ", state.status,
            " | Legal moves: ", moves.size()
        )

    print("Final status: ", state.status)