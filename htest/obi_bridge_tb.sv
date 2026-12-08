`timescale 1ns/1ps
module obi_bridge_tb;
  logic clk = 0, rst_n = 0;
  always #5 clk <= ~clk;

  logic obi_req = 0, obi_gnt, obi_we = 0, obi_rvalid;
  logic [31:0] obi_addr = 0, obi_wdata = 0, obi_rdata;
  logic rb_valid, rb_ready = 1, rb_write;
  logic [31:0] rb_addr, rb_wdata, rb_rdata;
  logic [31:0] regs [0:15];

  obi_regbus_bridge dut (.*);

  assign rb_rdata = regs[rb_addr[5:2]];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (int i = 0; i < 16; i++) regs[i] <= 32'd0;
    end else if (rb_valid && rb_ready && rb_write) begin
      regs[rb_addr[5:2]] <= rb_wdata;
    end
  end

  initial begin
    @(negedge clk); rst_n = 1;
    // OBI write 0x5019_AABB -> 0x0C
    @(negedge clk); obi_req = 1; obi_we = 1; obi_addr = 32'h0C; obi_wdata = 32'h5019_AABB;
    @(posedge clk);
    @(negedge clk); obi_req = 0; obi_we = 0;
    while (!obi_rvalid) @(posedge clk);
    // OBI read 0x0C
    @(negedge clk); obi_req = 1; obi_we = 0; obi_addr = 32'h0C;
    @(posedge clk);
    @(negedge clk); obi_req = 0;
    while (!obi_rvalid) @(posedge clk);
    if (obi_rdata !== 32'h5019_AABB) $finish(1);
    $display("PASS pulp: OBI <-> RegBus bridge 0x%08x verified", obi_rdata);
    $finish(0);
  end
endmodule
