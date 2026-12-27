class transaction;

  rand bit [31:0]AWADDR;
  rand bit [2:0]AWPROT;
  rand bit [31:0]WDATA;
  rand bit [3:0]WSTRB;
  rand bit BREADY;
  rand bit [31:0]ARADDR;
  rand bit [2:0]ARPROT;
  rand bit RREADY;
  
  bit ARESETn;
  bit AWVALID;
  bit AWREADY;
  bit WVALID;
  bit WREADY;
  bit BVALID;
  bit [1:0]BRESP;
  bit ARVALID;
  bit ARREADY;
  bit RVALID;
  bit [31:0]RDATA;
  bit [1:0]RRESP;
  
  
  //Constraints
  constraint address_range {
  AWADDR inside {[32'h00000000:32'h0000003C]};
  ARADDR inside {[32'h00000000:32'h0000003C]};
  }
  constraint address_alignment{
    AWADDR[1:0]==2'b00;
    ARADDR[1:0]==2'b00;
  }
  constraint write_strobes{
    WSTRB dist {4'b0000:=5, [4'b0001:4'b1110]:/45, 4'b1111:=50};
  }
  constraint write_data{
    WDATA dist{
      32'h00000000:=5,
	  32'hFFFFFFFF:=5,
      32'hAAAAAAAA:=5,
      32'h55555555:=5,
      32'h00000001:=5,
      32'h80000000:=5,
      [32'h00000000:32'hFFFFFFFF]:/70
    };
  }
  constraint ready_distribution{
    RREADY dist {0:=30, 1:=70};
    BREADY dist {0:=30, 1:=70};
  }
  constraint address_relationship{
    (AWADDR==ARADDR) dist {0:=50, 1:=50};
  }
  constraint boundary_address{
    AWADDR dist {
      32'h00000000:=15,
      32'h00000004:=10,
      32'h00000038:=10,
      32'h0000003C:=15,
      [32'h00000008:32'h00000034]:/50
    };
    
    ARADDR dist {
      32'h00000000:=15,
      32'h00000004:=10,
      32'h00000038:=10,
      32'h0000003C:=15,
      [32'h00000008:32'h00000034]:/50
    };
  }
  
  //Functions
  
  function void print(string tag="--");
    
    $display("-------------%s------------",tag);
    
    $display("Time -> %0t",$time);
    
    $display("Reset -> ARESETn = %b",ARESETn);
    
    $display("AW -> ADDR=%h  PROT=%03b  VALID=%b  READY=%b",
             AWADDR,AWPROT,AWVALID,AWREADY);
    
    $display("W -> DATA=%h  STRB=%04b  VALID=%b  READY=%b",
             WDATA,WSTRB,WVALID,WREADY);
    
    $display("B -> RESP=%02b  VALID=%b  READY=%b",BRESP,BVALID,BREADY);
    
    $display("AR -> ADDR=%h  PROT=%03b  VALID=%b  READY=%b",
             ARADDR,ARPROT,ARVALID,ARREADY);
    
    $display("R -> DATA=%h  RESP=%02b  VALID=%b  READY=%b",
             RDATA,RRESP,RVALID,RREADY);
    
    $display("---------------------------");
    
  endfunction
  
  function void copy(transaction tr);

    // Reset
    tr.ARESETn = this.ARESETn;

    // AW
    tr.AWADDR  = this.AWADDR;
    tr.AWPROT  = this.AWPROT;
    tr.AWVALID = this.AWVALID;
    tr.AWREADY = this.AWREADY;

    // W
    tr.WDATA   = this.WDATA;
    tr.WSTRB   = this.WSTRB;
    tr.WVALID  = this.WVALID;
    tr.WREADY  = this.WREADY;

    // B
    tr.BRESP   = this.BRESP;
    tr.BVALID  = this.BVALID;
    tr.BREADY  = this.BREADY;

    // AR
    tr.ARADDR  = this.ARADDR;
    tr.ARPROT  = this.ARPROT;
    tr.ARVALID = this.ARVALID;
    tr.ARREADY = this.ARREADY;

    // R
    tr.RDATA   = this.RDATA;
    tr.RRESP   = this.RRESP;
    tr.RVALID  = this.RVALID;
    tr.RREADY  = this.RREADY;

  endfunction
  
endclass