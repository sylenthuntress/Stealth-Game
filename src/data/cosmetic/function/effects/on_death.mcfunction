append function_tag event:on_death {
    "values": [(~/)]
}

execute if entity @s[tag=cosmetic.disable_cosmetics] run return fail

function #~/ # Fire listeners