//=============================================================================
// Package: game_pkg
//
// Description:
//   A central package for defining shared types, parameters, and game assets.
//=============================================================================
package game_pkg;

//=============================================================================
// Type Definitions
//=============================================================================
typedef enum logic [3:0] {
    GRASS,      // 0
    wallPerm,   // 1
    wallSoft,   // 2
    wallFull,   // 3
    wallDmg     // 4
} cell_type_e;

//=============================================================================
// Global Game Parameters
//=============================================================================
// --- Grid and Cell Parameters ---
localparam int GRID_W = 20;
localparam int GRID_H = 15;
localparam int CELL_SIZE = 32;

// --- Object and Bitmap Parameters ---
localparam int OBJECT_WIDTH_X = 32;
localparam int OBJECT_HEIGHT_Y = 32;
localparam int OBJECT_NUM = 5;
localparam logic [7:0] TRANSPARENT_COLOR = 8'hFF;

//=============================================================================
// Game Assets (Bitmaps)
//=============================================================================
const logic [OBJECT_NUM-1:0][0:OBJECT_HEIGHT_Y-1] [0:OBJECT_WIDTH_X-1] [7:0] object_colors = {// begin of mat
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


endpackage