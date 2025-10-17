import game_pkg::*; // Import everything from the package

//=============================================================================
// Module: background_grid
//
// Description:
//   Top-level module for the game's background. It uses parameters and assets
//   from game_pkg to calculate the final RGB value for each pixel coordinate.
//=============================================================================
module background_grid (
    //----------- System Inputs -----------
    input  logic        clk,
    input  logic        resetN,
    input  logic [10:0] pixelX,
    input  logic [10:0] pixelY,
    input  logic        startOfFrame,

    //----------- Video Outputs -----------
    output logic [7:0]  RGBout,
    output cell_type_e  cell_type_at_xy // Now uses the package type
);

//=============================================================================
// Parameters derived from the imported package
//=============================================================================
localparam int CELL_X_BITS = $clog2(GRID_W);
localparam int CELL_Y_BITS = $clog2(GRID_H);
localparam int OFFSET_BITS = $clog2(CELL_SIZE);

//=============================================================================
// Cell Map and Initialization
//=============================================================================
const cell_type_e cell_map_init [0:GRID_H-1][0:GRID_W-1] = '{
    // Map data remains the same...
    '{GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS},
    '{GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS},
    '{wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,wallFull,wallFull,wallFull,wallFull,wallFull,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallSoft,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallSoft,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallSoft,GRASS,GRASS,GRASS,wallDmg,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallSoft,GRASS,wallDmg,wallDmg,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallSoft,GRASS,GRASS,wallDmg,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallSoft,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,GRASS,wallPerm},
    '{wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm,wallPerm}
};

cell_type_e cell_map [0:GRID_H-1][0:GRID_W-1] = cell_map_init;

//=============================================================================
// Coordinate and Map Lookup Logic
//=============================================================================
logic [CELL_X_BITS-1:0] cellX;
logic [CELL_Y_BITS-1:0] cellY;
logic [OFFSET_BITS-1:0] offsetX;
logic [OFFSET_BITS-1:0] offsetY;
cell_type_e current_cell_type;

assign cellX   = pixelX >> OFFSET_BITS;
assign cellY   = pixelY >> OFFSET_BITS;
assign offsetX = pixelX[OFFSET_BITS-1:0];
assign offsetY = pixelY[OFFSET_BITS-1:0];
assign current_cell_type = cell_map[cellY][cellX];
assign cell_type_at_xy   = current_cell_type;

//=============================================================================
// Final RGB Selection Logic (Router logic is now here)
//=============================================================================
always_comb begin
    // Look up the color from the assets ROM in the package
    logic [7:0] selected_color;
	 selected_color = object_colors[current_cell_type][offsetY][offsetX];

    // Check for transparency and default to grass if needed
    if (selected_color != TRANSPARENT_COLOR) begin
        RGBout = selected_color;
    end
    else begin
        RGBout = object_colors[GRASS][offsetY][offsetX];
    end
end

endmodule