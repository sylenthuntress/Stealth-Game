append function_tag event:take_damage {
    "values": [(~/)]
}

execute if entity @s[tag=cosmetic.disable_cosmetics] run return fail

function #~/ # Fire listeners