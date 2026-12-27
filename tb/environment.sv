class env;

  driver drv;
  monitor mon;
  generator gen;
  scoreboard scb;
  coverage cov;

  mailbox #(transaction) drv_mbx;
  mailbox #(transaction) scb_mbx;
  mailbox #(transaction) cov_mbx;

  event drv_done;

  virtual axi4_lite_if vif;

  function new();

    drv = new();
    mon = new();
    gen = new();
    scb = new();
    cov = new();

    drv_mbx = new();
    scb_mbx = new();
    cov_mbx = new();

    drv.drv_mbx = drv_mbx;
    gen.drv_mbx = drv_mbx;

    mon.scb_mbx = scb_mbx;
    scb.scb_mbx = scb_mbx;

    mon.cov_mbx = cov_mbx;
    cov.cov_mbx = cov_mbx;

    drv.drv_done = drv_done;
    gen.drv_done = drv_done;

  endfunction

  virtual task run();

    drv.vif = vif;
    mon.vif = vif;

    fork : env_threads

      drv.run();
      mon.run();
      gen.run();
      scb.run();
      cov.run();

    join_any

    wait (scb.total_count == gen.num + gen.mem_reg_count + gen.invalid_count);
    wait (cov.sample_count == gen.num + gen.mem_reg_count +gen.invalid_count);

    scb.report();
    cov.report();

    disable env_threads;

  endtask

endclass