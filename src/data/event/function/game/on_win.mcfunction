function #~/

## Check perfect game
execute unless entity @s[tag=flag.perfect_game] run return fail
tag @s remove flag.perfect_game
function #~/../on_perfect

function event:internal/on_win/check_perfect/kill_all_runners:
    append function_tag event:round/end {"values": [(~/)]}
    execute unless score #gamestate gamestate.crossed_finish matches 1 run return fail
    execute unless entity @s[scores={game.player.team_id=2}] run return fail
    tag @s add flag.has_lost

function event:internal/on_win/check_perfect/cross_finish:
    append function_tag event:round/end {"values": [(~/)]}
    execute if score @s gamestate.crossed_finish matches 1 run return fail
    tag @s add flag.has_lost

function event:internal/on_win/check_perfect/clear_flags:
    append function_tag event:game/start {"values": [(~/)]}
    append function_tag event:game/end {"values": [(~/)]}
    tag @s[tag=!flag.has_lost] add flag.perfect_game
    tag @s remove flag.has_lost