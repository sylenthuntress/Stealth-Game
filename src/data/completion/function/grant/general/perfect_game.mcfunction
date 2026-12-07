from util:builders import TextBuilder
from completion:builder import AdvancementBuilder
from cosmetic:registry import cosmetics

append function_tag event:game/winner {"values": [(~/)]}
## Check perfect game
execute unless entity @s[tag=flag.perfect_game] run return fail
tag @s remove flag.perfect_game

advancement grant @s only (AdvancementBuilder("completion:general/perfect_game")
    .translate_title("Beginner's Luck")
    .icon_item("minecraft:diamond")
    .desc(TextBuilder("completion.general.perfect_game.desc.1")
        .color("green")
        .translate("Win a **Perfect Game**; finish a match without dying, or letting a single runner live.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/win_game")
    .build())

function completion:internal/general/perfect_game/kill_all_runners:
    append function_tag event:round/end {"values": [(~/)]}
    execute unless score #gamestate gamestate.crossed_finish matches 1 run return fail
    execute unless entity @s[scores={game.player.team_id=2}] run return fail
    tag @s add flag.has_lost
function completion:internal/general/perfect_game/cross_finish:
    append function_tag event:round/end {"values": [(~/)]}
    execute if score @s gamestate.crossed_finish matches 1 run return fail
    tag @s add flag.has_lost

function completion:internal/general/perfect_game/clear_flags:
    append function_tag event:game/start {"values": [(~/)]}
    append function_tag event:game/end {"values": [(~/)]}
    tag @s[tag=!flag.has_lost] add flag.perfect_game
    tag @s remove flag.has_lost

def make_milestone(goal, milestone):
    criteria = []
    for n in range(1, goal+1):
        criteria.append(f"progress_{n}")
    milestone = milestone.criteria(*criteria).build()

    for n in reversed(range(2, goal+1)):
        execute unless entity @s[advancements={milestone={f"progress_{n-1}"=false}}] run advancement grant @s only milestone f"progress_{n}"
    advancement grant @s only milestone progress_1

make_milestone(5, (AdvancementBuilder("completion:general/perfect_game/milestone_1")
    .translate_title("Prodigy")
    .icon_item("minecraft:diamond_sword")
    .desc(TextBuilder("completion.general.perfect_game.milestone_1.desc.1")
        .color("green")
        .translate("Win 5 **Perfect Games**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/perfect_game")))

make_milestone(25, (AdvancementBuilder("completion:general/perfect_game/milestone_2")
    .translate_title("Untouchable")
    .icon_item("minecraft:diamond_chestplate")
    .desc(TextBuilder("completion.general.perfect_game.milestone_2.desc.1")
        .color("green")
        .translate("Win 25 **Perfect Games**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/perfect_game/milestone_1")))

make_milestone(50, (AdvancementBuilder("completion:general/perfect_game/milestone_3")
    .translate_title("Perfectionist")
    .icon_item("minecraft:diamond_block")
    .desc(TextBuilder("completion.general.perfect_game.milestone_3.desc.1")
        .color("green")
        .translate("Win 50 **Perfect Games**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/perfect_game/milestone_2")))

make_milestone(100, (AdvancementBuilder("completion:general/perfect_game/milestone_4")
    .translate_title("Constellation")
    .icon_item("minecraft:nether_star")
    .desc(TextBuilder("completion.general.perfect_game.milestone_4.desc.1")
        .color("green")
        .translate("Win 100 **Perfect Games**.")
        .build())
    .show_toast()
    .frame("challenge")
    .parent("completion:general/perfect_game/milestone_3")))