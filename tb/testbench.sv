`include "axi4_lite_if.sv"
`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "coverage.sv"
`include "assertions.sv"
`include "environment.sv"
`include "test.sv"
`include "axi4lite_slave.sv"
`include "slave.sv"

module tb_top;

  timeunit 1ns;
  timeprecision 1ps;

  bit clk;

  always #5 clk = ~clk;

  axi4_lite_if _if(clk);
  slave s0(.vif(_if.slave));
  assertions a0(.vif(_if.monitor));
  test t0;

  // Reset
  initial begin

    _if.ARESETn = 0;
    repeat (3) @(posedge clk);
    _if.ARESETn <= 1;

  end

  // Run Test
  initial begin

    t0 = new();

    t0.vif = _if;
    t0.num = 1000;

    t0.run();

    $finish;

  end

  // Waveform Generation
  initial begin

    $dumpfile("dump.vcd");
    $dumpvars(0, tb_top);

  end

  initial begin
    #1ms;
    $fatal(1, "[Testbench] Simulation timeout");
  end

endmodule
