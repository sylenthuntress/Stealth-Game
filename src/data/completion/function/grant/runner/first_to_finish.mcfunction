from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:cross_finish {"values": [(~/)]}
execute if score #gamestate gamestate.runners matches 1 run return fail
execute if score #gamestate gamestate.crossed_finish matches 1 run return fail

advancement grant @s only (AdvancementBuilder("completion:runner/first_to_finish")
    .translate_title("Hop, Skip, Jump!")
    .icon_item("minecraft:rabbit_foot")
    .desc(TextBuilder("completion.runner.first_to_finish.desc.1")
        .color("green")
        .translate("In a team game, reach the finish line before your teammates.")
        .build())
    .show_toast()
    .parent("completion:runner/cross_finish")
    .persistent()
    .build())