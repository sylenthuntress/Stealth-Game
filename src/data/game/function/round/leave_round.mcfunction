effect clear @s
execute if entity @s[tag=hiding] run function game:gameplay/runner/stop_hiding
tag @s remove skill.runner.medic.revived

function game:points/add_points

function skill:skill/on_disable
function cosmetic:selection/remove_tags

function game:gameplay/reset_attributes

clear @s