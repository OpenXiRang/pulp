`timescale 1ns/1ps
module floonoc_wide_router #(
  parameter int X_ID = 1,
  parameter int Y_ID = 1
)(
  input  logic         clk,
  input  logic         rst_n,
  input  logic         wide_valid,
  input  logic [3:0]   dst_x,
  input  logic [3:0]   dst_y,
  input  logic [255:0] wide_data,
  output logic         local_valid,
  output logic         hop_valid,
  output logic [255:0] out_data
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      local_valid <= 0; hop_valid <= 0; out_data <= 256'd0;
    end else begin
      local_valid <= wide_valid && (dst_x == X_ID[3:0]) && (dst_y == Y_ID[3:0]);
      hop_valid   <= wide_valid && ((dst_x != X_ID[3:0]) || (dst_y != Y_ID[3:0]));
      if (wide_valid) out_data <= wide_data;
    end
  end
endmodule
