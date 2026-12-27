module assertions(axi4_lite_if.monitor vif);
  
  bit aw_received;
  bit w_received;
  bit ar_received;
  
  //Valid must remain high until ready is there
  awvalid_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.AWVALID && !vif.AWREADY) |=> (vif.AWVALID == 1)
  )else $error("Assertion -> AWVALID dropped before handshake");
    
  wvalid_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.WVALID && !vif.WREADY) |=> (vif.WVALID == 1)
  )else $error("Assertion -> WVALID dropped before handshake");
    
  bvalid_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.BVALID && !vif.BREADY) |=> (vif.BVALID == 1)
  )else $error("Assertion -> BVALID dropped before handshake");
    
  arvalid_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.ARVALID && !vif.ARREADY) |=> (vif.ARVALID == 1)
  )else $error("Assertion -> ARVALID dropped before handshake");

  rvalid_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.RVALID && !vif.RREADY) |=> (vif.RVALID == 1)
  )else $error("Assertion -> RVALID dropped before handshake");
    
  //Payload must reamin stable until accepted
  aw_payload_stable : assert property(
  @(posedge vif.ACLK) disable iff (!vif.ARESETn)
  (vif.AWVALID && !vif.AWREADY) |=>
  $stable({vif.AWADDR, vif.AWPROT})
) else $error("Assertion -> AW Payload changed before handshake");

  w_payload_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.WVALID && !vif.WREADY) |=>
    $stable({vif.WDATA, vif.WSTRB})
  ) else $error("Assertion -> W Payload changed before handshake");

  b_payload_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.BVALID && !vif.BREADY) |=>
    $stable(vif.BRESP)
  ) else $error("Assertion -> B Payload changed before handshake");

  ar_payload_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.ARVALID && !vif.ARREADY) |=>
    $stable({vif.ARADDR, vif.ARPROT})
  ) else $error("Assertion -> AR Payload changed before handshake");

  r_payload_stable : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    (vif.RVALID && !vif.RREADY) |=>
    $stable({vif.RDATA, vif.RRESP})
  ) else $error("Assertion -> R Payload changed before handshake");
    
  //BVALID only after AW and W Handshake
  always_ff @(posedge vif.ACLK or negedge vif.ARESETn) begin

    if (!vif.ARESETn)begin

      aw_received <= 1'b0;
      w_received  <= 1'b0;

    end

    else if (vif.BVALID && vif.BREADY)begin

      aw_received <= 1'b0;
      w_received  <= 1'b0;

    end

    else begin

      if (vif.AWVALID && vif.AWREADY)
        aw_received <= 1'b1;

      if (vif.WVALID && vif.WREADY)
        w_received <= 1'b1;

    end

  end

  b_dependency : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.BVALID |-> (aw_received && w_received)
  ) else $error("Assertion -> BVALID asserted before AW and W handshakes");
    
  //RVALID only after AR Handshake
  always_ff @(posedge vif.ACLK or negedge vif.ARESETn) begin

    if (!vif.ARESETn)begin

      ar_received <= 1'b0;
      
    end

    else if (vif.RVALID && vif.RREADY)begin

      ar_received <= 1'b0;

    end

    else begin

      if (vif.ARVALID && vif.ARREADY)
        ar_received <= 1'b1;

    end

  end

  r_dependency : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.RVALID |-> (ar_received == 1'b1)
  ) else $error("Assertion -> RVALID asserted before AR handshakes");
    
  // BRESP should be legal when BVALID is high
  bresp_legal : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.BVALID |-> (vif.BRESP inside {2'b00, 2'b10, 2'b11})
  ) else $error("Assertion -> Illegal BRESP value: %02b",$sampled(vif.BRESP));


  // RRESP should be legal when RVALID is high
  rresp_legal : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.RVALID |-> (vif.RRESP inside {2'b00, 2'b10, 2'b11})
  ) else $error("Assertion -> Illegal RRESP value: %02b",$sampled(vif.RRESP));

  // During reset, all VALID signals should be low
  reset_valid : assert property(
    @(posedge vif.ACLK)
    (!vif.ARESETn) |-> ({vif.AWVALID, vif.WVALID, vif.BVALID,
                         vif.ARVALID, vif.RVALID} == 5'b00000)
  ) else $error("Assertion -> VALID signals are not low during reset");


  // Handshake signals should not contain X or Z
  unknown_check : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    !$isunknown({vif.AWVALID, vif.AWREADY,
                 vif.WVALID,  vif.WREADY,
                 vif.BVALID,  vif.BREADY,
                 vif.ARVALID, vif.ARREADY,
                 vif.RVALID,  vif.RREADY})
  ) else $error("Assertion -> X or Z detected in handshake signals");
    
  // Payload signals should not contain X or Z
  // AW payload
  aw_payload_check : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.AWVALID |-> !$isunknown({vif.AWADDR, vif.AWPROT})
  ) else $error("Assertion -> X or Z detected in AW payload");


  // W payload
  w_payload_check : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.WVALID |-> !$isunknown({vif.WDATA, vif.WSTRB})
  ) else $error("Assertion -> X or Z detected in W payload");


  // B payload
  b_payload_check : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.BVALID |-> !$isunknown(vif.BRESP)
  ) else $error("Assertion -> X or Z detected in B payload");


  // AR payload
  ar_payload_check : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.ARVALID |-> !$isunknown({vif.ARADDR, vif.ARPROT})
  ) else $error("Assertion -> X or Z detected in AR payload");


  // R payload
  r_payload_check : assert property(
    @(posedge vif.ACLK) disable iff (!vif.ARESETn)
    vif.RVALID |-> !$isunknown({vif.RDATA, vif.RRESP})
  ) else $error("Assertion -> X or Z detected in R payload");


endmodule