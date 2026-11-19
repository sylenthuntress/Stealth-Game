append function_tag skill:runner/puppeteer/fake_cosmetic: {
  "values": [(~/)]
}
append function_tag event:tick/hiding: {
  "values": [(~/)]
}

execute unless entity @s[tag=hiding] run return fail
execute unless entity @s[tag=cosmetic.runner_skin.birdbrain] run return fail

tag @s add this.self
execute as @e[type=item_display,tag=hiding_form] if score @s uid.hiding_form = @n[tag=this.self] uid.hiding_form run tag @s add this.display

execute as @n[type=item_display,tag=this.display] as @s[distance=0.125..] facing entity @s eyes run function ./sync_idle:
    function animation:cosmetic/runner_skin/birdbrain/animations/idle/resume
    execute as @s[distance=..0.124] run return 1

    function animation:cosmetic/runner_skin/birdbrain/animations/idle/next_frame
    execute positioned ^ ^ ^.25 facing entity @s eyes run function ~/

tag @e remove this.display
tag @s remove this.self