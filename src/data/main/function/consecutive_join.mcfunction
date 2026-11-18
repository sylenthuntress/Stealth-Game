execute if score #gamestate gamestate.round_active matches 0 if score @s game.player.in_round matches 1 run function game:round/leave_round
execute if score #gamestate gamestate.game_active matches 1 if score @s game.player.in_game matches 1 run function game:rejoin:
    function game:round/leave_round
    gamemode spectator
    team join dead
    scoreboard players reset @s skill.runner.medic.revive_uid
    attribute @s minecraft:movement_speed modifier remove game:gameplay/runner/damaged
    attribute @s minecraft:movement_speed modifier remove game:gameplay/movement_penalty/injury

execute if score #gamestate gamestate.game_active matches 0 run function lobby:join_lobby

tag @s remove game.winner