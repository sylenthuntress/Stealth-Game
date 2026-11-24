advancement ~/ {
    "criteria": {
        "requirement": {
            "trigger": "minecraft:player_interacted_with_entity",
            "conditions": {
                "entity": {
                    "type": "minecraft:entity_properties",
                    "entity": "this",
                    "predicate": {
                        "minecraft:entity_type": "minecraft:interaction",
                        "minecraft:nbt": "{Tags:[\"lobby.menu.credits.interaction\"]}"
                    }
                }
            }
        }
    },
    "rewards": {
        "function": (~/)
    }
}

advancement revoke @s only ~/

function menu:dialog/credits/main
execute if score @s lobby.credits.play_music matches ..29 run scoreboard players set @s lobby.credits.play_music 29