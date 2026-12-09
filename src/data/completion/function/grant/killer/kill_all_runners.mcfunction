from util:builders import TextBuilder
from completion:builder import AdvancementBuilder, make_milestone
from cosmetic:registry import cosmetics

append function_tag event:round/end {"values": [(~/)]}
execute if score #gamestate gamestate.crossed_finish matches 1 run return fail
execute unless score #gamestate gamestate.runners matches 3.. run return fail
execute unless entity @s[scores={game.player.team_id=2}] run return fail

advancement grant @s only (AdvancementBuilder("completion:killer/kill_all_runners")
    .translate_title("Ruthless")
    .icon_item("minecraft:iron_axe")
    .desc(TextBuilder("completion.killer.kill_all_runners.desc.1")
        .color("green")
        .translate("Achieve a **Merciless Victory**; in a round with 3+ runners, finish with none left alive.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_runner")
    .persistent()
    .build())

def make_milestone(goal, milestone):
    criteria = []
    for n in range(1, goal+1):
        criteria.append(f"progress_{n}")
    milestone = milestone.criteria(*criteria).build()

    for n in reversed(range(2, goal+1)):
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run advancement grant @s only milestone f"progress_{n}"
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run function player:advancement {id: (f"{milestone} progress_{n}")}
    advancement grant @s only milestone progress_1
    function player:advancement_criterion {"id": (milestone), "criterion": "milestone_1"}

make_milestone(5, (AdvancementBuilder("completion:killer/kill_all_runners/milestone_1")
    .translate_title("No Mercy")
    .icon_item("minecraft:diamond_axe")
    .desc(TextBuilder("completion.killer.kill_all_runners.milestone_1.desc.1")
        .color("green")
        .translate("Achieve 5 **Merciless Victories**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_all_runners")))

make_milestone(25, (AdvancementBuilder("completion:killer/kill_all_runners/milestone_2")
    .translate_title("No Traces")
    .icon_item("minecraft:netherite_axe")
    .desc(TextBuilder("completion.killer.kill_all_runners.milestone_2.desc.1")
        .color("green")
        .translate("Achieve 25 **Merciless Victories**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_all_runners/milestone_1")))

make_milestone(50, (AdvancementBuilder("completion:killer/kill_all_runners/milestone_3")
    .translate_title("Overhunting")
    .icon_item("minecraft:crossbow", {"charged_projectiles":[{id:"minecraft:arrow",count:1}]})
    .desc(TextBuilder("completion.killer.kill_all_runners.milestone_3.desc.1")
        .color("green")
        .translate("Achieve 50 **Merciless Victories**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_all_runners/milestone_2")))

make_milestone(100, (AdvancementBuilder("completion:killer/kill_all_runners/milestone_4")
    .translate_title("Extinction Event")
    .icon_item("minecraft:crossbow", {"charged_projectiles":[{id:"minecraft:firework_rocket",count:1,components:{"minecraft:fireworks":{flight_duration:1}}}]})
    .desc(TextBuilder("completion.killer.kill_all_runners.milestone_4.desc.1")
        .color("green")
        .translate("Achieve 100 **Merciless Victories**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_all_runners/milestone_3")))