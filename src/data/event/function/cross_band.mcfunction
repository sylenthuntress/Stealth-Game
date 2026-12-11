function #~/

## Check if band was already claimed
execute if score @s game.player.band_progression > #gamestate gamestate.band_progression run function #~/../claim_band