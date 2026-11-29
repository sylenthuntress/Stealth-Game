from util:constants import axes

function ~/tick:
    append function_tag level:segment/tick {
        "values": [(~/)]
    }

    execute unless entity @s[tag=segment_entity.hazard.geyser] run return fail
    execute unless block ~ ~ ~ potent_sulfur[potent_sulfur_state=erupting] if entity @p[dx=1,dz=1,dy=3] run function ~/erupt:
        execute as @p[dx=1,dz=1,dy=3] at @s run function ~/reset_momentum:
            tp @s ~ 0 ~
            tp @s ~ ~ ~
        data modify block ~ ~ ~ countdown set value 2
        setblock ~ ~ ~ potent_sulfur[potent_sulfur_state=erupting]

function ~/place:
    setblock ~ ~ ~ minecraft:potent_sulfur[potent_sulfur_state=erupting] replace
    data modify block ~ ~ ~ countdown set value 2
    summon marker ~ ~ ~ {Tags:["segment_entity","segment_entity.hazard.geyser","segment_entity.ticking"]}