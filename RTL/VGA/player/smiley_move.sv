// (c) Technion IIT, Department of Electrical Engineering 2025
// bomberman-style movement, keeping Xspeed/Yspeed and original FSM structure.

module smiley_move (
    input  logic                 clk,
    input  logic                 resetN,
    input  logic                 startOfFrame,      // short pulse every start of frame ~30Hz
    input  logic                 up_key,            // move Y up
    input  logic                 down_key,          // move Y down
    input  logic                 left_key,          // move X left
    input  logic                 right_key,         // move X right
    input  logic                 bomb_key,          // place bomb (rising edge)
    input  logic                 collision,         // collision if smiley hits an object
    input  logic        [2:0]    HitEdgeCode,
    output logic signed [10:0]   topLeftX,          // output the top left corner
    output logic signed [10:0]   topLeftY,          // can be negative if partly outside
    output logic                 place_bomb         // 1-cycle pulse when bomb placed
);

// parameters (keep original ones if you want to tune)
parameter int INITIAL_X = 280;
parameter int INITIAL_Y = 185;
parameter int INITIAL_X_SPEED = 4;  // step magnitude (we will use fixed-point units)
parameter int INITIAL_Y_SPEED = 4;
parameter int Y_ACCEL = -10;

const int MAX_Y_SPEED = 500;
const int FIXED_POINT_MULTIPLIER = 64; // must be power of two

// movement limits
const int OBJECT_WIDTH_X  = 64;
const int OBJECT_HIGHT_Y  = 64;
const int SafetyMargin    = 2;

const int x_FRAME_LEFT   = (SafetyMargin) * FIXED_POINT_MULTIPLIER;
const int x_FRAME_RIGHT  = (639 - SafetyMargin - OBJECT_WIDTH_X) * FIXED_POINT_MULTIPLIER;
const int y_FRAME_TOP    = (SafetyMargin) * FIXED_POINT_MULTIPLIER;
const int y_FRAME_BOTTOM = (479 - SafetyMargin - OBJECT_HIGHT_Y) * FIXED_POINT_MULTIPLIER;

// edges
const logic [4:0] CORNER = 5'b10000;
const logic [3:0] TOP    = 4'b1000;
const logic [3:0] RIGHT  = 4'b0100;
const logic [3:0] LEFT   = 4'b0010;
const logic [3:0] BOTTOM = 4'b0001;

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

logic [4:0] hit_reg;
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

            // --------------------------------------------------
            IDLE_ST: begin
                // set default speeds (in fixed-point units)
                Xspeed    <= INITIAL_X_SPEED * FIXED_POINT_MULTIPLIER;
                Yspeed    <= INITIAL_Y_SPEED * FIXED_POINT_MULTIPLIER;
                Xposition <= INITIAL_X * FIXED_POINT_MULTIPLIER;
                Yposition <= INITIAL_Y * FIXED_POINT_MULTIPLIER;

                if (startOfFrame)
                    SM_Motion <= MOVE_ST;
            end

            // --------------------------------------------------
            MOVE_ST: begin
                // Default: no movement this cycle
                Xspeed <= 0;
                Yspeed <= 0;

                // Set movement step when arrow keys pressed (one step per frame)
                if (left_key)
                    Xspeed <= - (INITIAL_X_SPEED * FIXED_POINT_MULTIPLIER);
                else if (right_key)
                    Xspeed <=   (INITIAL_X_SPEED * FIXED_POINT_MULTIPLIER);

                if (up_key)
                    Yspeed <= - (INITIAL_Y_SPEED * FIXED_POINT_MULTIPLIER);
                else if (down_key)
                    Yspeed <=   (INITIAL_Y_SPEED * FIXED_POINT_MULTIPLIER);

                // collect collision hits (index by HitEdgeCode)
                if (collision) begin
                    // protect against out-of-range HitEdgeCode (should be 0..4)
                    hit_reg[HitEdgeCode] <= 1'b1;
                end

                if (startOfFrame)
                    SM_Motion <= START_OF_FRAME_ST;
            end

            // --------------------------------------------------
            START_OF_FRAME_ST: begin
                // reuse original collision-handling branch (keeps behavior similar)
                if (hit_reg == CORNER) begin
                    Yspeed <= -Xspeed;
                    Xspeed <= -Yspeed;
                end else begin
                    case (hit_reg[4:1])
                        TOP+RIGHT, LEFT+BOTTOM, TOP+LEFT, BOTTOM+RIGHT: begin
                            Yspeed <= -Xspeed;
                            Xspeed <= -Yspeed;
                        end
                        LEFT, TOP+RIGHT+BOTTOM: begin
                            if (Xspeed < 0)
                                Xspeed <= -Xspeed;
                        end
                        RIGHT, LEFT+BOTTOM+TOP: begin
                            if (Xspeed > 0)
                                Xspeed <= -Xspeed;
                        end
                        TOP, RIGHT+LEFT+BOTTOM: begin
                            if (Yspeed < 0)
                                Yspeed <= -Yspeed;
                        end
                        BOTTOM, TOP+LEFT+RIGHT: begin
                            if (Yspeed > 0)
                                Yspeed <= -Yspeed;
                        end
                        default: ;
                    endcase
                end

                hit_reg <= 5'b00000;
                SM_Motion <= POSITION_CHANGE_ST;
            end

            // --------------------------------------------------
            POSITION_CHANGE_ST: begin
                // apply the speed (fixed-point add)
                Xposition <= Xposition + Xspeed;
                Yposition <= Yposition + Yspeed;

                // (no physics accel here - bomberman movement is discrete)
                SM_Motion <= POSITION_LIMITS_ST;
            end

            // --------------------------------------------------
            POSITION_LIMITS_ST: begin
                // clamp to boundaries
                if (Xposition < x_FRAME_LEFT)
                    Xposition <= x_FRAME_LEFT;
                if (Xposition > x_FRAME_RIGHT)
                    Xposition <= x_FRAME_RIGHT;
                if (Yposition < y_FRAME_TOP)
                    Yposition <= y_FRAME_TOP;
                if (Yposition > y_FRAME_BOTTOM)
                    Yposition <= y_FRAME_BOTTOM;

                SM_Motion <= MOVE_ST;
            end

        endcase
    end
end

// bomb edge detection -> 1-cycle pulse
always_ff @(posedge clk or negedge resetN) begin
    if (!resetN) begin
        bomb_key_d <= 1'b0;
        place_bomb <= 1'b0;
    end else begin
        place_bomb <= (bomb_key & ~bomb_key_d); // rising edge pulse
        bomb_key_d <= bomb_key;
    end
end

// return from FIXED_POINT back to pixel coordinates
assign topLeftX = Xposition / FIXED_POINT_MULTIPLIER;
assign topLeftY = Yposition / FIXED_POINT_MULTIPLIER;

endmodule