from util:constants import axes

function ~/tick:
    append function_tag level:segment/tick {
        "values": [(~/)]
    }

    execute unless entity @s[tag=segment_entity.hazard.gust_launcher] run return fail
    execute unless score @s hazard.gust_launcher.timer matches 1.. if entity @p[distance=...8] run function ./launch
    execute unless score @s hazard.gust_launcher.timer matches 1.. unless entity @e[type=breeze_wind_charge,tag=segment_entity.hazard.gust_launcher.charge,distance=..1] run scoreboard players set @s hazard.gust_launcher.timer 100
    execute unless score @s hazard.gust_launcher.timer matches 1.. if block ~ ~-0.1 ~ big_dripleaf[tilt=partial] run scoreboard players set @s hazard.gust_launcher.timer 100
    function ./launch:
        kill @n[type=breeze_wind_charge,tag=segment_entity.hazard.gust_launcher.charge,distance=..1]

        for axis in axes:
            execute positioned ~ ~-0.1 ~ if block ~ ~ ~ big_dripleaf[facing=axis] unless block ~ ~ ~ big_dripleaf[tilt=full] run setblock ~ ~ ~ big_dripleaf[tilt=full,facing=axis]
        scoreboard players set @s hazard.gust_launcher.timer 100

        execute as @p[distance=...8] run function ./reset_momentum:
            tp @s ~ 0 ~
            tp @s ~ ~.5 ~

        summon breeze_wind_charge ~ ~ ~ {acceleration_power:10d,Motion:[0.0,-10.0,0.0]}
        execute if entity @s[tag=segment_entity.hazard.gust_launcher.strong] run summon breeze_wind_charge ~ ~ ~ {acceleration_power:10d,Motion:[0.0,-10.0,0.0]}

    execute unless score @s hazard.gust_launcher.timer matches 1.. if block ~ ~ ~ big_dripleaf run particle minecraft:happy_villager ~ ~ ~ 0.2 0 0.2 0.1 1 normal @a
    execute unless score @s hazard.gust_launcher.timer matches 1.. unless block ~ ~ ~ big_dripleaf run particle minecraft:small_gust ~ ~ ~ 0.2 0 0.2 0.01 1 normal @a

    scoreboard players remove @s[scores={hazard.gust_launcher.timer=1..}] hazard.gust_launcher.timer 1
    for axis in axes:
            execute if score @s hazard.gust_launcher.timer matches 1.. if block ~ ~-0.1 ~ big_dripleaf[facing=axis] run setblock ~ ~-0.1 ~ big_dripleaf[tilt=full,facing=axis]
    execute if score @s hazard.gust_launcher.timer matches 0 run function ./end_cooldown:
        scoreboard players reset @s hazard.gust_launcher.timer
        summon breeze_wind_charge ~ ~ ~ {Tags:["segment_entity","segment_entity.hazard.gust_launcher.charge"]}

        for axis in axes:
            execute if block ~ ~-0.1 ~ big_dripleaf[facing=axis] run setblock ~ ~-0.1 ~ big_dripleaf[tilt=none,facing=axis]

function ~/place:
    fill ~ ~ ~ ~ ~ ~ air replace minecraft:command_block
    execute positioned ~ ~-.1 ~ if block ~ ~ ~ air run return run function ~/
    execute positioned ~ ~-.1 ~ if block ~ ~ ~ #minecraft:trapdoors run return run function ~/
    execute positioned ~ ~-.1 ~ if block ~ ~ ~ #minecraft:wool_carpets run return run function ~/
    summon marker ~ ~ ~ {Tags:["segment_entity","segment_entity.hazard.gust_launcher","segment_entity.ticking"]}
    summon breeze_wind_charge ~ ~ ~ {Tags:["segment_entity","segment_entity.hazard.gust_launcher.charge"]}

function ~/place_strong:
    fill ~ ~ ~ ~ ~ ~ air replace minecraft:command_block
    execute positioned ~ ~-.1 ~ if block ~ ~ ~ air run return run function ~/
    execute positioned ~ ~-.1 ~ if block ~ ~ ~ #minecraft:trapdoors run return run function ~/
    execute positioned ~ ~-.1 ~ if block ~ ~ ~ #minecraft:wool_carpets run return run function ~/
    summon marker ~ ~ ~ {Tags:["segment_entity","segment_entity.hazard.gust_launcher","segment_entity.hazard.gust_launcher.strong","segment_entity.ticking"]}
    summon breeze_wind_charge ~ ~ ~ {Tags:["segment_entity","segment_entity.hazard.gust_launcher.charge"]}
