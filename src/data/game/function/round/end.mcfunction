import skill:registry as skill_registry

# Play event
execute as @a run function event:round/end

# Reset each player
function player:prepare_store

execute as @a[tag=game.playing] run function game:round/leave_round
data remove storage player:data players[-1].skills[].RoundData

scoreboard players reset * game.player.in_round
scoreboard players set * game.player.points_split 1
scoreboard players reset * game.player.round_points
scoreboard players reset * game.player.band_progression
scoreboard players reset * game.player.damage
scoreboard players reset * game.player.injury
scoreboard players reset * game.player.due_points
scoreboard players reset * game.player.prev_damage
scoreboard players reset * time.player.damage_timer
scoreboard players reset * skill.runner.medic.revive_uid
scoreboard players reset * uid.hiding_form
execute as @e[type=item_display,tag=hiding_form] on passengers run kill @s
kill @e[type=item_display,tag=hiding_form]
execute as @e[type=mannequin,tag=game.runner_corpse] run function game:gameplay/runner/kill_corpse
kill @e[tag=entity.round_clear]

# Put every player in spectator
gamemode spectator @a[tag=game.playing]

# Set variables
scoreboard players set #gamestate gamestate.round_active 0
scoreboard players set #gamestate gamestate.band_progression 0
scoreboard players set #gamestate gamestate.crossed_finish 0
scoreboard players set #time time.round_cooldown 100
scoreboard players reset #time time.start_sequence

data remove storage skill:data RunnerSkill
data remove storage skill:data KillerSkill
data remove storage skill:data Weapon
data remove storage skill:data Selection.RoundSelections