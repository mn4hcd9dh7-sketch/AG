// (c) Technion IIT, Department of Electrical Engineering 2025
// MODIFIED: This module now controls a "player" with 8-directional movement
// and simpler "stop-on-collision" logic.

// RENAMED: from smiley_move to player_move
module player_move (
    input  logic                 clk,
    input  logic                 resetN,
    input  logic                 startOfFrame,      // short pulse every start of frame ~30Hz
    input  logic                 up_key,            // move Y up
    input  logic                 down_key,          // move Y down
    input  logic                 left_key,          // move X left
    input  logic                 right_key,         // move X right
    input  logic                 bomb_key,          // place bomb (rising edge)
    input  logic                 collision,         // collision if player hits an object
    input  logic        [2:0]    HitEdgeCode,
    output logic signed [10:0]   topLeftX,          // output the top left corner
    output logic signed [10:0]   topLeftY,          // can be negative if partly outside
    output logic                 place_bomb         // 1-cycle pulse when bomb placed
);

// parameters
parameter int INITIAL_X = 280;
parameter int INITIAL_Y = 185;
parameter int INITIAL_X_SPEED = 4;
parameter int INITIAL_Y_SPEED = 4;
// REMOVED: Unused Y_ACCEL parameter 

// REMOVED: Unused MAX_Y_SPEED constant
const int FIXED_POINT_MULTIPLIER = 64; // must be power of two

// movement limits
const int OBJECT_WIDTH_X  = 64;
const int OBJECT_HIGHT_Y  = 64; // CHANGED NAME: From HIGHT_Y to HEIGHT_Y for correct spelling
const int SafetyMargin    = 2;

const int x_FRAME_LEFT   = (SafetyMargin) * FIXED_POINT_MULTIPLIER;
const int x_FRAME_RIGHT  = (639 - SafetyMargin - OBJECT_WIDTH_X) * FIXED_POINT_MULTIPLIER;
const int y_FRAME_TOP    = (SafetyMargin) * FIXED_POINT_MULTIPLIER;
const int y_FRAME_BOTTOM = (479 - SafetyMargin - OBJECT_HIGHT_Y) * FIXED_POINT_MULTIPLIER;

// edges (used for indexing hit_reg)
// NOTE: These are now just indices, not flags for arithmetic.
const logic [2:0] EDGE_BOTTOM = 3'd1;
const logic [2:0] EDGE_LEFT   = 3'd2;
const logic [2:0] EDGE_RIGHT  = 3'd3;
const logic [2:0] EDGE_TOP    = 3'd4;
// REMOVED: Corner and arithmetic-based edge flags [cite: 40, 41, 42]

enum logic [2:0] {
    IDLE_ST,
    MOVE_ST,
    START_OF_FRAME_ST,
    POSITION_CHANGE_ST,
    POSITION_LIMITS_ST
} SM_Motion;

int Xspeed;      // fixed-point units (same scale as Xposition)
int Yspeed;
int Xposition;   // fixed-point position (value * FIXED_POINT_MULTIPLIER)
int Yposition;
logic [4:0] hit_reg; // A bit is set for each edge that has a collision
logic bomb_key_d;

// Initialize and main FSM
always_ff @(posedge clk or negedge resetN) begin : fsm_sync_proc
    if (!resetN) begin
        SM_Motion <= IDLE_ST;
        Xspeed    <= 0;
        Yspeed    <= 0;
        Xposition <= 0;
        Yposition <= 0;
        hit_reg   <= 5'b0;
    end else begin
        case (SM_Motion)

            IDLE_ST: begin
                // Initialize position and wait for the first frame to start
                Xposition <= INITIAL_X * FIXED_POINT_MULTIPLIER;
                Yposition <= INITIAL_Y * FIXED_POINT_MULTIPLIER;
                if (startOfFrame)
                    SM_Motion <= MOVE_ST;
            end

            MOVE_ST: begin
                // Default to no movement this cycle
                Xspeed <= 0;
                Yspeed <= 0;

                // MODIFIED: Changed from if/else-if to separate if statements
                // This allows for simultaneous key presses and diagonal movement.
                if (left_key)
                    Xspeed <= - (INITIAL_X_SPEED * FIXED_POINT_MULTIPLIER);
                if (right_key)
                    Xspeed <=   (INITIAL_X_SPEED * FIXED_POINT_MULTIPLIER);
                if (up_key)
                    Yspeed <= - (INITIAL_Y_SPEED * FIXED_POINT_MULTIPLIER);
                if (down_key)
                    Yspeed <=   (INITIAL_Y_SPEED * FIXED_POINT_MULTIPLIER);

                // Collect collision hits from the past frame
                if (collision) begin
                    // ADDED: Safety check to prevent out-of-bounds access
                    if (HitEdgeCode < 5) begin
                        hit_reg[HitEdgeCode] <= 1'b1;
                    end
                end

                if (startOfFrame)
                    SM_Motion <= START_OF_FRAME_ST;
            end

            START_OF_FRAME_ST: begin
                // MODIFIED: Replaced complex bouncing logic with simple "stop on collision".
                // This is more suitable for a Bomberman-style game.
                if (hit_reg[EDGE_LEFT] && Xspeed < 0)
                    Xspeed <= 0; // Stop moving left into an obstacle
                if (hit_reg[EDGE_RIGHT] && Xspeed > 0)
                    Xspeed <= 0; // Stop moving right into an obstacle
                if (hit_reg[EDGE_TOP] && Yspeed < 0)
                    Yspeed <= 0; // Stop moving up into an obstacle
                if (hit_reg[EDGE_BOTTOM] && Yspeed > 0)
                    Yspeed <= 0; // Stop moving down into an obstacle

                hit_reg <= 5'b0; // Clear collision flags for the next frame
                SM_Motion <= POSITION_CHANGE_ST;
            end

            POSITION_CHANGE_ST: begin
                // Apply the final calculated speed to the player's position
                Xposition <= Xposition + Xspeed;
                Yposition <= Yposition + Yspeed;
                SM_Motion <= POSITION_LIMITS_ST;
            end

            POSITION_LIMITS_ST: begin
                // Clamp position to keep the player within the screen boundaries
                if (Xposition < x_FRAME_LEFT)
                    Xposition <= x_FRAME_LEFT;
                if (Xposition > x_FRAME_RIGHT)
                    Xposition <= x_FRAME_RIGHT;
                if (Yposition < y_FRAME_TOP)
                    Yposition <= y_FRAME_TOP;
                if (Yposition > y_FRAME_BOTTOM)
                    Yposition <= y_FRAME_BOTTOM;
                
                SM_Motion <= MOVE_ST; // Return to listening state for next frame
            end

        endcase
    end
end

// Bomb placement: generate a 1-cycle pulse on the rising edge of bomb_key
always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
        bomb_key_d <= 1'b0;
        place_bomb <= 1'b0;
    end else begin
        bomb_key_d <= bomb_key;
        // Generate pulse if bomb_key is high now AND was low last cycle
        place_bomb <= (bomb_key & ~bomb_key_d);
    end
end

// Convert from fixed-point back to integer pixel coordinates for output
assign topLeftX = Xposition / FIXED_POINT_MULTIPLIER;
assign topLeftY = Yposition / FIXED_POINT_MULTIPLIER;

endmodule