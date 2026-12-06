scoreboard players add @s time.player.recovery_timer 54
attribute @s minecraft:movement_speed modifier add game:gameplay/killer/recovery -0.585 add_multiplied_base
attribute @s minecraft:attack_damage modifier add game:gameplay/killer/recovery -1 add_multiplied_base
attribute @s minecraft:attack_speed modifier add game:gameplay/killer/recovery -1 add_multiplied_base

effect give @s[predicate=util:is_in_water] minecraft:blindness 3 0 true

item modify entity @s items:backdoor {
    "type": "minecraft:sequence",
    "functions": [
        {
            "type": "minecraft:set_components",
            "components": {
                "!consumable": {},
                "custom_data": {
                    "item.prevent_loss": true,
                    "item.killer.backdoor": true
                }
            }
        },
        {
            "type": "minecraft:set_name",
            "entity": "this",
            "name": {
                "color": "dark_gray",
                "translate": "item.killer.backdoor.disabled",
                "italic": true
            }
        }
    ]
}
