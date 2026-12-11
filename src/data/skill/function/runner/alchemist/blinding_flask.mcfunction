function ~/throw:
    ## Spawn a projectile after using the item
    advancement ~/: {
        "criteria": {
            "requirement": {
                "trigger": "minecraft:consume_item",
                "conditions": {
                    "item": {
                        "predicates": {
                            "minecraft:custom_data": "{skill.runner.alchemist.blinding_flask: true}"
                        }
                    }
                }
            }
        },
        "rewards": {
            "function": (~/)
        }
    }

    function #event:skill/runner/alchemist/blinding_flask/throw

    scoreboard players remove @s skill.runner.alchemist.count 1
    scoreboard players set @s skill.runner.alchemist.cooldown 600
    advancement revoke @s only ~/

    item modify entity @s ./stagger_flask util:decrement # Consume one use of the other flask

    summon snowball ~ ~1 ~ {Tags:["skill.runner.alchemist.blinding_flask","entity.round_clear","this.projectile"],Item:{id:"minecraft:coal",count:1,components:{"minecraft:item_model":"hide_and_squeak:blinding_flask"}}}
    execute rotated as @s positioned 0.0 0.0 0.0 positioned ^ ^ ^1.5 summon area_effect_cloud store success entity @s Duration int 1 run data modify entity @n[type=snowball,tag=this.projectile] Motion set from entity @s Pos
    data modify entity  @n[type=snowball,tag=this.projectile] Owner set from entity @s UUID
    summon marker ~ ~ ~ {Tags:["skill.runner.alchemist.flask","skill.runner.alchemist.blinding_flask"]}
    ride @n[type=marker,tag=skill.runner.alchemist.flask] mount @n[type=snowball,tag=this.projectile]

    tag @n[tag=this.projectile] remove this.projectile

    playsound minecraft:entity.snowball.throw player @s ~ ~ ~ 1 1
    playsound minecraft:block.brewing_stand.brew player @s ~ ~ ~ 1 2

function ~/throw_item:
    ## Spawn a projectile after dropping the item
    append function_tag items:process_special {"values": [(~/)]}
    execute unless items entity @s contents *[custom_data~{skill.runner.alchemist.blinding_flask: true}] run return fail

    execute on origin run item modify entity @s ./stagger_flask util:decrement # Consume one use of the other flask

    summon snowball ~ ~ ~ {Tags:["skill.runner.alchemist.blinding_flask","this.projectile"],Item:{id:"minecraft:coal",count:1,components:{"minecraft:item_model":"hide_and_squeak:blinding_flask"}}}
    data modify entity @n[type=snowball,tag=skill.runner.alchemist.flask] Motion set from entity @s Motion
    data modify entity @n[type=snowball,tag=skill.runner.alchemist.flask] Owner set from entity @s Thrower
    summon marker ~ ~ ~ {Tags:["skill.runner.alchemist.flask","skill.runner.alchemist.blinding_flask"]}
    ride @n[type=marker,tag=skill.runner.alchemist.flask] mount @n[type=snowball,tag=this.projectile]

    execute on origin at @s expand:
        function #event:skill/runner/alchemist/blinding_flask/throw
        scoreboard players set @s skill.runner.alchemist.cooldown 600
        playsound minecraft:entity.snowball.throw player @s ~ ~ ~ 1 1
        playsound minecraft:block.brewing_stand.brew player @s ~ ~ ~ 1 2

    kill @s

function ~/tick:
  ## Run the main function every tick
  advancement ~/ {
    "criteria": {
      "requirement": {
        "trigger": "minecraft:tick",
        "conditions": {
          "player": {
            "type": "minecraft:entity_properties",
            "entity": "this",
            "predicate": {
              "minecraft:entity_tags": {
                "any_of": [
                  "skill.runner.alchemist"
                ]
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

  tag @s add this.selector
  execute as @e[tag=skill.runner.alchemist.blinding_flask] at @s run function ~/entity:
      ## If blinding flasks are owned by the player, they run this every tick
      execute on origin unless entity @s[tag=this.selector] run return fail # Guard-return to compare player with the flask's origin
      function #event:skill/runner/alchemist/blinding_flask/tick

      ## If killer is within range, land flask
      execute as @s[type=snowball] if entity @a[team=killer,distance=..3] run return run function ~/land:
          execute on origin run function #event:skill/runner/alchemist/blinding_flask/land
          effect give @a[team=killer,distance=..3] minecraft:blindness 5 0 false
          effect give @a[team=killer,distance=..3] minecraft:darkness 5 0 false
          execute as @a[team=killer,distance=..3] at @s run function #event:skill/runner/alchemist/blinding_flask/debuff
          scoreboard players add this.selected time.player.assist_timer 240

          tellraw @a[tag=game.viewing] {"translate":"skill.runner.alchemist.land_blinding_flask","color":"#5c3561","with":[{"selector":"@a[team=killer,distance=..3]"}]}
          particle minecraft:large_smoke ~ ~ ~ 0.4 0.4 0.4 0.01 32 normal @a[tag=game.viewing]
          playsound minecraft:block.glass.break player @a[tag=game.viewing] ~ ~ ~ 1 1.7
          playsound minecraft:entity.squid.squirt player @a[tag=game.viewing] ~ ~ ~ 1 2
          execute on passengers run kill @s
          kill @s

      ## If the snowball disappears, kill marker and play miss FX
      execute as @s[type=marker] unless predicate {type:"minecraft:entity_properties",entity:"this",predicate:{vehicle:{}}} function ~/miss:
          execute on origin run function #event:skill/runner/alchemist/blinding_flask/miss
          playsound minecraft:block.glass.break player @a[tag=game.viewing] ~ ~ ~ 1 0.8
          kill @s
          
  tag @s remove this.selector