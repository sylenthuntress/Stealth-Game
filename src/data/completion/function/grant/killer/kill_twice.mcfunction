from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:on_kill {"values": [(~/)]}
execute unless entity @p[tag=this.killer_target,tag=flag.has_died] run return fail # Fail if the killer target has not died before

advancement grant @s only (AdvancementBuilder("completion:killer/kill_twice")
    .translate_title("Back from the dead!")
    .icon_item("minecraft:rotten_flesh")
    .desc(TextBuilder("completion.killer.kill_twice.desc.1")
        .color("green")
        .translate("Kill the same runner twice in one round.")
        .build())
    .show_toast()
    .parent("completion:killer/kill_runner")
    .persistent()
    .build())

function completion:internal/killer/kill_twice/on_death:
    ## Flag runners after their first death
    append function_tag event:cross_band {"values": [(~/)]}
    tag @s add flag.has_died 

function completion:internal/killer/kill_twice/clear_flags:
    ## Clear bands on round start/stop
    append function_tag event:round/end {"values": [(~/)]}
    append function_tag event:round/start {"values": [(~/)]}

    tag @s remove flag.has_died