execute if entity @s[tag=cosmetic.disable_cosmetics] run return fail

function player:get/cosmetics
execute at @s if function #~/ run return run data remove storage event:data context.stop_hiding

data remove storage event:data context.stop_hiding
return fail