tag @s remove game.playing
tag @s remove game.viewing
tag @s add lobby
team join lobby
team join dev @s[name=SylentHuntress]
function game:gameplay/reset_attributes
function lobby:spawn
function ./announce_unlocks