## {id}
function player:prepare_store
# If unlock exists, fail
$execute if data storage player:data players[-1].unlocks[{"id":"$(id)"}] run return fail
# Otherwise, make it
$data modify storage player:data players[-1].unlocks append value {"id": "$(id)"}
$execute as @s[tag=!lobby] run data modify storage player:data players[-1].new_unlocks append value {id: "$(id)"}