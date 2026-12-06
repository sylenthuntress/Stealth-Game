advancement ~/ {
    "criteria": {
        "s": {
            "trigger": "minecraft:any_block_use",
            "conditions": {
                "player": {
                    "type": "minecraft:entity_properties",
                    "entity": "this",
                    "predicate": {
                        "minecraft:entity_tags": {
                            "all_of": [
                                "game.playing"
                            ]
                        }
                    }
                },
                "location": {
                    "type": "minecraft:location_check",
                    "predicate": {
                        "block": {
                            "blocks": "#minecraft:wooden_shelves"
                        }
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

execute anchored eyes rotated as @s run function ~/find_shelf:
    execute if block ~ ~ ~ #minecraft:wooden_shelves if slots block ~ ~ ~ {type:"minecraft:filtered",slot_source:{type:"minecraft:slot_range",slots:"container.*"},item_filter:{predicates:{custom_data:{"item.prevent_loss": true}}}} run return run function ./take_item:
        item replace entity @s weapon.mainhand from block ~ ~ ~ {type:"minecraft:filtered",slot_source:{type:"minecraft:slot_range",slots:"container.*"},item_filter:{predicates:{custom_data:{"item.prevent_loss": true}}}}
        item fill block ~ ~ ~ {type:"minecraft:filtered",slot_source:{type:"minecraft:slot_range",slots:"container.*"},item_filter:{predicates:{custom_data:{"item.prevent_loss": true}}}} with air
    execute positioned ^ ^ ^.5 as @s[distance=..5] run function ~/