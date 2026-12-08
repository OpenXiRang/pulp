`timescale 1ns/1ps
module obi_regbus_bridge #(
  parameter int AW = 32,
  parameter int DW = 32
)(
  input  logic          clk,
  input  logic          rst_n,
  input  logic          obi_req,
  output logic          obi_gnt,
  input  logic          obi_we,
  input  logic [AW-1:0] obi_addr,
  input  logic [DW-1:0] obi_wdata,
  output logic          obi_rvalid,
  output logic [DW-1:0] obi_rdata,
  // XiRang / PULP RegBus downstream
  output logic          rb_valid,
  input  logic          rb_ready,
  output logic          rb_write,
  output logic [AW-1:0] rb_addr,
  output logic [DW-1:0] rb_wdata,
  input  logic [DW-1:0] rb_rdata
);
  logic rvalid_q;
  logic [DW-1:0] rdata_q;

  assign obi_gnt    = obi_req && rb_ready;
  assign rb_valid   = obi_req;
  assign rb_write   = obi_we;
  assign rb_addr    = obi_addr;
  assign rb_wdata   = obi_wdata;
  assign obi_rvalid = rvalid_q;
  assign obi_rdata  = rdata_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rvalid_q <= 1'b0;
      rdata_q  <= '0;
    end else begin
      rvalid_q <= obi_req && obi_gnt;
      if (obi_req && obi_gnt) rdata_q <= rb_rdata;
    end
  end
endmodule
