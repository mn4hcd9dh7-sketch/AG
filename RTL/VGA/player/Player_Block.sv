//=============================================================================
// Module: Player_Block
//
// Description:
//   Top-level module for the player character. This file replaces the
//   Player_Block.bdf schematic. It instantiates and connects the three
//   sub-modules: player_move, square_object (as a collider), and
//   player_bitmap.
//
// Author: [Your Name]
// Date: October 2025
//=============================================================================
module Player_Block (
    //----------- Top-Level Inputs -----------
    input  logic        clk,
    input  logic        resetN,
    input  logic        startOfFrame,
    input  logic [10:0] pixelX,
    input  logic [10:0] pixelY,
    input  logic        collision,
    // Keyboard Inputs
    input  logic        up_key,
    input  logic        down_key,
    input  logic        left_key,
    input  logic        right_key,
    input  logic        bomb_key,

    //----------- Top-Level Outputs -----------
    output logic        playerDR,        // Player Drawing Request
    output logic [7:0]  playerRGB,       // Player RGB color
    output logic        place_bomb
);

//=============================================================================
// Internal Wires (Connections between modules)
//=============================================================================

// From player_move to player_collider
logic signed [10:0] player_pos_x;
logic signed [10:0] player_pos_y;

// From player_collider to player_bitmap
logic [10:0]        collider_offset_x;
logic [10:0]        collider_offset_y;
logic               is_inside_rectangle;

// From player_bitmap back to player_move (collision feedback loop)
logic [2:0]         bitmap_hit_code;

// From player_bitmap to the final outputs
logic               bitmap_draw_request;


//=============================================================================
// Module Instantiations
//=============================================================================

// 1. The "Brain": Calculates the player's position based on input and collisions.
player_move #(
	.INITIAL_X(32),
	.INITIAL_Y(32)
)player_move_inst(
    .clk          (clk),
    .resetN       (resetN),
    .startOfFrame (startOfFrame),
    .up_key       (up_key),
    .down_key     (down_key),
    .left_key     (left_key),
    .right_key    (right_key),
    .bomb_key     (bomb_key),
    .collision    (collision),
    .HitEdgeCode  (bitmap_hit_code), // Feedback from the bitmap

    .topLeftX     (player_pos_x),    // Output to the collider
    .topLeftY     (player_pos_y),    // Output to the collider
    .place_bomb   (place_bomb)       // Output to the top level
);


// 2. The "Geometric Processor": Checks if the current pixel is inside the
//    player's 32x32 bounding box and calculates the relative offset.
square_object #(
    .OBJECT_WIDTH_X(32),
    .OBJECT_HEIGHT_Y(32)
) player_collider_inst (
    .clk            (clk),
    .resetN         (resetN),
    .pixelX         (pixelX),
    .pixelY         (pixelY),
    .topLeftX       (player_pos_x),    // Input from player_move
    .topLeftY       (player_pos_y),    // Input from player_move

    .offsetX        (collider_offset_x), // Output to the bitmap
    .offsetY        (collider_offset_y), // Output to the bitmap
    .drawingRequest (is_inside_rectangle),// Output to the bitmap
    .RGBout         ()                 // This output is unused in this design
);


// 3. The "Renderer": Looks up the pixel color from the bitmap if it's inside
//    the rectangle and provides the collision feedback.
player_bitmap player_bitmap_inst (
    .clk             (clk),
    .resetN          (resetN),
    // CRITICAL: We slice the 11-bit offset to get the 5 bits needed for the 32x32 sprite
    .offsetX         (collider_offset_x[4:0]),
    .offsetY         (collider_offset_y[4:0]),
    .InsideRectangle (is_inside_rectangle),  // Input from the collider

    .drawingRequest  (bitmap_draw_request),  // Final draw request
    .RGBout          (playerRGB),            // Final RGB output
    .HitEdgeCode     (bitmap_hit_code)       // Feedback to player_move
);

// Connect the final drawing request from the bitmap to the top-level output
assign playerDR = bitmap_draw_request;

endmodule