## {id, name, desc}
function player:prepare_store
# If advancement exists, add criteria to it
$execute if data storage player:data players[-1].advancements[{id:"$(id)"}] run return run data modify storage player:data players[-1].advancements[{id:"$(id)"}].unlocked set value true
# Otherwise, make a new entry
$data modify storage player:data players[-1].advancements append value {"id": "$(id)", "name": $(name), "desc": $(desc), "unlocked": true}