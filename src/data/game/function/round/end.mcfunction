import skill:registry as skill_registry
from util:builders import TextBuilder

# Fire Listeners
execute as @a run function event:round/end
# Check merciless
execute function ~/../merciless_win:
    ## Runs if 3+ runners were present, and nobody made it to the end
    execute if score #gamestate gamestate.crossed_finish matches 1 run return fail
    execute unless score #gamestate gamestate.runners matches 3.. run return fail
    tellraw @a[tag=game.viewing] (TextBuilder("game.round.merciless_win")
        .translate("%s killed every runner. %s")
        .color("red")
        .with_text({"selector": "@a[scores={game.player.team_id=2}]"})
        .with_text(TextBuilder("game.round.merciless_win.1")
            .translate("Merciless Victory!")
            .color("dark_red")
            .bold()
            .build())
        .build())
    title @a[tag=game.viewing] title (TextBuilder("game.round.merciless_win.title")
        .translate("No Mercy")
        .color("dark_red")
        .build())
    playsound minecraft:entity.ravager.celebrate master @a[tag=game.viewing] ~ ~ ~ 1 1.38 1
    playsound minecraft:block.beacon.deactivate master @a[tag=game.viewing] ~ ~ ~ 1 0.5 1
    function #event:round/merciless

# Reset each player
data remove storage player:data players[].skills[].RoundData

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