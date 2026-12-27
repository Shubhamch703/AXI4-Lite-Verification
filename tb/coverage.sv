class coverage;
  
  mailbox #(transaction) cov_mbx;
  transaction item;
  int unsigned sample_count = 0;
  
  covergroup cg;
	
    option.per_instance = 1;
    
    cp_awaddr : coverpoint item.AWADDR[5:2]iff (item.AWADDR < 32'h00000040) {
      bins registers[] = {[0:15]};
    }

    cp_araddr : coverpoint item.ARADDR[5:2]iff (item.ARADDR < 32'h00000040) {
      bins registers[] = {[0:15]};
    }

    cp_wstrb : coverpoint item.WSTRB{
      bins registers[] = {[0:15]};
    }

    cp_wdata : coverpoint item.WDATA{
      bins all_zeroes = {32'h00000000};
      bins all_ones = {32'hFFFFFFFF};
      bins alternating_ones = {32'hAAAAAAAA};
      bins alternating_zeroes = {32'h55555555};
      bins lsb_set = {32'h00000001};
      bins msb_set = {32'h80000000};
      bins others = {[32'h00000002:32'h55555554],[32'h55555556:32'h7FFFFFFF],
                    [32'h80000001:32'hAAAAAAA9],[32'hAAAAAAAB:32'hFFFFFFFE]};
    }

    cp_awprot : coverpoint item.AWPROT{
      bins registers[] = {[0:7]};
    }

    cp_arprot : coverpoint item.ARPROT{
      bins registers[] = {[0:7]};
    }

    cp_bresp : coverpoint item.BRESP{
      bins okay = {2'b00};
      bins decerr = {2'b11};
      ignore_bins slverr = {2'b10};
      illegal_bins exokay = {2'b01};
    }

    cp_rresp : coverpoint item.RRESP{
      bins okay = {2'b00};
      bins decerr = {2'b11};
      ignore_bins slverr = {2'b10};
      illegal_bins exokay = {2'b01};
    }

    cp_addr_relationship : coverpoint(item.AWADDR==item.ARADDR){
      bins same_address = {1};
      bins different_address = {0};
    }

    cross_addr_wstrb : cross	cp_awaddr, cp_wstrb;
    cross_data_wstrb : cross cp_wdata, cp_wstrb;
    cross_wstrb_addr_relationship : cross cp_wstrb, cp_addr_relationship;
    cross_read_write_addr : cross cp_awaddr, cp_araddr;

  endgroup
  
  function new();
    
    cg = new();
    
  endfunction
  
  task run();
    
    $display ("T=%0t [Coverage] starting ...", $time);

    forever begin
      
      cov_mbx.get(item);
      cg.sample();
      sample_count++;
      
    end
    
  endtask
  
  task report();
    
    $display("-------------Coverage Report-------------");

    $display("Total Samples -> %0d", sample_count);

    $display("AWADDR             -> %.2f%%",
             cg.cp_awaddr.get_inst_coverage());

    $display("ARADDR             -> %.2f%%",
             cg.cp_araddr.get_inst_coverage());

    $display("WSTRB              -> %.2f%%",
             cg.cp_wstrb.get_inst_coverage());

    $display("WDATA              -> %.2f%%",
             cg.cp_wdata.get_inst_coverage());

    $display("AWPROT             -> %.2f%%",
             cg.cp_awprot.get_inst_coverage());

    $display("ARPROT             -> %.2f%%",
             cg.cp_arprot.get_inst_coverage());

    $display("BRESP              -> %.2f%%",
             cg.cp_bresp.get_inst_coverage());

    $display("RRESP              -> %.2f%%",
             cg.cp_rresp.get_inst_coverage());

    $display("Address Relation   -> %.2f%%",
             cg.cp_addr_relationship.get_inst_coverage());


    // Cross Coverage

    $display("AWADDR x WSTRB     -> %.2f%%",
             cg.cross_addr_wstrb.get_inst_coverage());

    $display("WDATA x WSTRB      -> %.2f%%",
             cg.cross_data_wstrb.get_inst_coverage());

    $display("WSTRB x Relation   -> %.2f%%",
             cg.cross_wstrb_addr_relationship.get_inst_coverage());

    $display("AWADDR x ARADDR    -> %.2f%%",
             cg.cross_read_write_addr.get_inst_coverage());


    $display("Overall Coverage   -> %.2f%%",
             cg.get_inst_coverage());

    $display("-----------------------------------------");
    
  endtask
  
endclass