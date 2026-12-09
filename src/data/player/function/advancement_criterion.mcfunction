## {id, name, desc, criterion}
function player:prepare_store
# If advancement exists, add criteria to it
$execute if data storage player:data players[-1].advancements[{id:"$(id)"}] run return run data modify storage player:data players[-1].advancements[{id:"$(id)"}].criteria append value {"id": "$(criterion)", "name": "$(name)", "desc": "$(desc)"}
# Otherwise, make a new entry
$data modify storage player:data players[-1].advancements append value {"id": "$(id)", "name": "${name}"}
$data modify storage player:data players[-1].advancements[{id:"$(id)"}].criteria append value {"id": "$(criterion)"}
$execute if entity @s[advancements={"$(id)"=true}] run data modify storage player:data players[-1].advancements[{id:"$(id)"}].unlocked set value true