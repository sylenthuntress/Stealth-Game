from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:cross_finish {"values": [(~/)]}
execute if entity @s[tag=flag.claimed_band] run return fail # Fail if the player crossed any unclaimed bands
execute unless score #gamestate gamestate.crossed_finish matches 1 run return fail # Fail if the finish line was unclaimed

advancement grant @s only (AdvancementBuilder("completion:runner/slow_finish")
    .translate_title("Slow & Steady")
    .icon_item("minecraft:turtle_scute")
    .desc(TextBuilder("completion.runner.slow_finish.desc.1")
        .color("green")
        .translate("In a team game, reach the finish line without being the first to any band.")
        .build())
    .show_toast()
    .parent("completion:runner/cross_finish")
    .persistent()
    .build())

function completion:internal/runner/slow_finish/cross_band:
    ## Flag the player for crossing an unclaimed band
    append function_tag event:cross_band {"values": [(~/)]}
    execute if score @s game.player.band_progression > #gamestate gamestate.band_progression run tag @s add flag.claimed_band 

function completion:internal/runner/slow_finish/clear_flags:
    ## Clear bands on round start/stop
    append function_tag event:round/end {"values": [(~/)]}
    append function_tag event:round/start {"values": [(~/)]}

    tag @s remove flag.claimed_band