# Set Variables
scoreboard players set #gamestate gamestate.round_active 1
scoreboard players reset #time time.start_sequence

# Set timer
execute store result score #time time.round_timer run function util:get/base_timer
execute store result bossbar game:time/round_timer max run scoreboard players get #time time.round_timer
execute store result bossbar game:time/round_timer value run scoreboard players get #time time.round_timer
bossbar set game:time/endgame_timer players
bossbar set game:time/round_timer players @a[tag=game.viewing]
scoreboard players reset #time time.endgame_timer

execute as @a[tag=game.playing] at @s run function game:round/start_moving:
    function menu:dialog/close
    attribute @s minecraft:movement_speed modifier remove game:round/start_sequence
    attribute @s minecraft:jump_strength modifier remove game:round/start_sequence

    execute if entity @s[scores={game.player.team_id=2}] run function game:gameplay/killer/get_backdoor

    # Enable cosmetics
    function cosmetic:selection/add_tags
    function cosmetic:add_equipment

    # Enable skills
    function skill:skill/on_enable
    function event:skill/on_enable

    # Play FX
    playsound minecraft:entity.experience_orb.pickup ui @s ~ ~ ~ 1 1

# Announce round start
function skill:announcement/announce_skills

# Play event
execute as @a run function event:round/start