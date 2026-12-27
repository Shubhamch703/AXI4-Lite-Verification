module slave(axi4_lite_if.slave vif);

  axi4lite_slave #(.ADDR_WIDTH(32),.DATA_WIDTH(32),.MEM_WORDS(16)) 
  			  dut (
                    // Clock and Reset
                    .aclk    (vif.ACLK),
                    .aresetn (vif.ARESETn),

                    // Write Address
                    .awaddr  (vif.AWADDR),
                    .awvalid (vif.AWVALID),
                    .awready (vif.AWREADY),

                    // Write Data
                    .wdata   (vif.WDATA),
                    .wstrb   (vif.WSTRB),
                    .wvalid  (vif.WVALID),
                    .wready  (vif.WREADY),

                    // Write Response
                    .bresp   (vif.BRESP),
                    .bvalid  (vif.BVALID),
                    .bready  (vif.BREADY),

                    // Read Address
                    .araddr  (vif.ARADDR),
                    .arvalid (vif.ARVALID),
                    .arready (vif.ARREADY),

                    // Read Data
                    .rdata   (vif.RDATA),
                    .rresp   (vif.RRESP),
                    .rvalid  (vif.RVALID),
                    .rready  (vif.RREADY) );

endmodule