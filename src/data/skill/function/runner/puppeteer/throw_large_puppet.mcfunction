advancement ./throw_large_puppet: {
    "criteria": {
        "requirement": {
            "trigger": "minecraft:consume_item",
            "conditions": {
                "item": {
                    "predicates": {
                        "minecraft:custom_data": "{skill.runner.puppeteer.large_puppet: true}"
                    }
                }
            }
        }
    },
    "rewards": {
        "function": (./throw_large_puppet)
    }
}

scoreboard players set @s skill.runner.puppeteer.cooldown 400
advancement revoke @s only ./throw_large_puppet

item modify entity @s {"type":"minecraft:filtered","slot_source":"util:inventory","item_filter":{"items":"minecraft:player_head","predicates":{"minecraft:custom_data":{"skill.runner.puppeteer.large_puppet":true}}}} {
    "type": "minecraft:sequence",
    "functions": [
        {
            "type": "minecraft:set_item",
            "item": "minecraft:barrier"
        },
        {
            "type": "minecraft:set_components",
            "components": {
            "minecraft:custom_data": {
                "item.prevent_loss": true,
                "skill.runner.puppeteer.large_puppet": true,
                "skill.runner.puppeteer.cooldown": true
            },
            "minecraft:item_model": "hide_and_squeak:cooldown",
            "!minecraft:consumable": {}
            }
        }
    ]
}

item modify entity @s {"type":"minecraft:filtered","slot_source":"util:inventory","item_filter":{"items":"minecraft:copper_nugget","predicates":{"minecraft:custom_data":{"skill.runner.puppeteer.small_puppet":true}}}} {
    "type": "minecraft:sequence",
    "functions": [
        {
            "type": "minecraft:set_item",
            "item": "minecraft:barrier"
        },
        {
            "type": "minecraft:set_components",
            "components": {
            "minecraft:custom_data": {
                "item.prevent_loss": true,
                "skill.runner.puppeteer.small_puppet": true,
                "skill.runner.puppeteer.cooldown": true
            },
            "minecraft:item_model": "hide_and_squeak:cooldown",
            "!minecraft:consumable": {}
            }
        }
    ]
}

summon snowball ~ ~0.7 ~ {Tags:["skill.runner.puppeteer.puppet","entity.round_clear","this.projectile"],Item:{id:"minecraft:snowball","count":1,"components":{"minecraft:item_model":"minecraft:air"}}}
execute rotated as @s positioned 0.0 0.0 0.0 positioned ^ ^ ^1.5 summon area_effect_cloud store success entity @s Duration int 1 run data modify entity @n[type=snowball,tag=this.projectile] Motion set from entity @s Pos
data modify entity @n[type=snowball,tag=this.projectile] Owner set from entity @s UUID
summon marker ~ ~ ~ {Tags:["skill.runner.puppeteer.large_puppet","skill.runner.puppeteer.puppet"]}
ride @n[type=marker,tag=skill.runner.puppeteer.large_puppet] mount @n[type=snowball,tag=this.projectile]

tag @n[tag=this.projectile] remove this.projectile

playsound minecraft:entity.snowball.throw player @s ~ ~ ~ 1 1
playsound minecraft:entity.armor_stand.place player @s ~ ~ ~ 2 1