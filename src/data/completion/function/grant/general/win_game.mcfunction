from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:game/winner {"values": [(~/)]}

advancement grant @s only (AdvancementBuilder("completion:general/win_game")
    .translate_title("Learning the Ropes")
    .icon_item("minecraft:gold_nugget")
    .desc(TextBuilder("completion.general.win_game.desc.1")
        .color("green")
        .translate("Win your first match.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/root")
    .build())

def make_milestone(goal, milestone):
    criteria = []
    for n in range(1, goal+1):
        criteria.append(f"progress_{n}")
    milestone = milestone.criteria(*criteria).build()

    for n in reversed(range(2, goal+1)):
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run advancement grant @s only milestone f"progress_{n}"
    advancement grant @s only milestone progress_1

make_milestone(5, (AdvancementBuilder("completion:general/win_game/milestone_1")
    .translate_title("Talented")
    .icon_item("minecraft:gold_ingot")
    .desc(TextBuilder("completion.general.win_game.milestone_1.desc.1")
        .color("green")
        .translate("Win 5 matches*.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/win_game")))

make_milestone(25, (AdvancementBuilder("completion:general/win_game/milestone_2")
    .translate_title("Veteran")
    .icon_item("minecraft:golden_sword")
    .desc(TextBuilder("completion.general.win_game.milestone_2.desc.1")
        .color("green")
        .translate("Win 25 matches.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/win_game/milestone_1")))

make_milestone(50, (AdvancementBuilder("completion:general/win_game/milestone_3")
    .translate_title("Competitive")
    .icon_item("minecraft:golden_chestplate")
    .desc(TextBuilder("completion.general.win_game.milestone_3.desc.1")
        .color("green")
        .translate("Win 50 matches.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/win_game/milestone_2")))

make_milestone(100, (AdvancementBuilder("completion:general/win_game/milestone_4")
    .translate_title("Throne God")
    .icon_item("minecraft:gold_block")
    .desc(TextBuilder("completion.general.win_game.milestone_4.desc.1")
        .color("green")
        .translate("Win 100 matches.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/win_game/milestone_3")))