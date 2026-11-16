## {unlock_id}
function player:prepare_store
$data modify storage player:data players[-1].unlocks."$(unlock_id)" set value true
$execute as @s[tag=!lobby] run data modify storage player:data players[-1].unlocks.new_unlocks append value "$(unlock_id)"