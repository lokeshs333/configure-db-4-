module adder(
  input [3:0] a,b,
  output [4:0] y
);

  // 4-bit combinational adder
  assign y = a + b;

endmodule


//////////////////////////////////////////////////
// Interface to connect the DUT and UVM testbench.
//////////////////////////////////////////////////
interface adder_if;
  logic [3:0] a;
  logic [3:0] b;
  logic [4:0] y;

endinterface


///////////////////////// Testbench Environment

`include "uvm_macros.svh"
import uvm_pkg::*;

//////////////////////////////////////////////////
// Driver applies random inputs to the DUT through
// the virtual interface.
//////////////////////////////////////////////////
class drv extends uvm_driver;
  `uvm_component_utils(drv)

  virtual adder_if aif;

  function new(input string path = "drv", uvm_component parent = null);
    super.new(path,parent);
  endfunction

  // Get virtual interface from config DB
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if(!uvm_config_db#(virtual adder_if)::get(this,"","aif",aif))
      `uvm_error("DRV","Unable to access interface");
  endfunction

  // Drive random values to the DUT
  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    for(int i = 0; i < 10; i++) begin
      aif.a <= $urandom;
      aif.b <= $urandom;
      #10;
    end

    phase.drop_objection(this);
  endtask

endclass


//////////////////////////////////////////////////
// Agent containing the driver.
//////////////////////////////////////////////////
class agent extends uvm_agent;
  `uvm_component_utils(agent)

  drv d;

  function new(input string inst = "agent", uvm_component c);
    super.new(inst,c);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create driver
    d = drv::type_id::create("drv",this);
  endfunction

endclass


//////////////////////////////////////////////////
// Environment containing the agent.
//////////////////////////////////////////////////
class env extends uvm_env;
  `uvm_component_utils(env)

  agent a;

  function new(input string inst = "env", uvm_component c);
    super.new(inst,c);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create agent
    a = agent::type_id::create("agent",this);
  endfunction

endclass


//////////////////////////////////////////////////
// Test that creates the environment.
//////////////////////////////////////////////////
class test extends uvm_test;
  `uvm_component_utils(test)

  env e;

  function new(input string inst = "test", uvm_component c);
    super.new(inst,c);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create environment
    e = env::type_id::create("env",this);
  endfunction

endclass


//////////////////////////////////////////////////
// Top-level testbench
// Instantiates the DUT, shares the virtual
// interface, and starts the UVM test.
//////////////////////////////////////////////////
module tb;

  adder_if aif();

  // Connect interface to DUT
  adder dut (.a(aif.a), .b(aif.b), .y(aif.y));

  initial begin
    // Share virtual interface with the driver
    uvm_config_db #(virtual adder_if)::set(
      null,
      "uvm_test_top.env.agent.drv",
      "aif",
      aif
    );

    // Start UVM test
    run_test("test");
  end

  // Enable waveform dumping
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end

endmodule










The adder is a simple combinational DUT that adds two 4-bit inputs.
adder_if groups the DUT signals into a single interface.
The virtual interface is shared with the driver using uvm_config_db.
The driver retrieves the virtual interface in build_phase() and drives random input values during run_phase().
The agent contains the driver, the environment contains the agent, and the test creates the environment.
raise_objection() keeps the simulation alive while transactions are being driven, and drop_objection() allows the simulation to end after all inputs have been applied.
run_test("test") starts the UVM test and automatically executes the UVM phases.
