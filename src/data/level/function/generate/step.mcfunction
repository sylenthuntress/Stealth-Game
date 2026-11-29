execute if score #level level.generation.is_resetting matches 1.. run return run schedule function level:generate/step 1t append
gamerule command_blocks_work false

execute if data storage level:data Generation.Pieces[0] at @e[type=marker,tag=level.generate.queued_step] run return run function level:generate/piece
execute unless data storage level:data Generation.Pieces[0] at @e[type=marker,tag=level.generate.queued_step] run return run function ./endpiece:
    forceload add ~69 ~ ~49 ~80
    place template level:finish_line ~21 ~ ~-5
    fill ~-1 0 ~-5 ~49 0 ~ minecraft:netherite_block
    execute positioned ~14 41 ~ run function level:generate/random_wall
    execute positioned ~48 41 ~ run function level:generate/random_wall
    execute if score #segments segments.elapsed matches 1.. run fill ~68 0 ~-1 ~48 ~46 ~-5 gray_glazed_terracotta
    execute if score #segments segments.elapsed matches 1.. run fill ~ 0 ~-1 ~20 ~46 ~-5 gray_glazed_terracotta
    summon minecraft:text_display ~34 ~45 ~-3 {Tags: ["band_display"], brightness:{sky:15,block:15}, alignment: "center", background: 0, billboard: "vertical", default_background: 0b, line_width: 200, view_range: 2f, see_through: 0b, shadow: 1b, text:{"color":"red","bold":true,"translate": "game.finish"}, text_opacity: -1b, transformation: {left_rotation: [0.0f, 0.0f, 0.0f, 1.0f], right_rotation: [0.0f, 0.0f, 0.0f, 1.0f], scale: [50.0f, 50.0f, 50.0f], translation: [0.0f, 0.0f, 0.0f]}}
    summon minecraft:marker ~34 ~17 ~8 {Tags: ["gameplay.killer.backdoor.final_warp"]}
    execute positioned ~34 ~30 ~25 run scoreboard players operation @n[type=text_display,tag=band_display] segments.elapsed = #segments segments.elapsed

    data modify storage level:data Generated.Pieces append value {"scale_x": 49, "scale_y": 30, "scale_z": 50}
    data modify storage level:data Generated.Pieces[-1].pos_x set from entity @n[type=marker,tag=level.generate.queued_step] Pos[0]
    data modify storage level:data Generated.Pieces[-1].pos_y set from entity @n[type=marker,tag=level.generate.queued_step] Pos[1]
    data modify storage level:data Generated.Pieces[-1].pos_z set from entity @n[type=marker,tag=level.generate.queued_step] Pos[2]
    kill @n[type=marker,tag=level.generate.queued_step]

    scoreboard players operation #prev.segments segments.elapsed = #segments segments.elapsed
    execute if score #gamestate gamestate.generating matches 1 run function game:finish_generation