import util:coordinates as coords

function level:generate/reset
# Create level pool based on registry
data modify storage level:data Generation.Pool.Segments set value []
data modify storage level:data Generation.Pool.Segments append from storage level:data Registry[{"type": "level:segment"}]

# Start generating segments
data modify storage level:data Generation.Pieces set value []
function ./add_piece_large
function ./add_piece_large
function ./add_piece_large
function ./add_piece_large
function ./add_piece_large
function ./add_piece_medium
function ./add_piece_medium
function ./add_piece_medium
function ./add_piece_medium
function ./add_piece_small
function ./add_piece_small
function ./add_piece_small
function ./add_piece_large:
    data modify storage level:data Generation.Pieces append value {}
    data modify storage level:data Generation.Pieces[-1].scale_x set value 69
    data modify storage level:data Generation.Pieces[-1].scale_y set value 30
    data modify storage level:data Generation.Pieces[-1].scale_z set value 25
function ./add_piece_medium:
    data modify storage level:data Generation.Pieces append value {}
    data modify storage level:data Generation.Pieces[-1].scale_x set value 59
    data modify storage level:data Generation.Pieces[-1].scale_y set value 30
    data modify storage level:data Generation.Pieces[-1].scale_z set value 25
function ./add_piece_small:
    data modify storage level:data Generation.Pieces append value {}
    data modify storage level:data Generation.Pieces[-1].scale_x set value 49
    data modify storage level:data Generation.Pieces[-1].scale_y set value 30
    data modify storage level:data Generation.Pieces[-1].scale_z set value 25

execute positioned coords.play_area.x (coords.play_area.y-5) coords.play_area.z run summon marker ~ ~ ~ {Tags:["level.generate.queued_step"]}
schedule function level:generate/step 1t append