data remove storage player:data selected.cosmetics
execute store result storage player:data selected.uid int 1 run scoreboard players get @s uid
execute if function ./../internal/check_tail run function ./../internal/reappend with storage player:data selected
data modify storage player:data selected.cosmetics set from storage player:data players[-1].cosmetics

execute unless data storage player:data selected.cosmetics[{type:"cosmetic:runner/skin"}] 
    run data modify storage player:data selected.cosmetics prepend from storage cosmetic:data Registry[{type:"cosmetic:runner/skin",components:{"selection:default":true}}]

execute unless data storage player:data selected.cosmetics[{type:"cosmetic:killer/skin"}] 
    run data modify storage player:data selected.cosmetics prepend from storage cosmetic:data Registry[{type:"cosmetic:killer/skin",components:{"selection:default":true}}]

execute unless data storage player:data selected.cosmetics[{type:"cosmetic:runner/death_message"}] 
    run data modify storage player:data selected.cosmetics prepend from storage cosmetic:data Registry[{type:"cosmetic:runner/death_message",components:{"selection:default":true}}]