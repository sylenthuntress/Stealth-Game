# Reset map
kill @e[type=text_display,tag=band_display]
kill @e[tag=segment_entity]
kill @e[tag=gameplay.killer.backdoor.final_warp]
kill @e[type=marker,tag=level.generate.queued_step]

# Clear previous segments
scoreboard players set #segments segments.elapsed 0
scoreboard players set #segments segments.remaining 0
scoreboard players set #level level.generation.is_resetting 1
schedule function level:generate/step_clear 1t append

function ./step_clear:
    execute if data storage level:data Generated.Pieces[0] run return run function level:generate/clear with storage level:data Generated.Pieces[0]
    function level:generate/clear:
        $execute positioned $(pos_x) $(pos_y) $(pos_z) positioned ~34.5 ~10 ~5 run fill ~-$(scale_x) 41 ~-5 ~$(scale_x) ~$(scale_y) ~$(scale_z) minecraft:air
        $execute positioned $(pos_x) $(pos_y) $(pos_z) positioned ~$(scale_x) ~$(scale_y) ~$(scale_z) run fillbiome ~-$(scale_x) 41 ~-$(scale_z) ~$(scale_x) ~$(scale_y) ~$(scale_z) minecraft:the_void
        $execute positioned $(pos_x) $(pos_y) $(pos_z) positioned ~-$(scale_x) ~-$(scale_y) ~-$(scale_z) run fillbiome ~$(scale_x) 41 ~$(scale_z) ~-$(scale_x) ~-$(scale_y) ~-$(scale_z) minecraft:the_void
        $execute positioned $(pos_x) $(pos_y) $(pos_z) run forceload remove ~ ~ ~$(scale_x) ~$(scale_z)
        data remove storage level:data Generated.Pieces[0]
        scoreboard players remove #prev.segments segments.elapsed 1
        schedule function level:generate/step_clear 5t append
    scoreboard players set #level level.generation.is_resetting 0