//=============================================================================
// Module: player_bitmap
//
// Description:
//   A 32x32 pixel bitmap module for a player sprite. It functions
//   as a synchronous ROM with a hardcoded pixel array, providing the RGB
//   color for a given pixel offset. It also generates a HitEdgeCode
//   for simplified collision detection.
//
// Author: [Your Name]
// Date: October 2025
//=============================================================================
module player_bitmap (
    //------------------- System Inputs -------------------
    input  logic        clk,
    input  logic        resetN,

    //------------------- Coordinate Inputs -------------------
    // Offset from the sprite's top-left corner (0-31)
    input  logic [4:0]  offsetX,
    input  logic [4:0]  offsetY,

    // High when the screen pixel is within this sprite's boundary
    input  logic        InsideRectangle,

    //------------------- Video Outputs -------------------
    // High when the output RGB value is not transparent
    output logic        drawingRequest,
    // 8-bit RGB color (3-3-2 format)
    output logic [7:0]  RGBout,
    // 3-bit code indicating which edge is being touched
    output logic [2:0]  HitEdgeCode
);

//=============================================================================
// Local Parameters
//=============================================================================
localparam int OBJECT_WIDTH_X  = 32;
localparam int OBJECT_HEIGHT_Y = 32;

// An 8-bit RGB value representing a transparent pixel.
localparam logic [7:0] TRANSPARENT_COLOR = 8'hFF;


//=============================================================================
// Player Sprite ROM (32x32 pixels)
//=============================================================================
// This is the 8-bit (3-3-2 RGB) color data for the player sprite,
// hardcoded as a 2D array based on your provided pixel data.
logic [0:OBJECT_HEIGHT_Y-1] [0:OBJECT_WIDTH_X-1] [7:0] object_colors = '{
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfa,8'hff,8'hff,8'hfe,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h65,8'h6d,8'h6d,8'h6d,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hed,8'hf6,8'hed,8'hc5,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hf6,8'hed,8'hed,8'hed,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'h04,8'h00,8'h04,8'h04,8'h00,8'h00,8'h24,8'h00,8'h04,8'h00,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'h00,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hb6,8'h24,8'h04,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hda,8'h24,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hff,8'hff,8'hff,8'h00,8'h00,8'h04,8'h24,8'h24,8'h00,8'h04,8'h04,8'h00,8'h00,8'h04,8'h00,8'hff,8'hff,8'hff,8'hfa,8'h24,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h04,8'hfa,8'hff,8'hff,8'h04,8'hf5,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hf5,8'h00,8'h04,8'hff,8'hfa,8'hda,8'h04,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h04,8'hff,8'hff,8'h04,8'hfa,8'hfa,8'h00,8'h00,8'hfe,8'hfa,8'hfe,8'hfa,8'hfa,8'hfa,8'h00,8'h04,8'h00,8'hfa,8'hfa,8'h24,8'hff,8'hff,8'h04,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hff,8'hff,8'h00,8'hfa,8'hfa,8'h24,8'h00,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'h00,8'h04,8'h00,8'hfa,8'hfa,8'h00,8'hff,8'hfa,8'h00,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hff,8'hff,8'h04,8'hfa,8'hfa,8'h00,8'h00,8'hfa,8'hfa,8'hfa,8'hfa,8'hfe,8'hfa,8'h00,8'h04,8'h00,8'hfa,8'hfe,8'h00,8'hff,8'hff,8'h00,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hff,8'hff,8'h00,8'hfa,8'hfa,8'h00,8'h24,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'h00,8'h24,8'h00,8'hfa,8'hfa,8'h04,8'hff,8'hff,8'h00,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hff,8'hff,8'hff,8'h00,8'hfa,8'hff,8'hfe,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfa,8'hfe,8'hfe,8'hfe,8'h00,8'h00,8'hff,8'hff,8'hd6,8'h24,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hff,8'hfa,8'hfa,8'h00,8'h04,8'h04,8'h00,8'h04,8'h04,8'h24,8'h04,8'h24,8'h00,8'h00,8'h00,8'hda,8'hb6,8'hff,8'hff,8'h24,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hb6,8'hda,8'hfa,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfa,8'hb6,8'hff,8'hff,8'hd6,8'hd6,8'hff,8'hff,8'hfb,8'h04,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'h24,8'h04,8'h00,8'h04,8'h04,8'h00,8'h04,8'h00,8'h00,8'h00,8'h24,8'h04,8'h00,8'h24,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'h00,8'hda,8'h00,8'h06,8'h2e,8'h06,8'h06,8'h06,8'h0e,8'h06,8'h05,8'h05,8'h05,8'h00,8'hda,8'hb1,8'h00,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hff,8'hff,8'hb6,8'h00,8'h33,8'h2e,8'h2e,8'h32,8'h32,8'h32,8'h32,8'h32,8'h2e,8'h32,8'h32,8'h2e,8'h00,8'h00,8'hfa,8'hff,8'hff,8'h00,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hff,8'hfa,8'h00,8'h00,8'h2e,8'h2e,8'h2e,8'h2e,8'h2e,8'h2e,8'h2e,8'h2e,8'h05,8'h0d,8'h0d,8'h05,8'h00,8'h00,8'h00,8'hda,8'hff,8'h04,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'h00,8'h00,8'h04,8'h00,8'hff,8'h00,8'h24,8'h00,8'h04,8'h04,8'hf4,8'hf8,8'hfc,8'hf8,8'h24,8'h04,8'h24,8'h04,8'h04,8'h24,8'hff,8'h00,8'h00,8'h00,8'h04,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'h04,8'hed,8'hf6,8'hed,8'hed,8'h04,8'h04,8'h0e,8'h06,8'h2e,8'h04,8'hf8,8'hf8,8'hf8,8'hf8,8'h04,8'h06,8'h05,8'h05,8'h20,8'h00,8'h04,8'hed,8'hf6,8'hed,8'hed,8'h24,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'h24,8'hed,8'hed,8'hed,8'hed,8'h04,8'h00,8'h04,8'h06,8'h05,8'h2e,8'h2e,8'h2e,8'h05,8'h06,8'h06,8'h06,8'h26,8'h00,8'h04,8'h04,8'h04,8'hed,8'hed,8'hed,8'hed,8'h00,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'h04,8'h00,8'hff,8'hff,8'h04,8'hff,8'hff,8'hfa,8'h04,8'h04,8'h00,8'h00,8'h00,8'h00,8'hd6,8'hfb,8'hda,8'h00,8'h00,8'hff,8'hff,8'h00,8'h00,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hff,8'hff,8'hff,8'h24,8'hff,8'hff,8'hff,8'hff,8'h24,8'hff,8'hff,8'hda,8'h00,8'h24,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h00,8'hff,8'hff,8'hda,8'h04,8'hff,8'hff,8'hff,8'hff,8'h04,8'hff,8'hff,8'hda,8'h24,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h24,8'hed,8'hed,8'hed,8'hcd,8'hc5,8'h24,8'hff,8'hff,8'hff,8'hff,8'h04,8'hed,8'hed,8'hed,8'hed,8'hed,8'he5,8'h00,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h04,8'hed,8'hfa,8'hed,8'hed,8'hed,8'he5,8'h00,8'hff,8'hff,8'hff,8'hff,8'h24,8'hed,8'hed,8'hed,8'hed,8'hed,8'hed,8'hed,8'h24,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hda,8'hda,8'h04,8'h04,8'h00,8'h24,8'h00,8'h00,8'h00,8'hda,8'hda,8'hda,8'hda,8'hda,8'hd6,8'h00,8'h00,8'h24,8'h04,8'h04,8'h04,8'h00,8'h00,8'hda,8'hda,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hd6,8'hda,8'hda,8'hda,8'hda,8'hda,8'hda,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfa,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	'{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff}
};

//=============================================================================
// Hit Edge Map Logic
//=============================================================================
// Down-sample the 32x32 coordinates to 8x8 for an efficient hit map lookup.
// A division by 4 is a simple and resource-free right bit-shift by 2.
logic [2:0] HitCodeX;
logic [2:0] HitCodeY;
assign HitCodeX = offsetX >> 2;
assign HitCodeY = offsetY >> 2;

// Define human-readable names for the edge codes.
localparam [2:0] HIT_NONE   = 3'd0;
localparam [2:0] HIT_BOTTOM = 3'd1;
localparam [2:0] HIT_LEFT   = 3'd2;
localparam [2:0] HIT_RIGHT  = 3'd3;
localparam [2:0] HIT_TOP    = 3'd4;

// 8x8 map that defines collision zones on the sprite.
logic [0:7][0:7][2:0] hit_colors = '{
    '{HIT_TOP, HIT_TOP, HIT_TOP, HIT_TOP, HIT_TOP, HIT_TOP, HIT_TOP, HIT_TOP}, // Top row
    '{HIT_LEFT, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_RIGHT},
    '{HIT_LEFT, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_RIGHT},
    '{HIT_LEFT, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_RIGHT},
    '{HIT_LEFT, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_RIGHT},
    '{HIT_LEFT, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_RIGHT},
    '{HIT_LEFT, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_NONE, HIT_RIGHT},
    '{HIT_BOTTOM,HIT_BOTTOM,HIT_BOTTOM,HIT_BOTTOM,HIT_BOTTOM,HIT_BOTTOM,HIT_BOTTOM,HIT_BOTTOM} // Bottom row
};


//=============================================================================
// Synchronous Pixel Lookup Logic
//=============================================================================
always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
        // On reset, output a default non-drawing state
        RGBout      <= 8'h00;
        HitEdgeCode <= 3'h0;
    end else begin
        // Default to transparent unless drawing conditions are met.
        RGBout      <= TRANSPARENT_COLOR;
        HitEdgeCode <= HIT_NONE;

        // The InsideRectangle signal acts as a clock enable, preventing
        // unnecessary memory lookups and saving power.
        if (InsideRectangle) begin
            // Perform the two parallel ROM lookups
            RGBout      <= object_colors[offsetY][offsetX];
            HitEdgeCode <= hit_colors[HitCodeY][HitCodeX];
        end
    end
end


//=============================================================================
// Combinatorial Drawing Request Logic
//=============================================================================
// The drawing request is asserted if the looked-up pixel color is
// anything other than the designated transparent color.
assign drawingRequest = (RGBout != TRANSPARENT_COLOR);

endmodule