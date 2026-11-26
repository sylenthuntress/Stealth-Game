import util:coordinates as coords

# Remove lobby tag
tag @a[scores={lobby.ready=1}] add game.playing
tag @a[tag=game.playing] add game.viewing
tag @a[tag=game.playing] remove lobby
tag @a remove game.winner
scoreboard players set @a[tag=game.playing] game.player.in_game 1
dialog clear @a[tag=game.playing]

# Tellraw
tellraw @a {"text":"\n"}
tellraw @a {"text":"=======================","color":"gold","bold":true}
tellraw @a {"translate":"game.new_match","color":"gray","bold":false,"with": [{"translate":"main.game_name","color":"gold","bold":true}]}

# Start map generation
clear @a[tag=game.playing]
teleport @a[tag=game.playing] coords.loading.x coords.loading.y coords.loading.z
effect give @a[tag=game.playing] blindness infinite 255 true
effect give @a[tag=game.playing] invisibility infinite 255 true
title @a[tag=game.playing] title ""
title @a[tag=game.playing] subtitle {"translate":"game.generating","color":"red"}
playsound minecraft:block.bell.resonate master @a[tag=game.playing] ~ ~ ~ 1 1.5 1
scoreboard players set #gamestate gamestate.generating 1
function level:generate/start

# Get random teams
execute if score #config config.team_selection matches 0 run function game:random_teams