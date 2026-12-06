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