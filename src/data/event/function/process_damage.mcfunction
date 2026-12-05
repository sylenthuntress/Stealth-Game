function ./internal/damage_context/attacker:
    advancement ~/ {
        "criteria": {
            "condition": {
            "trigger": "minecraft:entity_hurt_player",
            "conditions": {
                    "damage": {
                        "taken": {
                            "min": 0.1
                        },
                        "source_entity": {
                            "minecraft:team": "killer"
                        },
                        "type": {}
                    }
                }
            }
        },
        "rewards": {
            "function": (~/)
        }
    }

    advancement revoke @s only ~/


    # Add tag to attack target
    execute on attacker run tag @s add event.attacker

    # Add context params
    data remove storage event:data context.attacker
    execute store success storage event:data context.attacker.is_player byte 1 if entity @p[tag=event.attacker]
    execute store result storage event:data context.attacker.team_id int 1 run scoreboard players get @n[tag=event.attacker] game.player.team_id
    execute store result storage event:data context.attacker.team_id int 1 run scoreboard players get @n[tag=event.attacker] game.player.team_id

function ./internal/damage_context/amount:
    advancement ~/ {
        "criteria": {
            "condition": {
                "trigger": "minecraft:entity_hurt_player",
                "conditions": {
                    "damage": {
                        "taken": {
                            "min": 0.1
                        },
                        "source_entity": {}
                    }
                }
            }
        },
        "rewards": {
            "function": (~/)
        }
    }

    advancement revoke @s only ~/

    scoreboard players operation #var game.player.damage = @s data.damage_taken
    scoreboard players operation #var game.player.damage -= @s game.player.kill_threshold
    execute store success storage event:data context.damage.is_overkill byte 1 if score #var game.player.damage matches 0..
    
from bolt_expressions import Scoreboard, Data
damage_taken = Scoreboard("data.damage_taken")

execute at @s run function #~/ # Fire listeners
if damage_taken["@s"] > 0:
    return fail
tag @e remove event.attacker
tag @e remove event.damage