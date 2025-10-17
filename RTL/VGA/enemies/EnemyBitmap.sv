//=============================================================================
// Module: enemyBitMap
//
// Description:
//   A 32x32 pixel bitmap module for a bomberman enemy sprite. It functions
//   as a synchronous ROM with a hardcoded pixel array, providing the RGB
//   color for a given pixel offset. It uses a transparent color keying
//   system and a drawing request signal for easy integration.
//
// (c) Technion IIT, Department of Electrical Engineering 2025
//=============================================================================
module EnemyBitMap (
    //------------------- System Inputs -------------------
    input  logic        clk,
    input  logic        resetN,

    //------------------- Coordinate Inputs -------------------
    // Offset from the sprite's top-left corner (0-31)
    input  logic [10:0]  offsetX,
    input  logic [10:0]  offsetY,

    // High when the screen pixel is within this sprite's boundary
    input  logic        InsideRectangle,

    //------------------- Video Outputs -------------------
    // High when the output RGB value is not transparent
    output logic        drawingRequest,
    // 8-bit RGB color (3-3-2 format)
    output logic [7:0]  RGBout
);

//=============================================================================
// Local Parameters
//=============================================================================
localparam int enemy_WIDTH  = 32;
localparam int enemy_HEIGHT = 32;

// An 8-bit RGB value representing a transparent pixel.
// Any pixel with this color in the bitmap will not be drawn.
localparam logic [7:0] TRANSPARENT_COLOR = 8'hFF;


//=============================================================================
// enemy Sprite ROM (32x32 pixels)
//=============================================================================
// This is the 8-bit (3-3-2 RGB) color data for the enemy sprite, hardcoded
// as a 2D array.
// Color Key:
//   'h00: Black       (enemy Body)
//   'hFF: Transparent (Background)
//   'hE0: Red         (Fuse Tip)
//   'hFB: White       (Fuse/Glint)
//
logic [0:enemy_HEIGHT-1][0:enemy_WIDTH-1] [7:0] object_colors  = {
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h24,8'h24,8'h24,8'h04,8'h24,8'h24,8'h24,8'h04,8'h24,8'h24,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h24,8'h24,8'h94,8'h94,8'h94,8'h95,8'h94,8'h95,8'h94,8'h95,8'h94,8'h94,8'h24,8'h04,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hd9,8'hb5,8'h04,8'h00,8'h95,8'h95,8'h95,8'h94,8'h94,8'h94,8'h94,8'h95,8'h94,8'h94,8'h04,8'h04,8'hd5,8'hd9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hd9,8'h04,8'h04,8'h94,8'h94,8'h94,8'h94,8'h95,8'h94,8'h94,8'h94,8'h94,8'h95,8'h94,8'h94,8'h95,8'h95,8'h24,8'h04,8'hd9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h24,8'h94,8'h94,8'h94,8'h95,8'h95,8'h95,8'h94,8'h94,8'h95,8'h94,8'h94,8'h95,8'h94,8'h94,8'h95,8'h94,8'h94,8'h95,8'h00,8'hd9,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hf9,8'h24,8'h94,8'h94,8'h94,8'h24,8'h94,8'h95,8'h95,8'h94,8'h95,8'h94,8'h94,8'h94,8'h94,8'h94,8'h95,8'h94,8'h24,8'h95,8'h94,8'h94,8'h04,8'hf9,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hd9,8'h24,8'h94,8'h95,8'h94,8'h04,8'h94,8'h95,8'h95,8'h94,8'h94,8'h95,8'h94,8'h95,8'h95,8'h95,8'h94,8'h95,8'h04,8'h95,8'h95,8'h95,8'h24,8'hd9,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hd9,8'h04,8'h94,8'h04,8'h04,8'h04,8'h04,8'h24,8'h04,8'h94,8'h94,8'h94,8'h94,8'h94,8'h95,8'h04,8'h04,8'h00,8'h24,8'h04,8'h04,8'h95,8'h24,8'hd9,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h24,8'h24,8'h94,8'h94,8'hd9,8'hd9,8'hd9,8'h24,8'h04,8'h04,8'h04,8'h04,8'h94,8'h95,8'h04,8'h04,8'h04,8'h04,8'h04,8'hd9,8'hd9,8'hd9,8'h95,8'h94,8'h24,8'h04,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h04,8'h24,8'h94,8'h94,8'hdd,8'hff,8'hff,8'hd9,8'h04,8'h04,8'hd9,8'h24,8'h94,8'h95,8'h04,8'hd9,8'h24,8'h24,8'hd9,8'hff,8'hff,8'hdd,8'h95,8'h95,8'h24,8'h04,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h24,8'h24,8'h94,8'h95,8'hdd,8'hff,8'hff,8'hf9,8'h24,8'h24,8'hd9,8'h04,8'h94,8'h95,8'h04,8'hd9,8'h04,8'h24,8'hf9,8'hff,8'hff,8'hdd,8'h95,8'h94,8'h24,8'h24,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h24,8'h24,8'h95,8'h94,8'hd9,8'hdd,8'hff,8'hff,8'h04,8'h24,8'hd9,8'h95,8'h94,8'h94,8'h94,8'hd9,8'h24,8'h24,8'hff,8'hff,8'hff,8'hdd,8'h94,8'h95,8'h24,8'h24,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h24,8'h24,8'h94,8'h94,8'h95,8'h95,8'hff,8'hff,8'hd9,8'hd9,8'h94,8'h94,8'h95,8'h95,8'h95,8'h95,8'hd9,8'hd9,8'hff,8'hdd,8'h95,8'h94,8'h95,8'h94,8'h24,8'h24,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h24,8'h24,8'h95,8'h95,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h95,8'h95,8'h94,8'h95,8'h95,8'h94,8'h99,8'h95,8'h04,8'h04,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h04,8'h24,8'h95,8'h95,8'h95,8'h95,8'h94,8'h94,8'h94,8'h95,8'h95,8'h95,8'h94,8'h95,8'h95,8'h99,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h95,8'h95,8'h04,8'h24,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h00,8'h24,8'h95,8'h94,8'h94,8'h94,8'h95,8'h95,8'h95,8'h95,8'h04,8'h04,8'h24,8'h24,8'h04,8'h24,8'h95,8'h94,8'h95,8'h94,8'h94,8'h95,8'h95,8'h95,8'h04,8'h04,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hd9,8'h04,8'h95,8'h94,8'h94,8'h94,8'h94,8'h04,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h04,8'h94,8'h95,8'h94,8'h94,8'h94,8'h04,8'hd9,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hd9,8'h24,8'h94,8'h94,8'h94,8'h95,8'h04,8'h04,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h04,8'h04,8'h95,8'h94,8'h94,8'h94,8'h00,8'hf9,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'h04,8'h95,8'h94,8'h94,8'h94,8'h24,8'h04,8'h24,8'h24,8'h04,8'h04,8'h04,8'h24,8'h24,8'h24,8'h04,8'h04,8'h94,8'h95,8'h94,8'h94,8'h00,8'hf9,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h04,8'h95,8'h94,8'h94,8'h24,8'h04,8'h04,8'h94,8'h95,8'h94,8'h94,8'h94,8'h95,8'h04,8'h04,8'h04,8'h95,8'h95,8'h94,8'h04,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h04,8'h04,8'h95,8'h94,8'h95,8'h94,8'h95,8'h94,8'h94,8'h94,8'h95,8'h95,8'h94,8'h95,8'h95,8'h94,8'h04,8'h04,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'hb5,8'h24,8'h04,8'h94,8'h95,8'h95,8'h95,8'h94,8'h94,8'h94,8'h94,8'h94,8'h94,8'h04,8'h04,8'hd4,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h04,8'h04,8'h95,8'h95,8'h95,8'h95,8'h95,8'h95,8'h95,8'h95,8'h95,8'h94,8'h04,8'h04,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'h24,8'h04,8'h04,8'h04,8'h24,8'h24,8'h04,8'h24,8'h04,8'h24,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf9,8'hf9,8'hf9,8'hf9,8'hf9,8'hf9,8'hf9,8'hf9,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff}
};



//=============================================================================
// Synchronous Pixel Lookup Logic
//=============================================================================
always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
        // On reset, output a default non-drawing state
        RGBout <= TRANSPARENT_COLOR;
    end else begin
        // Default to transparent unless drawing conditions are met.
        // This ensures no ghosting if InsideRectangle de-asserts.
        RGBout <= TRANSPARENT_COLOR;

        // The InsideRectangle signal acts as a clock enable, preventing
        // unnecessary memory lookups and saving power.
        if (InsideRectangle) begin
            // Perform the ROM lookup using the relative coordinates
            RGBout <= object_colors[offsetY][offsetX];
        end
    end
end


//=============================================================================
// Combinatorial Drawing Request Logic
//=============================================================================
// The drawing request is asserted if the looked-up pixel color is
// anything other than the designated transparent color. This logic is
// purely combinatorial and reacts instantly to changes in RGBout.
assign drawingRequest = (RGBout != TRANSPARENT_COLOR);

endmodule