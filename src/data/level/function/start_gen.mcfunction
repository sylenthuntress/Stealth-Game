import util:coordinates as coords

# Reset map
fill coords.play_area.x coords.play_area.y coords.play_area.z (coords.play_area.x + 69) (coords.play_area.y + 30) (coords.play_area.z + 1000) air
kill @e[type=text_display,tag=band_display]
kill @e[tag=segment_entity]
kill @e[tag=gameplay.killer.backdoor.final_warp]

# Create level pool based on registry
data modify storage level:data Generation.Pool.Segments set value []
data modify storage level:data Generation.Pool.Segments append from storage level:data Registry[{"type": "level:segment"}]
# Create band pool based on old registry
execute function level:band/make_pool:
    data remove storage level:pool BandEntries
    data remove storage level:registry Recursive
    data modify storage level:registry Recursive set from storage level:registry BandRegistry
    execute run function level:band/make_pool_r:
        data modify storage level:pool BandEntries prepend value {"type": "minecraft:item", "name": "minecraft:stick", "weight": 0, "modifier": {"type": "minecraft:set_name", "name": ""}}
        data modify storage level:pool BandEntries[0].weight set from storage level:registry Recursive[0].weight
        data modify storage level:pool BandEntries[0].modifier.name set from storage level:registry Recursive[0].id

        data remove storage level:registry Recursive[0]
        execute if data storage level:registry Recursive[0] run function level:band/make_pool_r

# Store the amount of segments to generate
scoreboard players set #segments segments.elapsed 0
scoreboard players set #segments segments.remaining 0
scoreboard players set #segments segments.remaining_small 0
scoreboard players set #segments segments.remaining_med 0
scoreboard players set #segments segments.remaining_large 0

scoreboard players operation #segments segments.remaining += #config config.segments_small
scoreboard players operation #segments segments.remaining += #config config.segments_med
scoreboard players operation #segments segments.remaining += #config config.segments_large

scoreboard players operation #segments segments.remaining_small += #config config.segments_small
scoreboard players operation #segments segments.remaining_med += #config config.segments_med
scoreboard players operation #segments segments.remaining_large += #config config.segments_large

# Clear previous segments
execute if score #prev.segments segments.elapsed matches 1.. positioned coords.play_area.x (coords.play_area.y-17) coords.play_area.z function level:segment/clear:
    forceload add ~-100 ~ ~200 ~70
    fill ~-100 41 ~ ~200 ~60 ~70 air
    fillbiome ~-100 41 ~ ~200 ~60 ~70 minecraft:the_void
    scoreboard players remove #prev.segments segments.elapsed 1
    execute if score #prev.segments segments.elapsed matches 1.. positioned ~ ~ ~30 run function level:segment/clear
    forceload remove ~-100 ~ ~200 ~70

# Start generating segments
data modify storage level:data Generation.Pieces set value []
function ./add_piece_large
function ./add_piece_large
function ./add_piece_large
function ./add_piece_large
function ./add_piece_large
function ./add_piece_medium
function ./add_piece_medium
function ./add_piece_medium
function ./add_piece_medium
function ./add_piece_small
function ./add_piece_small
function ./add_piece_small
function ./add_piece_large:
    data modify storage level:data Generation.Pieces append value {"scale": {}}
    data modify storage level:data Generation.Pieces[-1].scale.x set value 69
    data modify storage level:data Generation.Pieces[-1].scale.y set value 30
    data modify storage level:data Generation.Pieces[-1].scale.z set value 25
function ./add_piece_medium:
    data modify storage level:data Generation.Pieces append value {"scale": {}}
    data modify storage level:data Generation.Pieces[-1].scale.x set value 59
    data modify storage level:data Generation.Pieces[-1].scale.y set value 30
    data modify storage level:data Generation.Pieces[-1].scale.z set value 25
function ./add_piece_small:
    data modify storage level:data Generation.Pieces append value {"scale": {}}
    data modify storage level:data Generation.Pieces[-1].scale.x set value 49
    data modify storage level:data Generation.Pieces[-1].scale.y set value 30
    data modify storage level:data Generation.Pieces[-1].scale.z set value 25

execute positioned coords.play_area.x (coords.play_area.y-4) coords.play_area.z function level:segment/create:
    forceload add ~ ~ ~69 ~35
    
    execute store result storage level:data Generation.rand int 1 run random value 1..2147483647
    data modify storage level:data Generation.counterweight set compute default integer {
        "type": "minecraft:mod",
        "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.rand"},
        "right": {"type":"minecraft:storage","storage":"level:data","path":"RegistryWeight.'level:segment'"}
    }
    execute function ./prepend_random:
        execute if function ./validate run function ./calculate_weight:
            data modify storage level:data Generation.Current.weight set from storage level:data Generation.Pool.Segments[0].probability.weight
            data modify storage level:data Generation.Current.relations set value [] 
            data modify storage level:data Generation.Current.relations append from storage level:data Generation.Pool.Segments[0].probability.relations[]
            execute if data storage level:data Generation.Current.relations run function ./segment/test_relations with storage level:data Generation.Current.relations[0] 
            function ./segment/test_relations:
                $execute if data storage level:data Generation.source{'$(target)':'$(id)'} run return run function level:segment/apply_relations
                function level:segment/apply_relations:
                    data modify storage level:data Generation.Current.weight set compute default integer {
                        "type": "minecraft:add",
                        "inputs": [
                            {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"},
                            {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.relations[0].weight"}
                        ]
                    }

                    data modify storage level:data Generation.Current.weight set compute default integer {
                        "type": "minecraft:sub",
                        "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"},
                        "right": {
                            "type": "minecraft:mul",
                            "inputs": [
                                {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"},
                                {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.relations[0].exclusivity"}
                            ]
                        }
                    }
                
                data remove storage level:data Generation.Current.relations[0]
                function ~/ with storage level:data Generation.Current.relations[0] 
            data modify storage level:data Generation.counterweight set compute default integer {
                "type": "minecraft:sub",
                "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.counterweight"},
                "right": {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"}
            }

        execute store result score #segments segments.counterweight run data get storage level:data Generation.counterweight
        execute if score #segments segments.counterweight matches ..0 run return 1

        data modify storage level:data Generation.Pool.Segments append from storage level:data Generation.Pool.Segments[0]
        data remove storage level:data Generation.Pool.Segments[0] 
        function ~/

        function ./validate:
            def scale_predicate(axis):
                scale_predicate = {
                    "type": "minecraft:int_value_check",
                    "value": {"type":"minecraft:storage","storage":"level:data","path":("Generation.Pieces[0].scale."+axis)},
                    "test": {
                        "max":{
                            "type":"minecraft:sub",
                            "left":{
                                "type":"minecraft:storage",
                                "storage":"level:data",
                                "path":("Generation.Pool.Segments[0].min_scale."+axis),
                                "fallback":{
                                    "type":"minecraft:storage",
                                    "storage":"level:data",
                                    "path":("Generation.Pool.Segments[0].source.base_size."+axis)
                                }
                            },
                            "right":1
                        }
                    }
                }
                predicate (~/scale + "/" + axis): scale_predicate
                return scale_predicate
            execute if predicate scale_predicate("x") run return fail
            execute if predicate scale_predicate("y") run return fail
            execute if predicate scale_predicate("z") run return fail

            return 1


    # Place the actual segment
    data remove storage level:data Generation.source
    data modify storage level:data Generation.source.id set from storage level:data Generation.Pool.Segments[0].id
    data modify storage level:data Generation.source.group set from storage level:data Generation.Pool.Segments[0].probability.group
    data modify storage level:data Generation.source.bands set from storage level:data Generation.Pool.Segments[0].source.bands
    data modify storage level:data Generation.source.origin_x set from storage level:data Generation.Pool.Segments[0].source.x
    data modify storage level:data Generation.source.origin_x set from storage level:data Generation.Pool.Segments[0].source.x
    data modify storage level:data Generation.source.origin_y set from storage level:data Generation.Pool.Segments[0].source.y
    data modify storage level:data Generation.source.origin_z set from storage level:data Generation.Pool.Segments[0].source.z
    data modify storage level:data Generation.source.template set from storage level:data Generation.Pool.Segments[0].source.template
    data modify storage level:data Generation.source.base_size_x set from storage level:data Generation.Pool.Segments[0].source.base_size.x
    data modify storage level:data Generation.source.base_size_y set from storage level:data Generation.Pool.Segments[0].source.base_size.y
    data modify storage level:data Generation.source.base_size_z set from storage level:data Generation.Pool.Segments[0].source.base_size.z
    data modify storage level:data Generation.source.surface_offset set from storage level:data Generation.Pool.Segments[0].source.base_size.surface
    data modify storage level:data Generation.source.biome set from storage level:data Generation.Pool.Segments[0].source.biome
    execute function ./segment/get_band:
        data modify storage level:data Generation.counterweight set compute default integer {
            "type": "minecraft:mod",
            "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.rand"},
            "right": {"type":"minecraft:storage","storage":"level:data","path":"Generation.source.bands.total_weight"}
        }

        execute function ./band/get_random:
            data modify storage level:data Generation.counterweight set compute default integer {
                "type": "minecraft:sub",
                "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.counterweight"},
                "right": {"type":"minecraft:storage","storage":"level:data","path":"Generation.source.bands.list[0].weight"}
            }

            execute store result score #segments segments.counterweight run data get storage level:data Generation.counterweight
            execute if score #segments segments.counterweight matches ..0 run return 1

            data modify storage level:data Generation.source.bands.list append from storage level:data Generation.source.bands.list[0]
            data remove storage level:data Generation.source.bands.list[0] 
            function ~/
        data modify storage level:data Generation.source.band set from storage level:data Generation.source.bands.list[0].id
    execute if data storage level:data Generation.Pool.Segments[0].source{type:"level:template"} run function ./source_place with storage level:data Generation.source
    execute if data storage level:data Generation.Pool.Segments[0].source{type:"level:clone"} run function ./source_clone with storage level:data Generation.source
    function ./source_place:
        $place template $(template) ~ ~-$(surface_offset) ~
        $execute if score #segments segments.elapsed matches 1.. run place template $(band) ~ ~-$(surface_offset) ~-5
        $execute if score #segments segments.elapsed matches 1.. positioned ~ 41 ~$(base_size_z) positioned ~ ~ ~5 run function level:band/place
        $fillbiome ~-2 41 ~-2 ~$(base_size_x) ~$(base_size_y) ~$(base_size_z) $(biome)
        $summon marker ~ ~$(base_size_x) ~ {Tags:["level.segment.queued"]}

    function ./source_clone:
        $clone $(source_x) $(source_y) $(source_z) $(base_size_x) $(base_size_y) $(base_size_z) ~ ~-$(surface_offset) ~
        $execute if score #segments segments.elapsed matches 1.. run place template $(band) ~ ~-$(surface_offset) ~-5
        $fillbiome ~-2 ~ ~-2 ~$(base_size_x) ~$(base_size_y) ~$(base_size_z) $(biome)

    function ./band/place:
        fill ~ ~ ~ ~68 41 ~-4 minecraft:diamond_block
        summon minecraft:text_display ~34 ~30 ~-3 {Tags: ["band_display"], brightness:{sky:15,block:15}, alignment: "center", background: 0, billboard: "vertical", default_background: 0b, line_width: 200, view_range: 2f, see_through: 0b, shadow: 1b, text:{"color":"red","score":{"name":"#segments","objective":"segments.elapsed"}}, text_opacity: -1b, transformation: {left_rotation: [0.0f, 0.0f, 0.0f, 1.0f], right_rotation: [0.0f, 0.0f, 0.0f, 1.0f], scale: [50.0f, 50.0f, 50.0f], translation: [0.0f, 0.0f, 0.0f]}}
        scoreboard players operation @n[type=text_display,tag=band_display] segments.elapsed = #segments segments.elapsed

    # TODO: add better wall generation
    function ./place_wall with storage level:data Generation.Pieces[0].scale 
    function ./place_wall:
        $execute positioned ~62 ~ ~ positioned ~-$(x) 41 ~ run function level:random_wall
        $execute positioned ~$(x) 41 ~ run function level:random_wall
        function level:random_wall:
            execute store result score #random walls.random run random value 1..5
            for n in range(1, 6):
                execute if score #random walls.random matches n run place template f"level:wall/night_{n}" ~ ~ ~

        $execute if score #segments segments.elapsed matches 1.. positioned ~-1 ~ ~ run fill ~69 41 ~-1 ~$(x) ~31 ~-5 gray_glazed_terracotta
        $execute if score #segments segments.elapsed matches 1.. positioned ~69 ~ ~ run fill ~-69 41 ~-1 ~-$(x) ~31 ~-5 gray_glazed_terracotta
        fill ~ ~47 ~ ~70 ~47 ~35 barrier

    # Place pipes
    # execute if score #segments segments.elapsed matches 3.. run place template level:pipes ~45 ~32 ~-6
    # execute if score #segments segments.elapsed matches 3.. run place template level:pipes ~23 ~32 ~ 180

    # Finish the chain and start the next segment if queued
    data remove storage level:data Generation.Pieces[0]
    scoreboard players add #segments segments.elapsed 1
    execute unless data storage level:data Generation.Pieces[0] positioned ~ ~-15 ~ run function ./../place_endpiece:
        forceload add ~69 ~ ~49 ~80
        place template level:finish_line ~22 ~ ~25
        fill ~ 41 ~29 ~49 41 ~25 minecraft:netherite_block
        execute positioned ~15 41 ~30 run function level:random_wall
        execute positioned ~49 41 ~30 run function level:random_wall
        execute if score #segments segments.elapsed matches 1.. run fill ~68 41 ~25 ~49 ~46 ~29 gray_glazed_terracotta
        execute if score #segments segments.elapsed matches 1.. run fill ~ 41 ~25 ~21 ~46 ~29 gray_glazed_terracotta
        summon minecraft:text_display ~34 ~30 ~27 {Tags: ["band_display"], brightness:{sky:15,block:15}, alignment: "center", background: 0, billboard: "vertical", default_background: 0b, line_width: 200, view_range: 2f, see_through: 0b, shadow: 1b, text:{"color":"red","bold":true,"translate": "game.finish"}, text_opacity: -1b, transformation: {left_rotation: [0.0f, 0.0f, 0.0f, 1.0f], right_rotation: [0.0f, 0.0f, 0.0f, 1.0f], scale: [50.0f, 50.0f, 50.0f], translation: [0.0f, 0.0f, 0.0f]}}
        summon minecraft:marker ~34 ~17 ~50 {Tags: ["gameplay.killer.backdoor.final_warp"]}
        execute positioned ~34 ~30 ~25 run scoreboard players operation @n[type=text_display,tag=band_display] segments.elapsed = #segments segments.elapsed
    execute if data storage level:data Generation.Pieces[0] positioned ~ ~ ~30 run function ~/

scoreboard players operation #prev.segments segments.elapsed = #segments segments.elapsed
execute if score #gamestate gamestate.generating matches 1 run function game:finish_generation