from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:round/on_end {"values": [(~/)]}
## Detect a Merciless Victory
execute if score #gamestate gamestate.crossed_finish matches 1 run return fail
execute unless score #gamestate gamestate.runners matches 3.. run return fail
execute unless entity @s[scores={game.player.team_id=2}] run return fail

## Check equipped skills
function player:get/skills
execute if data storage player:data players[-1].skills[{"type":"skill:killer"}] run return fail

advancement grant @s only (AdvancementBuilder("completion:killer/hardcore_victory")
    .translate_title("Hardcore Hunter")
    .icon_item("minecraft:beef")
    .desc(TextBuilder("completion.killer.hardcore_victory.desc.1")
        .color("green")
        .translate("Achieve a **Merciless Victory** without any skills equipped.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_all_runners")
    .build())

def make_milestone(goal, milestone):
    criteria = []
    for n in range(1, goal+1):
        criteria.append(f"progress_{n}")
    milestone = milestone.criteria(*criteria).build()

    for n in reversed(range(2, goal+1)):
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run advancement grant @s only milestone f"progress_{n}"
    advancement grant @s only milestone progress_1

make_milestone(7, (AdvancementBuilder("completion:killer/hardcore_victory/milestone_1")
    .translate_title("Good Craftsman")
    .icon_item("minecraft:cooked_beef")
    .desc(TextBuilder("completion.killer.hardcore_victory.milestone_1.desc.1")
        .color("green")
        .translate("Achieve 7 **Merciless Victories** without any skills equipped.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/hardcore_victory")))