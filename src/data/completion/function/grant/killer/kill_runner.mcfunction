from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:on_kill {"values": [(~/)]}

advancement grant @s only (AdvancementBuilder("completion:killer/kill_runner")
    .translate_title("Bug Squasher")
    .icon_item("minecraft:gold_nugget")
    .desc(TextBuilder("completion.killer.kill_twice.desc.1")
        .color("green")
        .translate("Kill a runner for the first time.")
        .build())
    .show_toast()
    .parent("completion:killer/root")
    .build())

def make_milestone(goal, milestone):
    criteria = []
    for n in range(1, goal+1):
        criteria.append(f"progress_{n}")
    milestone = milestone.criteria(*criteria).build()

    append function_tag event:on_kill {"values": [(~/)]}
    for n in reversed(range(2, goal+1)):
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run advancement grant @s only milestone f"progress_{n}"
    advancement grant @s only milestone progress_1

make_milestone(5, (AdvancementBuilder("completion:killer/kill_runner/milestone_1")
    .translate_title("Exterminator")
    .icon_item("minecraft:gold_ingot")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_1.desc.1")
        .color("green")
        .translate("Kill 5 runners.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_runner")))

make_milestone(25, (AdvancementBuilder("completion:killer/kill_runner/milestone_2")
    .translate_title("Task Force")
    .icon_item("minecraft:gold_block")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_2.desc.1")
        .color("green")
        .translate("Kill 25 runners.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_runner/milestone_1")))

make_milestone(50, (AdvancementBuilder("completion:killer/kill_runner/milestone_3")
    .translate_title("Of the Hunt")
    .icon_item("minecraft:netherite_ingot")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_3.desc.1")
        .color("green")
        .translate("Kill 50 runners.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_runner/milestone_2")))

make_milestone(100, (AdvancementBuilder("completion:killer/kill_runner/milestone_4")
    .translate_title("Extinction Event")
    .icon_item("minecraft:netherite_block")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_4.desc.1")
        .color("green")
        .translate("Kill 100 runners.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:killer/kill_runner/milestone_3")))