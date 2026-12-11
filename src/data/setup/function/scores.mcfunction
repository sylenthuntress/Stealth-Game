import config:registry as registry
# Config
scoreboard objectives add config.loaded_defaults dummy

for option in registry.getOptions():
    scoreboard objectives add option trigger

execute unless score #config config.loaded_defaults matches 1 run function config:load_defaults:
    for option in registry.getOptions():
        default = registry.getDefault(option)
        scoreboard players set #config option default
execute unless score #config config.loaded_defaults matches 1 run function setup:registry
scoreboard players set #config config.loaded_defaults 1

# Id
scoreboard objectives add uid.index dummy
execute unless score #uid.index uid.index matches 0.. run scoreboard players set #uid.index uid.index 0

scoreboard objectives add uid dummy
scoreboard objectives add uid.hiding_form dummy

# Cosmetics
scoreboard objectives add cosmetic.selection trigger
scoreboard objectives add cosmetic.switch_gui trigger
scoreboard objectives add cosmetic.close_page trigger

scoreboard objectives add cosmetic.runner_skin.bumblebee.hurt_timer dummy
scoreboard objectives add cosmetic.runner_skin.cave_turkey.hurt_timer dummy

# Data
## Example: data.<raw_criteria>
def addData(criteria):
    obj = "data." + criteria.replace('minecraft.custom:minecraft.', '')
    append function main:tick:
        scoreboard players reset @a obj
    scoreboard objectives add obj criteria

addData("health")
addData("minecraft.custom:minecraft.damage_taken")
addData("minecraft.custom:minecraft.damage_dealt")
addData("minecraft.custom:minecraft.jump")
addData("minecraft.custom:minecraft.leave_game")

# Hazard
scoreboard objectives add hazard.gust_launcher.timer dummy

# Gamestate
scoreboard objectives add gamestate.generating dummy
scoreboard objectives add gamestate.game_active dummy
scoreboard objectives add gamestate.round_active dummy
scoreboard objectives add gamestate.round_count dummy
scoreboard objectives add gamestate.round_total dummy
scoreboard objectives add gamestate.runners dummy
scoreboard objectives add gamestate.killers dummy
scoreboard objectives add gamestate.band_progression dummy
scoreboard objectives add gamestate.crossed_finish dummy
scoreboard objectives add gamestate.ranked_players dummy

# Game
scoreboard objectives add game.player.in_game dummy
scoreboard objectives add game.player.in_round dummy
scoreboard objectives add game.player.spectating dummy
scoreboard objectives add game.player.leave_spectator trigger
scoreboard objectives add game.player.killer_queue dummy
scoreboard objectives add game.player.team_id dummy

scoreboard objectives add game.player.prev_damage dummy
scoreboard objectives add game.player.damage dummy
scoreboard objectives add game.player.kill_threshold dummy
scoreboard objectives add game.player.injury dummy
scoreboard objectives add game.player.heal_amount dummy

scoreboard objectives add game.player.dance_state dummy

scoreboard objectives add game.player.band_progression dummy
scoreboard objectives add game.player.target_band dummy

scoreboard objectives add game.player.due_points dummy
scoreboard objectives add game.player.round_points dummy
scoreboard objectives add game.player.points dummy
scoreboard objectives add game.player.points_split dummy
scoreboard objectives modify game.player.points displayname {
    "translate":"game.player.points"
}

# Generation
scoreboard objectives add walls.random dummy
scoreboard objectives add level.generation.is_resetting dummy
scoreboard objectives add segments.elapsed dummy
scoreboard objectives add segments.remaining dummy
scoreboard objectives add segments.remaining_small dummy
scoreboard objectives add segments.remaining_med dummy
scoreboard objectives add segments.remaining_large dummy
scoreboard objectives add segments.counterweight dummy

# Lobby
scoreboard objectives add lobby.ready dummy
scoreboard objectives add lobby.credits.play_music dummy

# Math
scoreboard objectives add math.const dummy
scoreboard players set #100 math.const 100
scoreboard players set #50 math.const 50
scoreboard players set #20 math.const 20
scoreboard players set #10 math.const 10
scoreboard players set #8 math.const 8
scoreboard players set #5 math.const 5
scoreboard players set #4 math.const 4
scoreboard players set #3 math.const 3
scoreboard players set #2 math.const 2

scoreboard objectives add math.division dummy
scoreboard objectives add math.percentage dummy
scoreboard objectives add math.result dummy

# Menu
scoreboard objectives add menu.selection trigger
scoreboard objectives add menu.action trigger
scoreboard objectives add menu.random_selection trigger
scoreboard objectives add menu.switch_page trigger
scoreboard objectives add menu.close_page trigger
scoreboard objectives add menu.current_slot trigger
scoreboard objectives add menu.player.save_file.option trigger

# Skill
scoreboard objectives add skill.slots.runner.occupied dummy
scoreboard objectives add skill.slots.runner.random_selected dummy
scoreboard objectives add skill.slots.killer.occupied dummy
scoreboard objectives add skill.slots.killer.random_selected dummy
scoreboard objectives add skill.slots.weapon.occupied dummy
scoreboard objectives add skill.slots.weapon.random_selected dummy

scoreboard objectives add skill.is_random.runner dummy
scoreboard objectives add skill.is_random.killer dummy
scoreboard objectives add skill.is_random.weapon dummy

scoreboard objectives add skill.selection trigger
scoreboard objectives add skill.random_selection trigger
scoreboard objectives add skill.switch_selection trigger
scoreboard objectives add skill.close_page trigger
scoreboard objectives add skill.current_slot trigger

scoreboard objectives add skill.runner.brawler.uses dummy
scoreboard objectives add skill.runner.brawler.cooldown dummy
scoreboard objectives add skill.runner.warper.warp_spot dummy
scoreboard objectives add skill.runner.warper.warp_length dummy
scoreboard objectives add skill.runner.alchemist.count dummy
scoreboard objectives add skill.runner.alchemist.cooldown dummy
scoreboard objectives add skill.runner.jumper.charge_cooldown dummy
scoreboard objectives add skill.runner.jumper.charge dummy
scoreboard objectives add skill.runner.medic.revive_timer dummy
scoreboard objectives add skill.runner.medic.reviving_uid dummy
scoreboard objectives add skill.runner.medic.count dummy
scoreboard objectives add skill.runner.medic.uses dummy
scoreboard objectives add skill.runner.medic.heartbeat dummy
scoreboard objectives add skill.runner.puppeteer.cooldown dummy
scoreboard objectives add skill.runner.puppeteer.puppet.curr_hp dummy
scoreboard objectives add skill.runner.puppeteer.puppet.prev_hp dummy

scoreboard objectives add skill.killer.athlete.dash_timer dummy
scoreboard objectives add skill.killer.athlete.cooldown dummy
scoreboard objectives add skill.killer.breeze.count dummy
scoreboard objectives add skill.killer.breeze.cooldown dummy
scoreboard objectives add skill.killer.trapper.count dummy
scoreboard objectives add skill.killer.trapper.trap_age dummy
scoreboard objectives add skill.killer.trapper.trap_cooldown dummy
scoreboard objectives add skill.killer.locator.cooldown dummy
scoreboard objectives add skill.killer.locator.tracking_uid dummy
scoreboard objectives add skill.killer.locator.tracking_timer dummy
scoreboard objectives add skill.killer.specter.cooldown dummy
scoreboard objectives add skill.killer.gemini.hide_teleport dummy
scoreboard objectives add skill.killer.gemini.clone.health dummy
scoreboard objectives add skill.killer.gemini.clone.curr_hp dummy
scoreboard objectives add skill.killer.gemini.clone.prev_hp dummy
scoreboard objectives add skill.weapon.trident.charge_time dummy
scoreboard objectives add skill.weapon.trident.motion.x dummy
scoreboard objectives add skill.weapon.trident.motion.y dummy
scoreboard objectives add skill.weapon.trident.motion.z dummy
scoreboard objectives add skill.weapon.foreseer.charge_time dummy
scoreboard objectives add skill.weapon.foreseer.cooldown dummy
scoreboard objectives add skill.weapon.foreseer.motion.x dummy
scoreboard objectives add skill.weapon.foreseer.motion.y dummy
scoreboard objectives add skill.weapon.foreseer.motion.z dummy
scoreboard objectives add skill.weapon.auto_crossbow.charge_time dummy
scoreboard objectives add skill.weapon.auto_crossbow.count dummy
scoreboard objectives add skill.weapon.auto_crossbow.cooldown dummy
scoreboard objectives add skill.weapon.auto_crossbow.motion.x dummy
scoreboard objectives add skill.weapon.auto_crossbow.motion.y dummy
scoreboard objectives add skill.weapon.auto_crossbow.motion.z dummy

# Time
scoreboard objectives add time.display_sec dummy
scoreboard objectives add time.start_timer dummy
scoreboard objectives add time.start_sequence dummy
scoreboard objectives add time.round_timer dummy
scoreboard objectives add time.endgame_timer dummy
scoreboard objectives add time.player.standing_still dummy
scoreboard objectives add time.player.corpse_age dummy
scoreboard objectives add time.player.dance_timer dummy
scoreboard objectives add time.player.heal_timer dummy
scoreboard objectives add time.player.hide_timer dummy
scoreboard objectives add time.player.stun_timer dummy
scoreboard objectives add time.player.damage_timer dummy
scoreboard objectives add time.player.recovery_timer dummy
scoreboard objectives add time.player.assist_timer dummy
scoreboard objectives add time.player.points_display_timer dummy
scoreboard objectives add time.entity.glow_timer dummy
scoreboard objectives add time.round_cooldown dummy

# Rendering
scoreboard objectives add scoredisplay.points_log.index dummy
scoreboard objectives add animations.sidebar.name dummy