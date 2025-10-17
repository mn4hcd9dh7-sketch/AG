// Bomberman Static Background
// (c) Technion IIT, Department of Electrical Engineering 2025

module back_ground_draw (
    input  logic        clk,
    input  logic        resetN,
    input  logic [10:0] pixelX,
    input  logic [10:0] pixelY,

    output logic [7:0]  BG_RGB,
    output logic        boardersDrawReq
);

    // screen frame size
    const int xFrameSize   = 635;
    const int yFrameSize   = 475;
    const int bracketOffset = 32;

    // wall block size (indestructible walls in Bomberman)
    const int BLOCK_SIZE = 32;

    // color definitions (3-3-2 format)
    localparam logic [2:0] COLOR_RED   = 3'b000;
    localparam logic [2:0] COLOR_GREEN = 3'b111; 
    localparam logic [2:0] COLOR_GREY  = 3'b100; 
    localparam logic [1:0] COLOR_BLUE  = 2'b10;

    // RGB subchannels
    logic [2:0] redBits;
    logic [2:0] greenBits;
    logic [1:0] blueBits;

    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            redBits   <= COLOR_RED;
            greenBits <= COLOR_GREEN;
            blueBits  <= COLOR_BLUE;
            boardersDrawReq <= 1'b0;
        end else begin
            // defaults: green background
            redBits   <= COLOR_RED;
            greenBits <= COLOR_GREEN;
            blueBits  <= 2'b00;   // greenish
            boardersDrawReq <= 1'b0;

            // 1. draw the grey frame walls
            if ((pixelX <= bracketOffset) || (pixelX >= (xFrameSize - bracketOffset)) ||
                (pixelY <= bracketOffset) || (pixelY >= (yFrameSize - bracketOffset))) begin
                redBits   <= COLOR_GREY;
                greenBits <= COLOR_GREY;
                blueBits  <= 2'b10;
                boardersDrawReq <= 1'b1;
            end

            // 2. draw the internal Bomberman "table" blocks
            // Walls appear every BLOCK_SIZE*2 in both X and Y directions
            else if (((pixelX % (BLOCK_SIZE*2)) < BLOCK_SIZE) &&
                     ((pixelY % (BLOCK_SIZE*2)) < BLOCK_SIZE)) begin
                redBits   <= COLOR_GREY;
                greenBits <= COLOR_GREY;
                blueBits  <= 2'b10;
                boardersDrawReq <= 1'b1;
            end

            // final collect RGB
            BG_RGB <= {blueBits, redBits, greenBits};
        end
    end
endmodule
