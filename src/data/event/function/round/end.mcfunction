function #~/

## Check merciless
function ~/../merciless:
    execute if score #gamestate gamestate.crossed_finish matches 1 run return fail
    execute unless score #gamestate gamestate.runners matches 3.. run return fail
    function #~/