# Initialize button
data modify storage selection:data Current.actions append value {"tooltip": {"translate": ""}, width: 100, action: {"type": "minecraft:run_command", "command": ""}}
data modify storage selection:data Current.actions[-1].label set from storage selection:data Current.Registry[0].title
data modify storage selection:data Current.actions[-1].label.with set value [{"color": "white"}]
data modify storage selection:data Current.actions[-1].label.with[0].sprite set from storage selection:data Current.Registry[0].icon.sprite
data modify storage selection:data Current.actions[-1].label.with[0].atlas set from storage selection:data Current.Registry[0].icon.atlas
data modify storage selection:data Current.actions[-1].label.with[0].player set from storage selection:data Current.Registry[0].icon.player
data modify storage selection:data Current.actions[-1].label.with[0].object set from storage selection:data Current.Registry[0].icon.object
data modify storage selection:data Current.actions[-1].width set from storage selection:data Current.Registry[0].width
data modify storage selection:data Current.actions[-1].tooltip set from storage selection:data Current.Registry[0].desc
data modify storage selection:data Current.actions[-1].tooltip append from storage selection:data Current.Registry[0].components."selection:features"
execute store success storage selection:data Current.actions[-1].random byte 1 run data get storage selection:data Current.Registry[0].components{"selection:random":true}
execute store success storage selection:data Current.actions[-1].default byte 1 run data get storage selection:data Current.Registry[0].components{"selection:default":true} 

# Set on-click behavior
function ./set_command with storage selection:data Current.Registry[0]
function ./set_command:
    $data modify storage selection:data Current.actions[-1].action.command set value "trigger menu.selection set $(numid)" 

# Check if option is locked or equipped
scoreboard objectives add var.locked dummy
execute store result score #var var.locked run function ./check_locked:
    execute if data storage selection:data Current.Registry[0].components{"selection:default": true} run return fail

    execute if data storage selection:data Current.Registry[0].components{"selection:unlockable": true} store result score #var var.locked run function ./check_unlocks with storage selection:data Current.Registry[0]
    function ./check_unlocks:
        function player:get/unlocks
        $execute if data storage player:data selected.unlocks{$(id):true} run return fail
        return 1
    execute if score #var var.locked matches 1.. run return 1

    execute unless score #var var.locked matches 1 if score #gamestate gamestate.game_active matches 1 store result score #var var.locked function ./check_predicate with storage selection:data Current.Registry[0]
    function ./check_predicate:
        $execute unless predicate $(predicate) run return 1
    execute if data storage selection:data Current.Registry[0].components."selection:team_only" if score #gamestate gamestate.game_active matches 1 unless score #var var.locked matches 1 store result score #var var.locked run function ./check_teammates:
        scoreboard objectives add var.teammates dummy
        execute store result score @s var.teammates run data get storage selection:data Current.Registry[0].components."selection:team_only"
        execute if score @s[scores={game.player.team_id=1}] var.teammates <= #gamestate gamestate.runners run return fail
        execute if score @s[scores={game.player.team_id=2}] var.teammates <= #gamestate gamestate.killers run return fail

        data modify storage selection:data Current.actions[-1].tooltip set value {"translate": "selection.locked", "color": "dark_gray", "bold": true, "with": [{"translate": "selection.locked.team_only", "color": "white", "bold": false, "with": [{"text": "", "color": "red"}]}]}
        execute store result storage selection:data Current.actions[-1].tooltip.with[0].with[0].teammates int 1 run scoreboard players get @s var.teammates
        data modify storage selection:data Current.actions[-1].tooltip.with[0].with[0].text set string storage selection:data Current.actions[-1].tooltip.with[0].with[0].teammates
        return 1

        scoreboard objectives remove var.teammates

    return fail

data modify storage selection:data Current.actions[-1].equipped set value false
execute if function ./check_equipped run function ./equip_option
function ./check_equipped:
    scoreboard objectives add var.list_size dummy
    scoreboard objectives add var.list_success dummy
    data modify storage selection:data Current.TestSelections set from storage selection:data Current.Selections
    execute store result score #var var.list_size if data storage selection:data Current.TestSelections[]
    execute store result score #var var.list_success run data modify storage selection:data Current.TestSelections[] set from storage selection:data Current.Registry[0].id
    execute if score #var var.list_success < #var var.list_size run return 1

    return fail
scoreboard objectives remove var.list_size
scoreboard objectives remove var.list_success
function ./equip_option:
    execute unless data storage menu:data Current.dialog.body[{"selection_display": true}] run data modify storage menu:data Current.dialog.body append value {
        "selection_display": true,
        "type": "minecraft:plain_message",
        "contents": {
            "translate": "menu.selection.gui.body.selected",
            "color": "gray",
            "with": [
                []
            ]
        }
    }
    execute if data storage menu:data Current.dialog.body[{"selection_display": true}].contents.with[0][0] run
        data modify storage menu:data Current.dialog.body[{"selection_display": true}].contents.with[0] append value {"text": " / ", "color": "dark_gray", "bold": false}
    data modify storage menu:data Current.dialog.body[{"selection_display": true}].contents.with[0] append value {"translate": "", "bold": false}
    data modify storage menu:data Current.dialog.body[{"selection_display": true}].contents.with[0][-1].translate set from storage selection:data Current.actions[-1].label.translate
    data modify storage menu:data Current.dialog.body[{"selection_display": true}].contents.with[0][-1].color set from storage selection:data Current.actions[-1].label.color
    data modify storage menu:data Current.dialog.body[{"selection_display": true}].contents.with[0][-1].with set from storage selection:data Current.actions[-1].label.with

    data modify storage selection:data Current.actions[-1].label.color set value "green"
    data modify storage selection:data Current.actions[-1].label.with[0].color set value "white"
    data modify storage selection:data Current.actions[-1].label.strikethrough set value false
    data modify storage selection:data Current.actions[-1].equipped set value true

execute if score #var var.locked matches 1 run function ./lock_option:
    data modify storage selection:data Current.actions[-1].label.color set value "dark_gray"
    data modify storage selection:data Current.actions[-1].label.with[0].color set value "dark_gray"
    data modify storage selection:data Current.actions[-1].action.command set value "trigger menu.selection set -1"
    data modify storage selection:data Current.actions[-1].label.strikethrough set value true
    data modify storage selection:data Current.actions[-1].equipped set value false
    data modify storage selection:data Current.actions[-1].locked set value true
    
    execute if data storage selection:data Current.Registry[0].components{"selection:secret": true} run function ./hide_option:
        data modify storage selection:data Current.actions[-1].label.color set value "black"
        data modify storage selection:data Current.actions[-1].label.with[0].color set value "black"
        data modify storage selection:data Current.actions[-1].tooltip[1] set value {"translate": "menu.selection.hidden", "color": "dark_gray", "bold": false}
        data remove storage selection:data Current.actions[-1].tooltip[2]
        data modify storage selection:data Current.actions[-1].locked set value true

    execute if data storage selection:data Current.Registry[0].components."selection:unlockable" run 
        data modify storage selection:data Current.actions[-1].tooltip prepend from storage selection:data Current.Registry[0].components."selection:unlockable_desc"

# Loop function if there are more options to be made
scoreboard objectives remove var.locked
data remove storage selection:data Current.Registry[0]
execute if data storage selection:data Current.Registry[0] run return run function ~/

# Lock selections once all slots have been used
execute if data storage selection:data Current.actions[{equipped:true, random:true}] expand:
    data modify storage selection:data Current.actions[{random:false}].equipped set value false
    function ./lock_options

scoreboard objectives add var.occupied_slots dummy
scoreboard objectives add var.remaining_slots dummy
execute store result score @s var.occupied_slots if data storage selection:data Current.actions[{equipped:true,default:false}]
execute store result score @s var.remaining_slots run data get storage selection:data Current.slots
scoreboard players operation @s var.remaining_slots -= @s var.occupied_slots

execute unless data storage selection:data Current{slots:1} if score @s var.remaining_slots matches ..0 run function ./lock_options
function ./lock_options:
    data modify storage selection:data Current.actions[{equipped:false, random:false}].label.color set value "dark_gray"
    data modify storage selection:data Current.actions[{equipped:false, random:false}].label.with[0].color set value "dark_gray"
    data modify storage selection:data Current.actions[{equipped:false, random:false}].label.strikethrough set value true
    data modify storage selection:data Current.actions[{equipped:false, random:false}].action.command set value "trigger menu.selection set -1" 
    data modify storage selection:data Current.actions[{equipped:false, random:false}].locked set value true

execute unless data storage menu:data Current.dialog.body[{"selection_display": true}] run data modify storage menu:data Current.dialog.body append value {
    "selection_display": true,
    "type": "minecraft:plain_message",
    "contents": {
        "translate": "menu.selection.gui.body.selected",
        "color": "gray",
        "with": [
            {
                "text": "N/A",
                "color": "dark_gray"
            }
        ]
    }
}
execute unless data storage selection:data Current{slots:1} function ./display_slots: # Display the number of remaining slots
    data modify storage menu:data Current.dialog.body append value {
        "type": "minecraft:plain_message",
        "contents": {
            "translate": "selection.available_slots",
            "color": "gray",
            "with": [
                {
                    "text": "",
                    "color": "green",
                    "bold": true
                }
            ]
        }
    }
    execute store result storage menu:data Current.dialog.body[-1].contents.with[-1].text int 1 run scoreboard players get @s var.remaining_slots
    data modify storage menu:data Current.dialog.body[-1].contents.with[-1].text set string storage menu:data Current.dialog.body[-1].contents.with[-1].text
    execute if score @s var.remaining_slots matches ..0 run data modify storage menu:data Current.dialog.body[-1].contents.with[-1].color set value "red"

    # Replace text if Random is selected
    execute unless data storage selection:data Current.actions[{equipped:true, random:true}] run return fail
    data remove storage menu:data Current.dialog.body[{"selection_display": true}]
    data modify storage menu:data Current.dialog.body[-1].contents set value [{"translate": "selection.random_selected","with":[[]],"color":"gray"}]
    data modify storage menu:data Current.dialog.body[-1].contents[-1].with[0] append value {"translate": "","color":"gray", "bold": true}
    data modify storage menu:data Current.dialog.body[-1].contents[-1].with[0][-1].translate set from storage selection:data Current.actions[{equipped:true, random:true}].label.translate
    data modify storage menu:data Current.dialog.body[-1].contents[-1].with[0][-1].with set from storage selection:data Current.actions[{equipped:true, random:true}].label.with
    

scoreboard objectives remove var.occupied_slots
scoreboard objectives remove var.remaining_slots

# Copy actions to dialog
data modify storage menu:data Current.dialog.actions set from storage selection:data Current.actions