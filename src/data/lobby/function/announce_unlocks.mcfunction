function player:prepare_store
execute unless data storage player:data players[-1].unlocks.new_unlocks[0] run return fail

data remove storage player:data selected.text
execute function ./get_unlock:
    data modify storage player:data selected.text append value {"text": "\n-"}
    data modify storage player:data selected.text append value {"translate": "", "color": "gray", "bold": false, "with": [""]}
    data modify storage player:data selected.text[-1].translate set from storage player:data players[-1].unlocks.new_unlocks[0]
    data remove storage player:data players[-1].unlocks.new_unlocks[0]
    execute if data storage player:data players[-1].unlocks.new_unlocks[0] run function ~/

tellraw @s [{"translate": "lobby.new_unlocks", "color": "#8a40c2", "bold": true},{nbt:"selected.text",storage:"player:data",interpret:true}]