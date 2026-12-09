from util:builders import TextBuilder
from completion:builder import AdvancementBuilder, make_milestone
from cosmetic:registry import cosmetics

append function_tag event:round/end {"values": [(~/)]}
## Detect a Merciless Victory
execute if score #gamestate gamestate.crossed_finish matches 1 run return fail
execute unless score #gamestate gamestate.runners matches 3.. run return fail
execute unless entity @s[scores={game.player.team_id=2}] run return fail

## Check equipped skills
function player:get/skills
execute if data storage player:data players[-1].skills[{"type":"skill:runner"}] run return fail

advancement grant @s only (AdvancementBuilder("completion:runner/hardcore_victory")
    .translate_title("Survivor's Guilt")
    .icon_item("minecraft:dandelion")
    .desc(TextBuilder("completion.runner.hardcore_victory.desc.1")
        .color("green")
        .translate("Reach the finish line without any skills equipped.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:runner/cross_finish")
    .persistent()
    .build())

make_milestone(7, (AdvancementBuilder("completion:runner/hardcore_victory/milestone_1")
    .translate_title("Survival of the Fittest")
    .icon_item("minecraft:golden_dandelion")
    .desc(TextBuilder("completion.runner.hardcore_victory.milestone_1.desc.1")
        .color("green")
        .translate("Reach the finish line 7 times without any skills equipped.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:runner/hardcore_victory")))