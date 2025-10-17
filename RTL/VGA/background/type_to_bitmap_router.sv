//=============================================================================
// Module: type_to_bitmap_router
//
// Description:
//   A combinatorial multiplexer that selects a final_dr and RGB output
//   from one of several bitmap sources based on an input cell_type.
//   Designed to be easily extensible.
//=============================================================================
typedef enum logic [3:0] {
    GRASS,
    wallPerm,
    wallSoft,
	 wallfull,
	 walldmg
    // Add new cell types here, e.g., WATER, LAVA etc.
} cell_type_e;

module type_to_bitmap_router (
    //----------- Control Input -----------
   input  cell_type_e cell_type,
	input  logic[4:0] offsetX,
	input  logic[4:0] offsetY,
    //----------- Final Muxed Outputs -----------
   output logic [7:0] final_rgb
);
	localparam int OBJECT_WIDTH_X = 32;
	localparam int OBJECT_HEIGHT_Y = 32;
	localparam int OBJECT_NUM = 5;
	localparam int ARRAY_SIZE = $clog2(OBJECT_NUM); 
	localparam logic [7:0] TRANSPARENT_COLOR = 8'hFF;
	logic [ARRAY_SIZE-1:0][0:OBJECT_HEIGHT_Y-1] [0:OBJECT_WIDTH_X-1] [7:0] object_colors = {// begin of mat
	 // grass image : 0
	{{8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h7d,8'h79,8'h39,8'h39,8'h39,8'h39,8'h7d,8'h7d,8'h7d,8'h79,8'h39,8'h39},
	{8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h7d,8'h7d,8'h7d,8'h79,8'h39,8'h39},
	{8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h39,8'h79,8'h7d,8'h79,8'h39,8'h39,8'h39},
	{8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39},
	{8'h7d,8'h79,8'h79,8'h79,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39},
	{8'h7d,8'h7d,8'h7d,8'h79,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h79,8'h79,8'h39,8'h39},
	{8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35},
	{8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39},
	{8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h7d},
	{8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h35,8'h39,8'h79,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h79,8'h79,8'h7d},
	{8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h79,8'h39,8'h39,8'h39,8'h35,8'h39,8'h79,8'h79,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h79,8'h39},
	{8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h79,8'h79,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39},
	{8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39},
	{8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35},
	{8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35},
	{8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39},
	{8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35},
	{8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35},
	{8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35},
	{8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35},
	{8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h35,8'h35,8'h39,8'h39},
	{8'h39,8'h39,8'h79,8'h79,8'h39,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h7d,8'h7d,8'h79,8'h39,8'h35,8'h35,8'h39,8'h39},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h79,8'h7d,8'h7d,8'h79,8'h39,8'h39,8'h39,8'h39},
	{8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h79,8'h79,8'h7d,8'h79,8'h39,8'h39,8'h39,8'h39},
	{8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h79,8'h79,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35},
	{8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h79,8'h79,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h7d,8'h79,8'h35,8'h35,8'h35,8'h35,8'h39,8'h39,8'h39,8'h39,8'h35,8'h35}},
	 // permenant wall image:1
	{{8'h20,8'h20,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h20,8'h60,8'h80,8'h80,8'h80,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'h20,8'h20,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h20},
	{8'h20,8'h80,8'h80,8'ha0,8'ha0,8'ha0,8'h80,8'h80,8'h20,8'h60,8'ha0,8'hc0,8'hc0,8'hc0,8'hc0,8'hc0,8'hc0,8'ha0,8'ha0,8'ha0,8'ha0,8'h80,8'h20,8'h60,8'hc0,8'hc0,8'hc0,8'ha0,8'ha0,8'h80,8'h80,8'h20},
	{8'h60,8'ha0,8'h80,8'ha0,8'ha0,8'h80,8'h80,8'h80,8'h20,8'ha0,8'ha0,8'ha0,8'ha0,8'ha0,8'ha0,8'h80,8'h80,8'ha0,8'h80,8'h80,8'ha0,8'h80,8'h20,8'ha0,8'ha0,8'ha0,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h20},
	{8'h60,8'ha0,8'h80,8'ha0,8'h80,8'h80,8'h80,8'h60,8'h20,8'hc0,8'h80,8'h60,8'h80,8'h80,8'h80,8'h60,8'h60,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'hc0,8'h80,8'h80,8'h80,8'h60,8'h80,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'hc0,8'h60,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'hc0,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h80,8'h60,8'h80,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h60,8'h80,8'h80,8'h80,8'h80,8'h60,8'h20,8'ha0,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'hc0,8'h80,8'ha0,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'hc0,8'h60,8'ha0,8'h60,8'h60,8'h60,8'h80,8'h60,8'h20},
	{8'h20,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h80,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'h80,8'h60,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h20},
	{8'h20,8'h60,8'h60,8'h20,8'h60,8'h60,8'h60,8'h60,8'h20,8'h60,8'h60,8'h60,8'h60,8'h20,8'h20,8'h20,8'h20,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20},
	{8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20},
	{8'h20,8'h80,8'hc0,8'hc0,8'hc0,8'hc0,8'ha0,8'h80,8'hc0,8'hc0,8'hc0,8'ha0,8'ha0,8'h80,8'h60,8'h20,8'h60,8'ha0,8'hc0,8'hc0,8'hc0,8'ha0,8'h80,8'hc0,8'hc0,8'ha0,8'ha0,8'h80,8'h80,8'h80,8'h60,8'h20},
	{8'h60,8'hc0,8'h80,8'h60,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'hc0,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'h80,8'ha0,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h60,8'h20},
	{8'h60,8'hc0,8'h60,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h80,8'h60,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h20},
	{8'h60,8'hc0,8'h60,8'h80,8'h60,8'h60,8'h80,8'h80,8'h80,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'ha0,8'h80,8'h60,8'h80,8'h60,8'h80,8'h60,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h20},
	{8'h60,8'hc0,8'h60,8'h80,8'h60,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'hc0,8'h80,8'h60,8'h80,8'h60,8'h80,8'h60,8'h60,8'h80,8'h80,8'h80,8'h60,8'h80,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'hc0,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h60,8'h80,8'h80,8'h60,8'h60,8'h80,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h60,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h80,8'h60,8'h60,8'h60,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20},
	{8'h60,8'ha0,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h20,8'h60,8'h60,8'h20,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h80,8'h20,8'h20,8'h60,8'h60,8'h60,8'h60,8'h20},
	{8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20},
	{8'h20,8'h60,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'h20,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h20,8'h20},
	{8'h20,8'h80,8'hc0,8'hc0,8'ha0,8'ha0,8'h80,8'h60,8'h20,8'h80,8'hc0,8'hc0,8'h80,8'h80,8'h80,8'ha0,8'hc0,8'ha0,8'ha0,8'h80,8'h80,8'h60,8'h20,8'h80,8'ha0,8'ha0,8'ha0,8'ha0,8'h80,8'h80,8'h60,8'h20},
	{8'h60,8'hc0,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h20,8'hc0,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'ha0,8'h80,8'h60,8'h60,8'h80,8'h80,8'h60,8'h60,8'h20},
	{8'h60,8'hc0,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'hc0,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'hc0,8'h80,8'h80,8'h60,8'h60,8'h80,8'h80,8'h60,8'h20},
	{8'h60,8'ha0,8'h60,8'h80,8'h60,8'h80,8'h80,8'h60,8'h20,8'h80,8'h80,8'h80,8'h60,8'h60,8'h80,8'h80,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h20},
	{8'h60,8'ha0,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'ha0,8'h80,8'h80,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60},
	{8'h60,8'ha0,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h20,8'hc0,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60},
	{8'h60,8'ha0,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h60,8'h60,8'h60,8'h80,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60},
	{8'h20,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h80,8'h80,8'h60,8'h60,8'h60,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'ha0,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20},
	{8'h20,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h60,8'h80,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h80,8'h80,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20},
	{8'h20,8'h60,8'h20,8'h60,8'h60,8'h60,8'h60,8'h60,8'h20,8'h60,8'h60,8'h60,8'h20,8'h20,8'h60,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h60,8'h20,8'h60,8'h60,8'h20,8'h60,8'h20,8'h60,8'h20},
	{8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20}},
	//wooden wall image : 2
	{{8'h24,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h24,8'h24,8'h24},
	{8'h24,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h24,8'h24,8'h24},
	{8'h24,8'h64,8'h6c,8'hb4,8'hb4,8'h90,8'h90,8'h90,8'h90,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'h90,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb4,8'hb4,8'h90,8'h90,8'h90,8'h90,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb4,8'hb0,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h90,8'h90,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'hb0,8'h90,8'h64,8'h64,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h6c,8'h6c,8'h6c,8'h6c,8'h6c,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h64,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h24,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h64,8'h24,8'h64,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h64,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h64,8'h6c,8'h90,8'h90,8'h64,8'h64,8'h64,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h24,8'h6c,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h24,8'h6c,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h90,8'h90,8'h90,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h8c,8'h64,8'h24},
	{8'h24,8'h24,8'h64,8'h6c,8'h6c,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24}},
	//full wall image :3
	{{8'h8c,8'h8c,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h8c,8'h8c,8'h8c,8'h8c},
	{8'h8c,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h8c},
	{8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hac,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hac,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hb0,8'hd0,8'hd0,8'hb0,8'hd0,8'hb0,8'hb0,8'hb0,8'hb0,8'hac,8'hac,8'hac},
	{8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hac,8'hac,8'hac},
	{8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac},
	{8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64}},
	//damage wall image :4
	{{8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hcc,8'hcc,8'hcc,8'hcc,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hac,8'hac},
	{8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hd0,8'hd0,8'hcc,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hac,8'hac},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hd0,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hcc,8'hcc},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hd0,8'hcc,8'hcc,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hcc},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hd0,8'hcc,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hcc,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hcc,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hd0,8'hd0},
	{8'hac,8'hac,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hac,8'hac,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hac,8'hac,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hcc,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hcc,8'hcc,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hd0,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hd0,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hcc,8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hd0,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hcc,8'hcc,8'hd0,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hd0},
	{8'hcc,8'hcc,8'hd0,8'hd0,8'hcc,8'hcc,8'hcc,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hcc,8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hcc,8'hcc},
	{8'hcc,8'hcc,8'hd0,8'hd0,8'hcc,8'hac,8'hcc,8'hcc,8'hd0,8'hd0,8'hd0,8'hd0,8'hcc,8'hac,8'hac,8'hac,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hd0,8'hcc,8'hcc}}

	};//end of mat

		
	always_comb begin
			if (object_colors[cell_type][offsetY][offsetX] != TRANSPARENT_COLOR) begin
				// Perform the ROM lookup using the relative coordinates
				final_rgb = object_colors[cell_type][offsetY][offsetX];
			end
			else begin 
				final_rgb = object_colors[0][offsetY][offsetX];//make the grass the last background
			end
	end

endmodule