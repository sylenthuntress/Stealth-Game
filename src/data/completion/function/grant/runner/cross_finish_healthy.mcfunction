from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:cross_finish {"values": [(~/)]}
execute if entity @s[tag=flag.taken_damage] run return fail

advancement grant @s only (AdvancementBuilder("completion:runner/cross_finish_healthy")
    .translate_title("Hemophobia")
    .icon_item("minecraft:potion", {potion_contents:{potion:"minecraft:healing"}})
    .desc(TextBuilder("completion.runner.cross_finish_healthy.desc.1")
        .color("green")
        .translate("Reach the finish line without taking any damage.")
        .build())
    .show_toast()
    .parent("completion:runner/cross_finish")
    .persistent()
    .build())

function completion:internal/runner/cross_finish_healthy/take_damage:
    ## Flag player for taking damage
    append function_tag event:take_damage {"values": [(~/)]}

    tag @s add flag.taken_damage

function completion:internal/runner/cross_finish_healthy/clear_flags:
    ## Clear bands on round start/stop
    append function_tag event:round/end {"values": [(~/)]}
    append function_tag event:round/start {"values": [(~/)]}

    tag @s remove flag.taken_damage