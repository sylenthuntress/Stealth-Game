execute store result storage level:data Generation.rand int 1 run random value 1..2147483647
data modify storage level:data Generation.counterweight set compute default integer {
    "type": "minecraft:mod",
    "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.rand"},
    "right": {"type":"minecraft:storage","storage":"level:data","path":"RegistryWeight.'level:segment'"}
}
execute function ./prepend_random:
    scoreboard objectives add var.validate_segment dummy
    data modify storage level:data Generation.Current.limit set from storage level:data Generation.Pool.Segments[0].limit
    execute if function ./validate run function ./calculate_weight:
        data modify storage level:data Generation.Current.weight set from storage level:data Generation.Pool.Segments[0].probability.weight
        data modify storage level:data Generation.Current.relations set value [] 
        data modify storage level:data Generation.Current.relations append from storage level:data Generation.Pool.Segments[0].probability.relations[]
        execute if data storage level:data Generation.Current.relations run function ./test_relations with storage level:data Generation.Current.relations[0] 
        function ./test_relations:
            $execute if data storage level:data Generation.source{'$(target)':'$(id)'} run return run function level:generate/apply_relations
            $execute if data storage level:data Generation.source.'$(target)'['$(id)'] run return run function level:generate/apply_relations
            function level:generate/apply_relations:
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
        function ./test_verticality:
            data modify storage level:data Generation.Current.weight set compute default integer {
                "type": "minecraft:sub",
                "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"},
                "right": {
                    "type": "minecraft:mul",
                    "inputs": [
                        {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"},
                        {
                            "type": "minecraft:mul",
                            "inputs": [
                                {
                                    "type": "minecraft:min",
                                    "inputs": [
                                        {
                                            "type": "minecraft:abs",
                                            "input": {
                                                "type": "minecraft:sub",
                                                "left": {
                                                    "type": "minecraft:storage",
                                                    "storage": "level:data",
                                                    "path": "Generation.Pool.Segments[0].probability.height"
                                                },
                                                "right": {
                                                    "type": "minecraft:storage",
                                                    "storage": "level:data",
                                                    "path": "Generation.source.height"
                                                }
                                            }
                                        },
                                        {
                                            "type": "minecraft:abs",
                                            "input": {
                                                "type": "minecraft:sub",
                                                "left": {
                                                    "type": "minecraft:storage",
                                                    "storage": "level:data",
                                                    "path": "Generation.Pool.Segments[0].probability.depth"
                                                },
                                                "right": {
                                                    "type": "minecraft:storage",
                                                    "storage": "level:data",
                                                    "path": "Generation.source.depth"
                                                }
                                            }
                                        }
                                    ]
                                },
                                0.5
                            ]
                        }
                    ]
                }
            }
            
        data modify storage level:data Generation.counterweight set compute default integer {
            "type": "minecraft:sub",
            "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.counterweight"},
            "right": {"type":"minecraft:storage","storage":"level:data","path":"Generation.Current.weight"}
        }

    scoreboard objectives remove var.validate_segment
    execute store result score #segments segments.counterweight run data get storage level:data Generation.counterweight
    execute if score #segments segments.counterweight matches ..0 run return 1

    data modify storage level:data Generation.Pool.Segments append from storage level:data Generation.Pool.Segments[0]
    data remove storage level:data Generation.Pool.Segments[0] 
    function ~/

function ./validate:
    execute unless data storage level:data Generation.Current{limit:0b} if data storage level:data Generation.Current{limit:0} run return fail # Test if segment reached limit
    def scale_predicate(axis):
        scale_predicate = {
            "type": "minecraft:int_value_check",
            "value": {"type":"minecraft:storage","storage":"level:data","path":("Generation.Pieces[0].scale_"+axis)},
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
    execute store result score #var var.validate_segment if predicate scale_predicate("x") run return fail
    execute store result score #var var.validate_segment if predicate scale_predicate("y") run return fail
    execute store result score #var var.validate_segment if predicate scale_predicate("z") run return fail

    data modify storage level:data Generation.Current.id set from storage level:data Generation.Pool.Segments[0].id
    execute store result score #var var.validate_segment run data modify storage level:data Generation.Current.id set from storage level:data Generation.source.id
    execute if score #var var.validate_segment matches 0 run return fail

    return 1

# Place the actual segment
data remove storage level:data Generation.source
    # Decrement limit
    data modify storage level:data Generation.source.limit set from storage level:data Generation.Pool.Segments[0].limit
    execute unless data storage level:data Generation.source{limit:false} data modify storage level:data Generation.Pool.Segments[0].limit set compute default integer {
        "type": "minecraft:sub",
        "left": {
            "type": "minecraft:storage",
            "storage": "level:data",
            "path": "Generation.Pool.Segments[0].limit"
        },
        "right": 1
    }

data modify storage level:data Generation.source.id set from storage level:data Generation.Pool.Segments[0].id
data modify storage level:data Generation.source.group set from storage level:data Generation.Pool.Segments[0].probability.group
data modify storage level:data Generation.source.height set from storage level:data Generation.Pool.Segments[0].probability.height
data modify storage level:data Generation.source.depth set from storage level:data Generation.Pool.Segments[0].probability.depth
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
execute function ./band_get:
    data modify storage level:data Generation.counterweight set compute default integer {
        "type": "minecraft:mod",
        "left": {"type":"minecraft:storage","storage":"level:data","path":"Generation.rand"},
        "right": {"type":"minecraft:storage","storage":"level:data","path":"Generation.source.bands.total_weight"}
    }

    execute function ./band_random:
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
gamerule command_blocks_work true
execute if data storage level:data Generation.Pool.Segments[0].source{type:"level:template"} run function level:generate/source_place with storage level:data Generation.source
execute if data storage level:data Generation.Pool.Segments[0].source{type:"level:clone"} run function level:generate/source_clone with storage level:data Generation.source
function level:generate/source_place:
    $forceload add ~ ~ ~$(base_size_x) ~$(base_size_z)
    $place template $(template) ~ ~-$(surface_offset) ~ none none 1 0 strict
    $execute positioned ~ ~-$(surface_offset) ~ run clone ~ ~ ~ ~$(base_size_x) ~$(base_size_y) ~$(base_size_z) ~ ~ ~ filtered minecraft:command_block move
    $execute if score #segments segments.elapsed matches 1.. run place template $(band) ~ ~-$(surface_offset) ~-5
    $execute if score #segments segments.elapsed matches 1.. run fill ~ 0 ~-1 ~$(base_size_x) 0 ~-5 minecraft:diamond_block
    execute if score #segments segments.elapsed matches 1.. positioned ~ ~ ~ run function level:generate/band_place
    $fillbiome ~-2 0 ~-2 ~$(base_size_x) ~$(base_size_y) ~$(base_size_z) $(biome)
    $execute if data storage level:data Generation.Pieces[1] positioned ~ ~ ~5 run summon marker ~ ~ ~$(base_size_z) {Tags:["level.generate.queued_step"]}
    $execute unless data storage level:data Generation.Pieces[1] positioned ~ ~ ~5 run summon marker ~ ~-15 ~$(base_size_z) {Tags:["level.generate.queued_step"]}

function level:generate/source_clone:
    $forceload add ~ ~ ~$(base_size_x) ~$(base_size_z)
    $clone $(source_x) $(source_y) $(source_z) $(base_size_x) $(base_size_y) $(base_size_z) ~ ~-$(surface_offset) ~
    $execute if score #segments segments.elapsed matches 1.. run place template $(band) ~ ~-$(surface_offset) ~-5
    $execute if score #segments segments.elapsed matches 1.. run fill ~ 0 ~-1 ~$(base_size_x) 0 ~-5 minecraft:diamond_block
    execute if score #segments segments.elapsed matches 1.. positioned ~ ~ ~ run function level:generate/band_place
    $fillbiome ~-2 0 ~-2 ~$(base_size_x) ~$(base_size_y) ~$(base_size_z) $(biome)
    $execute if data storage level:data Generation.Pieces[1] at @e[type=marker,tag=level.generate.queued_step] run summon marker ~ ~ ~$(base_size_z) {Tags:["level.generate.queued_step"]}
    $execute unless data storage level:data Generation.Pieces[1] at @e[type=marker,tag=level.generate.queued_step] run summon marker ~ ~-15 ~$(base_size_z) {Tags:["level.generate.queued_step"]}

function level:generate/band_place:
    summon minecraft:text_display ~34 ~30 ~-3 {Tags: ["band_display"], brightness:{sky:15,block:15}, alignment: "center", background: 0, billboard: "vertical", default_background: 0b, line_width: 200, view_range: 2f, see_through: 0b, shadow: 1b, text:{"color":"red","score":{"name":"#segments","objective":"segments.elapsed"}}, text_opacity: -1b, transformation: {left_rotation: [0.0f, 0.0f, 0.0f, 1.0f], right_rotation: [0.0f, 0.0f, 0.0f, 1.0f], scale: [50.0f, 50.0f, 50.0f], translation: [0.0f, 0.0f, 0.0f]}}
    scoreboard players operation @n[type=text_display,tag=band_display] segments.elapsed = #segments segments.elapsed

# TODO: add better wall generation
function ./place_wall with storage level:data Generation.Pieces[0] 
function ./place_wall:
    $execute positioned ~62 ~ ~ positioned ~-$(scale_x) 41 ~ run function level:generate/random_wall
    $execute positioned ~$(scale_x) 41 ~ run function level:generate/random_wall
    function level:generate/random_wall:
        execute store result score #random walls.random run random value 1..5
        for n in range(1, 6):
            execute if score #random walls.random matches n run place template f"level:wall/night_{n}" ~ ~ ~

    $execute if score #segments segments.elapsed matches 1.. positioned ~-1 ~ ~ run fill ~69 0 ~-1 ~$(scale_x) ~31 ~-5 gray_glazed_terracotta
    $execute if score #segments segments.elapsed matches 1.. positioned ~69 ~ ~ run fill ~-69 0 ~-1 ~-$(scale_x) ~31 ~-5 gray_glazed_terracotta
    fill ~ ~47 ~ ~70 ~47 ~35 barrier

# Place pipes
# execute if score #segments segments.elapsed matches 3.. run place template level:pipes ~45 ~32 ~-6
# execute if score #segments segments.elapsed matches 3.. run place template level:pipes ~23 ~32 ~ 180

# Finish the chain and start the next segment if queued
data modify storage level:data Generated.Pieces append from storage level:data Generation.Pieces[0]
data modify storage level:data Generated.Pieces[-1].pos_x set from entity @n[type=marker,tag=level.generate.queued_step] Pos[0]
data modify storage level:data Generated.Pieces[-1].pos_y set from entity @n[type=marker,tag=level.generate.queued_step] Pos[1]
data modify storage level:data Generated.Pieces[-1].pos_z set from entity @n[type=marker,tag=level.generate.queued_step] Pos[2]
data remove storage level:data Generation.Pieces[0]
kill @n[type=marker,tag=level.generate.queued_step]

scoreboard players add #segments segments.elapsed 1
schedule function level:generate/step 5t append