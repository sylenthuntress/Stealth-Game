from bolt_expressions import Scoreboard, Data
damage_taken = Scoreboard("data.damage_taken")
total_damage = Scoreboard("game.player.damage")
prev_damage = Scoreboard("game.player.prev_damage")
injuries = Scoreboard("game.player.injury")
kill_threshold = Scoreboard("game.player.kill_threshold")

# Remove tag when skill is disabled
function ./on_disable:
    append function_tag event:skill/on_disable {
        "values": [(~/)]
    }

    tag @s remove skill.runner.undying.is_reviving

# Begin revival process upon death
function ./on_death:
    append function_tag event:on_death: {
        "values": [(~/)]
    }

    execute unless entity @s[tag=skill.runner.undying] run return fail

    gamemode adventure @s
    team join runner
    tag @s add skill.runner.undying.is_reviving

    tag @s add skill.disable_skills
    tag @s add cosmetic.disable_cosmetics
    function animation:undying/ghost/summon {args: {}}
    clear @s

    tag @s add skill.silence
    total_damage["@s"] = 0
    damage_taken["@s"] = 0
    injuries["@s"] = 0

    function player:prepare_store
    data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.revival_progress set value 0.0
    execute store result storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.required_progress float 1.5 run scoreboard players get #gamestate gamestate.runners

function ./process_damage:
    append function_tag event:process_damage: {
        "values": [(~/)]
    }

    execute unless entity @s[tag=skill.runner.undying.is_reviving] run return fail

    total_damage["@s"] += damage_taken["@s"]
    damage_taken["@s"] = 0

function ./cross_band:
    ## Prevent the player from progressing while reviving
    append function_tag event:cross_band: {
        "values": [(~/)]
    }

    execute unless entity @s[tag=skill.runner.undying.is_reviving] run return fail

    scoreboard players remove @s game.player.band_progression 1
    execute if score @s game.player.band_progression = #gamestate gamestate.band_progression run scoreboard players remove @s game.player.band_progression 1

function ./cross_finish:
    ## Prevent the player from escaping while reviving
    append function_tag event:cross_finish: {
        "values": [(~/)]
    }

    execute unless entity @s[tag=skill.runner.undying.is_reviving] run return fail

    function ./fail_revive

function ./process_points:
    ## Bring you closer to reviving as you gain points or cross bands
    append function_tag event:process_points: {
        "values": [(~/)]
    }

    execute unless entity @a[tag=skill.runner.undying.is_reviving] run return fail
    execute unless entity @s[team=runner] run return fail

    tag @s[tag=!skill.runner.undying.is_reviving] add this.contributor
    execute unless entity @s[tag=skill.runner.undying.is_reviving] as @p[tag=skill.runner.undying.is_reviving] at @s run return run function ~/
    playsound minecraft:block.end_portal_frame.fill master @s ~ ~ ~ 1 1
    function player:prepare_store
    execute as @p[tag=this.contributor] run data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.revival_progress set compute bolt float (
        storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.revival_progress
            + score this game.player.due_points / 10
    )

    tag @a remove this.contributor
    scoreboard players set @s game.player.due_points 0

    execute if predicate {
        "type": "minecraft:int_value_check",
        "value": {"type": "minecraft:storage", "storage": "player:data", "path": "players[-1].skills[{\"id\":\"skill:runner/undying\"}].RoundData.revival_progress"}, 
        "test": {"min": 3}
    } run function ./revive:
        # Revive the player once they hit threshold
        execute function ./kill_ghost:
            execute as @e[type=item_display,tag=animation.undying.ghost.root] if score @s uid.hiding_form = @p uid.hiding_form expand:
                execute on passengers run kill @s
                kill @s

        execute as @e[type=mannequin,tag=game.runner_corpse] if score @s uid = @p uid run tag @s add this.selected
        teleport @n[type=mannequin,tag=this.selected]
        tag @s remove skill.runner.undying.is_reviving
        tag @s remove skill.disable_skills
        tag @s remove cosmetic.disable_cosmetics
        function cosmetic:add_equipment
        execute as @e[type=item_display,tag=animation.undying.ghost.root] if score @s uid.hiding_form = @p uid.hiding_form expand:
            execute on passengers run kill @s
            kill @s

        function game:gameplay/runner/update_injury

        execute at @s run playsound minecraft:item.totem.use master @a[tag=game.viewing] ~ ~ ~ 1 1 1
        execute at @s run playsound minecraft:entity.wither.spawn player @a[tag=game.viewing] ~ ~ ~ 0.5 2 0.5
        execute as @n[type=mannequin,tag=this.selected] at @s run function game:gameplay/runner/kill_corpse
        tellraw @a[tag=game.viewing] {"color":"#56add8","translate":"skill.runner.undying.revive","with":[{"selector":"@s"}]}
        
        scoreboard players reset @s skill.runner.medic.revive_uid

        ## Fire listeners
        function #event:skill/runner/undying/on_revive
        function event:on_revived

# Run main tick function if 'reviving' tag is present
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
                "skill.runner.undying.is_reviving"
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

advancement revoke @s only ~/
execute at @s as @e[type=mannequin,tag=game.runner_corpse] if score @s uid = @p uid run tag @s add this.selected

function player:prepare_store
execute store result score @s total_damage run compute bolt float (score this total_damage
    + storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.timer 
        % (10 * storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.required_progress + 1)
        / (10 * storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.required_progress))

data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.timer set compute bolt integer (
    storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.timer + 1
)

execute function ./reviving_fx:
    ## Show actionbar
    ### Generate hearts to pass into actionbar
    function player:prepare_store
    data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.hearts set value []
    data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.revival_progress set from 
        storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.revival_progress
    data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.required_progress set compute bolt float (
        storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.required_progress
            - storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.revival_progress
    )
    execute function ./make_hearts:
        make_empty_hearts = {"type": "minecraft:int_value_check", "value": {"type": "minecraft:storage", "storage": "player:data", "path": "players[-1].skills[{\"id\":\"skill:runner/undying\"}].RoundData.actionbar.revival_progress"}, "test": 0}
        execute unless predicate make_empty_hearts expand:
            #### Generate complete hearts
            heartbeat_check = {
                "type": "minecraft:int_value_check",
                "value": {"type": "minecraft:mod", "left": {"type": "minecraft:storage", "storage": "player:data", "path": "players[-1].skills[{\"id\":\"skill:runner/undying\"}].RoundData.timer"}, "right": 20}, 
                "test": {"min": 0, "max": 10}
            }
            execute if predicate heartbeat_check run data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.hearts append value {"text":"❤","color":"#106189","bold":false}
            execute unless predicate heartbeat_check run data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.hearts append value {"text":"♥","color":"#106189","bold":false}
            data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.revival_progress set compute bolt float (
                storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.revival_progress - 1
            )
        execute if predicate make_empty_hearts expand: 
            #### Generate empty hearts
            data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.hearts append value {"text":"♡","color":"#4087ab","bold":false}
            data modify storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.required_progress set compute bolt float (
                ceil(storage player:data players[-1].skills[{"id":"skill:runner/undying"}].RoundData.actionbar.required_progress - 1)
            )
        ### Iterate for all hearts
        execute if predicate {
            "type": "minecraft:float_value_check",
            "value": {"type": "minecraft:storage", "storage": "player:data", "path": "players[-1].skills[{\"id\":\"skill:runner/undying\"}].RoundData.actionbar.revival_progress"}, 
            "test": {"min": 1}
        } run return run function ~/
        execute if predicate {
            "type": "minecraft:float_value_check",
            "value": {"type": "minecraft:storage", "storage": "player:data", "path": "players[-1].skills[{\"id\":\"skill:runner/undying\"}].RoundData.actionbar.required_progress"}, 
            "test": {"min": 1}
        } run function ~/
    ### Pass hearts into dynamic actionbar
    function render:actionbar/set_actionbar {"duration": 2, "text": {
        "color": "gray",
        "translate": "skill.runner.undying.display_hearts",
        "with": [
            {
                "color": "#013e5d",
                "bold": true,
                "italic": false, 
                "translate": "skill.cooldown",
                "with": [
                    {
                        "nbt": "players[-1].skills[{'id':'skill:runner/undying'}].RoundData.actionbar.hearts", 
                        "storage": "player:data", 
                        "interpret": true
                    }
                ]
            }
        ]
    }}

    ## Play sounds
    differential = Scoreboard("var.differential")
    scoreboard objectives add var.differential dummy
    differential["#var"] = kill_threshold["@s"] - total_damage["@s"]
    i = 0
    default_threshold = 300
    fx_rate = 2
    for n in range(default_threshold):
        if n % fx_rate == 0:
            if differential["#var"] == n:
                execute at @n[type=mannequin,tag=this.selected] run playsound minecraft:particle.soul_escape master @s ~ ~ ~ 0 (2.0 - i/((default_threshold/fx_rate)/1.5)) (0 + i/(default_threshold/fx_rate))
            i += 1
    i = 0
    for n in range(default_threshold):
        if n % fx_rate == 0:
            if differential["#var"] == n:
                playsound minecraft:particle.soul_escape master @a[distance=.1..,tag=game.viewing] ~ ~ ~ (0.5 + i/(default_threshold/fx_rate)) (2.0 - i/((default_threshold/fx_rate)/1.5))
            i += 1

    ## Manage ghost
    execute as @e[type=item_display,tag=animation.undying.ghost.root] if score @s uid.hiding_form = @p uid.hiding_form run tag @s add this.display
    execute unless predicate util:is_sneaking as @n[type=item_display,tag=this.display] facing entity @s eyes run function ./sync_ghost:
        execute as @s[tag=animation.undying.ghost.animation.hide.playing] if entity @p[tag=hiding] run function animation:undying/ghost/animations/idle/tween {duration: 22, to_frame: 0}
        execute if entity @p[tag=!hiding] run function animation:undying/ghost/animations/idle/resume {args: {}}
        execute as @s[distance=..0.124] run return 1

        function animation:undying/ghost/animations/idle/next_frame
        execute positioned ^ ^ ^.25 facing entity @s eyes run function ~/
    execute if entity @s[predicate=util:is_sneaking,tag=hiding] as @n[type=item_display,tag=this.display,tag=animation.undying.ghost.animation.idle.playing] run function animation:undying/ghost/animations/hide/tween {duration: 1, to_frame: 0}
    
    execute as @n[tag=this.display,distance=0.125..] expand:
        rotate @s facing entity @p eyes
        at @s run rotate @s ~ 0
        tp @s ~ ~ ~

    percentage = Scoreboard("math.percentage")
    percentage["#math.percentage"] = 100 - ((differential["#var"] * 100) / kill_threshold["@s"])
    if percentage["#math.percentage"] >= 25:
        execute as @n[type=item_display,tag=this.display] run function animation:undying/ghost/variants/torn/apply
    if percentage["#math.percentage"] >= 50:
        execute as @n[type=item_display,tag=this.display] run function animation:undying/ghost/variants/weathered/apply
    if percentage["#math.percentage"] >= 75:
        execute as @n[type=item_display,tag=this.display] run function animation:undying/ghost/variants/tattered/apply

    tag @e remove this.display
    scoreboard objectives remove var.differential

if total_damage["@s"] >= kill_threshold["@s"]:
    ## Fail to revive the player if they reach 0% health
    execute function ./fail_revive:
        function ./kill_ghost

        gamemode spectator @s
        team join dead
        playsound minecraft:block.candle.extinguish master @a ~ ~ ~ 0.7 1
        particle soul ~ ~ ~ 0.2 0.2 0.2 0.1 10 normal
        tag @s remove skill.runner.undying.is_reviving
        tag @s remove skill.disable_skills
        tag @s remove cosmetic.disable_cosmetics

        ## Fire listeners
        function #event:skill/runner/undying/fail_revive

tag @e[type=mannequin,tag=game.runner_corpse] remove this.selected