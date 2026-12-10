append function_tag event:skill/on_enable {
    "values": [(~/)]
}

execute unless entity @s[tag=skill.killer.trapper] run return fail

function ./give_item
scoreboard players add @s skill.killer.trapper.count 1