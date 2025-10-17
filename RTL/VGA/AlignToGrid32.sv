// (c) Technion IIT, Department of Electrical Engineering 2025
// Module: AlignToGrid32
// Function: Takes X,Y (11-bit) inputs, divides each by 32, multiplies by 32,
//           effectively aligning to the nearest 32-pixel grid (top-left corner).

module AlignToGrid32 (
    input  logic [10:0] X,
    input  logic [10:0] Y,
    output logic [10:0] topLeftX,
    output logic [10:0] topLeftY
);

    // Divide by 32 = shift right by 5 bits
    // Multiply by 32 = shift left by 5 bits
    // Equivalent to clearing the lower 5 bits
    assign topLeftX = {X[10:5], 5'b0};
    assign topLeftY = {Y[10:5], 5'b0};

endmodule
