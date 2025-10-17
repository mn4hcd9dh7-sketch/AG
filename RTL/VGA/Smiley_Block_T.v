// Copyright (C) 2017  Intel Corporation. All rights reserved.
// Your use of Intel Corporation's design tools, logic functions 
// and other software and tools, and its AMPP partner logic 
// functions, and any output files from any of the foregoing 
// (including device programming or simulation files), and any 
// associated documentation or information are expressly subject 
// to the terms and conditions of the Intel Program License 
// Subscription Agreement, the Intel Quartus Prime License Agreement,
// the Intel MegaCore Function License Agreement, or other 
// applicable license agreement, including, without limitation, 
// that your use is for the sole purpose of programming logic 
// devices manufactured by Intel and sold by Intel or its 
// authorized distributors.  Please refer to the applicable 
// agreement for further details.

// PROGRAM		"Quartus Prime"
// VERSION		"Version 17.0.0 Build 595 04/25/2017 SJ Lite Edition"
// CREATED		"Thu Oct 16 23:09:47 2025"

module Smiley_Block_T(
	clk,
	resetN,
	startOfFrame,
	collision,
	Y_direction_key,
	toggle_x_key,
	pixelX,
	pixelY,
	smileyDR,
	smileyRGB
);

parameter	initial_x = 280;
parameter	initial_x_speed = 60;
parameter	initial_y = 185;
parameter	initial_y_speed = 20;

input wire	clk;
input wire	resetN;
input wire	startOfFrame;
input wire	collision;
input wire	Y_direction_key;
input wire	toggle_x_key;
input wire	[10:0] pixelX;
input wire	[10:0] pixelY;
output wire	smileyDR;
output wire	[7:0] smileyRGB;

wire	[2:0] HitEdgeCode;
wire	[10:0] smileyOffsetX;
wire	[10:0] smileyOffsety;
wire	smileyRecDR;
wire	[10:0] SmileyTLX;
wire	[10:0] SmileyTLY;





smiley_move	b2v_inst(
	.clk(clk),
	.resetN(resetN),
	.startOfFrame(startOfFrame),
	.Y_direction_key(Y_direction_key),
	.toggle_x_key(toggle_x_key),
	.collision(collision),
	.HitEdgeCode(HitEdgeCode),
	.topLeftX(SmileyTLX),
	.topLeftY(SmileyTLY));
	defparam	b2v_inst.INITIAL_X = 280;
	defparam	b2v_inst.INITIAL_X_SPEED = 60;
	defparam	b2v_inst.INITIAL_Y = 185;
	defparam	b2v_inst.INITIAL_Y_SPEED = 20;
	defparam	b2v_inst.Y_ACCEL = -2;


smileyBitMap	b2v_inst1(
	.clk(clk),
	.resetN(resetN),
	.InsideRectangle(smileyRecDR),
	.offsetX(smileyOffsetX),
	.offsetY(smileyOffsety),
	.drawingRequest(smileyDR),
	.HitEdgeCode(HitEdgeCode),
	.RGBout(smileyRGB));


square_object	b2v_inst6(
	.clk(clk),
	.resetN(resetN),
	.pixelX(pixelX),
	.pixelY(pixelY),
	.topLeftX(SmileyTLX),
	.topLeftY(SmileyTLY),
	.drawingRequest(smileyRecDR),
	.offsetX(smileyOffsetX),
	.offsetY(smileyOffsety)
	);
	defparam	b2v_inst6.OBJECT_COLOR = 2'b00;
	defparam	b2v_inst6.OBJECT_HEIGHT_Y = 32;
	defparam	b2v_inst6.OBJECT_WIDTH_X = 64;


endmodule
