interface axi4_lite_if(input bit ACLK);

  logic ARESETn;

  // AW 
  logic        AWVALID;
  logic        AWREADY;
  logic [31:0] AWADDR;
  logic [2:0]  AWPROT;

  // W 
  logic        WVALID;
  logic        WREADY;
  logic [31:0] WDATA;
  logic [3:0]  WSTRB;

  // B
  logic        BVALID;
  logic        BREADY;
  logic [1:0]  BRESP;

  // AR
  logic        ARVALID;
  logic        ARREADY;
  logic [31:0] ARADDR;
  logic [2:0]  ARPROT;

  // R
  logic        RVALID;
  logic        RREADY;
  logic [31:0] RDATA;
  logic [1:0]  RRESP;

  // Modports
  modport slave(input  ACLK, ARESETn,
           			   AWVALID, AWADDR, AWPROT,
                       WVALID, WDATA, WSTRB,
                       BREADY,
                       ARVALID, ARADDR, ARPROT,
                       RREADY,

                output AWREADY,
                       WREADY,
                       BVALID, BRESP,
                       ARREADY,
                       RVALID, RDATA, RRESP);
  
  modport master(input  ACLK, ARESETn,
          				AWREADY,
                        WREADY,
                        BVALID, BRESP,
                        ARREADY,
                        RVALID, RDATA, RRESP,

                 output AWVALID, AWADDR, AWPROT,
                        WVALID, WDATA, WSTRB,
                        BREADY,
                        ARVALID, ARADDR, ARPROT,
                        RREADY);
  
  modport monitor(input ACLK, ARESETn,
                        AWVALID, AWREADY, AWADDR, AWPROT,
                        WVALID, WREADY, WDATA, WSTRB,
                        BVALID, BREADY, BRESP,
                        ARVALID, ARREADY, ARADDR, ARPROT,
                        RVALID, RREADY, RDATA, RRESP);

endinterface