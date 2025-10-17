//=============================================================================
// Module: bombBitMap
//
// Description:
//   A 32x32 pixel bitmap module for a Bomberman bomb sprite. It functions
//   as a synchronous ROM with a hardcoded pixel array, providing the RGB
//   color for a given pixel offset. It uses a transparent color keying
//   system and a drawing request signal for easy integration.
//
// (c) Technion IIT, Department of Electrical Engineering 2025
//=============================================================================
module bombBitMap (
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
localparam int BOMB_WIDTH  = 32;
localparam int BOMB_HEIGHT = 32;

// An 8-bit RGB value representing a transparent pixel.
// Any pixel with this color in the bitmap will not be drawn.
localparam logic [7:0] TRANSPARENT_COLOR = 8'hFF;


//=============================================================================
// Bomb Sprite ROM (32x32 pixels)
//=============================================================================
// This is the 8-bit (3-3-2 RGB) color data for the bomb sprite, hardcoded
// as a 2D array.
// Color Key:
//   'h00: Black       (Bomb Body)
//   'hFF: Transparent (Background)
//   'hE0: Red         (Fuse Tip)
//   'hFB: White       (Fuse/Glint)
//
logic [0:BOMB_HEIGHT-1][0:BOMB_WIDTH-1] [7:0] object_colors  = {
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfe,8'hf4,8'hfe,8'hff,8'hff,8'hff,8'hfa,8'hf0,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hf5,8'hf9,8'hff,8'hf4,8'hf9,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfe,8'hfe,8'hfe,8'hfe,8'hfe,8'hff,8'hf9,8'hf8,8'hfd,8'hf0,8'hf9,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfe,8'hfd,8'hfc,8'hfd,8'hfd,8'hfd,8'hfe,8'hfc,8'hfc,8'hfc,8'hf4,8'hf9,8'hfe,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfe,8'hfc,8'hfc,8'hfd,8'hff,8'hff,8'hfe,8'hf8,8'hfc,8'hfc,8'hfc,8'hfc,8'hf4,8'hf0,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfd,8'hfc,8'hf8,8'hfe,8'hff,8'hff,8'hff,8'hfa,8'hf0,8'hf0,8'hf4,8'hfc,8'hf0,8'hf9,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h6d,8'h24,8'h24,8'h24,8'hd4,8'hf4,8'h24,8'h24,8'h6d,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfa,8'hf0,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h2d,8'h24,8'h2d,8'h6d,8'h91,8'h91,8'h6d,8'h24,8'h6d,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hfe,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hb6,8'hb6,8'hb6,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'hb6,8'hb6,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hda,8'hda,8'h24,8'h24,8'h24,8'h24,8'h2d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h6d,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h6d,8'h24,8'h24,8'h24,8'h25,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h71,8'h71,8'h71,8'h24,8'h24,8'h24,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h92,8'hb6,8'hb6,8'h91,8'h6d,8'h24,8'h24,8'h6d,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h6d,8'h24,8'h24,8'h25,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h71,8'h91,8'hb6,8'hb6,8'h91,8'h6d,8'h24,8'h24,8'h6d,8'hdb,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h2d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h71,8'h91,8'h96,8'hb6,8'h91,8'h6d,8'h24,8'h24,8'hda,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hda,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h92,8'hb6,8'hb6,8'h91,8'h6d,8'h24,8'hb6,8'hda,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h91,8'hb6,8'hb6,8'h91,8'h6d,8'h24,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h91,8'hb6,8'h91,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h04,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h91,8'hb6,8'h91,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h71,8'h91,8'h71,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hda,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h6d,8'hff,8'hff},
	{8'hff,8'hff,8'hda,8'h24,8'h04,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'hb6,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h25,8'h04,8'h24,8'h24,8'h25,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h2d,8'h24,8'hda,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'h91,8'h6d,8'h24,8'h04,8'h24,8'h25,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h2d,8'h6d,8'h91,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hda,8'h24,8'h24,8'h24,8'h24,8'h2d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h91,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hb6,8'h24,8'h24,8'h24,8'h04,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hda,8'hda,8'h91,8'h24,8'h24,8'h24,8'h24,8'h04,8'h04,8'h24,8'h24,8'h24,8'h25,8'hda,8'hda,8'hda,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff},
	{8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hdb,8'h92,8'h92,8'h92,8'h92,8'h92,8'h92,8'h92,8'h92,8'h92,8'hb6,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff,8'hff}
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