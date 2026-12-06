from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:cross_finish {"values": [(~/)]}

advancement grant @s only (AdvancementBuilder("completion:runner/cross_finish")
    .translate_title("Testing Complete")
    .icon_item("minecraft:gold_nugget")
    .desc(TextBuilder("completion.runner.cross_finish.desc.1")
        .color("green")
        .translate("Reach the finish line for the first time.")
        .build())
    .show_toast()
    .parent("completion:runner/root")
    .build())

def make_milestone(goal, milestone):
    criteria = []
    for n in range(1, goal+1):
        criteria.append(f"progress_{n}")
    milestone = milestone.criteria(*criteria).build()

    append function_tag event:cross_finish {"values": [(~/)]}
    for n in reversed(range(2, goal+1)):
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run advancement grant @s only milestone f"progress_{n}"
    advancement grant @s only milestone progress_1

make_milestone(5, (AdvancementBuilder("completion:runner/cross_finish/milestone_1")
    .translate_title("Escape Artist")
    .icon_item("minecraft:gold_ingot")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_1.desc.1")
        .color("green")
        .translate("Reach the finish line 5 times.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:runner/cross_finish")))

make_milestone(25, (AdvancementBuilder("completion:runner/cross_finish/milestone_2")
    .translate_title("Out of Control")
    .icon_item("minecraft:gold_block")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_2.desc.1")
        .color("green")
        .translate("Reach the finish line 25 times.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:runner/cross_finish/milestone_1")))

make_milestone(50, (AdvancementBuilder("completion:runner/cross_finish/milestone_3")
    .translate_title("Beyond Containment")
    .icon_item("minecraft:netherite_ingot")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_3.desc.1")
        .color("green")
        .translate("Reach the finish line 50 times.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:runner/cross_finish/milestone_2")))

make_milestone(100, (AdvancementBuilder("completion:runner/cross_finish/milestone_4")
    .translate_title("Keter-Class Rodent")
    .icon_item("minecraft:netherite_block")
    .desc(TextBuilder("completion.runner.cross_finish.milestone_4.desc.1")
        .color("green")
        .translate("Reach the finish line 100 times.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:runner/cross_finish/milestone_3")))