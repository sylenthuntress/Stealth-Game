data remove storage player:data selected.unlocks
execute store result storage player:data selected.uid int 1 run scoreboard players get @s uid
execute if function ./../internal/check_tail run function ./../internal/reappend with storage player:data selected
data modify storage player:data selected.unlocks set from storage player:data players[-1].unlocks