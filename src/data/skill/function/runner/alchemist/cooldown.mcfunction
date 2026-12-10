advancement ~/ {
  "criteria": {
    "requirement": {
      "trigger": "minecraft:tick",
      "conditions": {
        "player": {
            "type": "minecraft:all_of",
            "terms": [
                {
                    "type": "minecraft:entity_properties",
                    "entity": "this",
                    "predicate": {
                        "minecraft:entity_tags": {
                            "any_of": [],
                            "all_of": [
                                "skill.runner.alchemist"
                            ]
                        }
                    }
                },
                {
                    "type": "minecraft:entity_scores",
                    "entity": "this",
                    "scores": {
                        "skill.runner.alchemist.cooldown": {
                            "min": 1
                        }
                    }
                }
            ]   
        }
      }
    }
  },
  "rewards": {
    "function": (~/)
  }
}

advancement revoke @s only ~/

scoreboard players remove @s skill.runner.alchemist.cooldown 1

scoreboard players operation #display time.display_sec = @s skill.runner.alchemist.cooldown
scoreboard players operation #display time.display_sec /= #20 math.const

item modify entity @s ./blinding_flask ./disable_blinding_flask
item modify entity @s ./stagger_flask ./disable_stagger_flask
item modify entity @s ./blinding_flask_cooldown ./set_cooldown
item modify entity @s ./stagger_flask_cooldown ./set_cooldown

execute if score @s skill.runner.alchemist.cooldown matches 0 at @s run function ~/end:
    scoreboard players reset @s skill.runner.alchemist.cooldown
    item modify entity @s ./blinding_flask_cooldown ./enable_blinding_flask
    item modify entity @s ./stagger_flask_cooldown ./enable_stagger_flask
    playsound minecraft:block.brewing_stand.brew player @s ~ ~ ~ 1 1.5