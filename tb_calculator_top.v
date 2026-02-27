`timescale 1ns/1ps

module tb_calculator_top;

    reg clk;
    reg reset;
    reg start;
    reg [1:0] opcode;
    reg [15:0] operand_a;
    reg [15:0] operand_b;

    wire signed [15:0] result;
    wire done;
    wire error;
    wire overflow; 

    //////////////////////////////////////////////////////
    // Instantiate DUT
    //////////////////////////////////////////////////////
    calculator_top DUT (
        .clk(clk),
        .reset(reset),
        .start(start),
        .opcode(opcode),
        .operand_a(operand_a),
        .operand_b(operand_b),
        .result(result),
        .done(done),
        .error(error),
        .overflow(overflow)
    );

    //////////////////////////////////////////////////////
    // Clock Generation (100MHz)
    //////////////////////////////////////////////////////
    initial clk = 0;
    always #5 clk = ~clk;

    //////////////////////////////////////////////////////
    // Waveform Dump
    //////////////////////////////////////////////////////
    initial begin
        $dumpfile("calculator_wave.vcd");
        $dumpvars(0, tb_calculator_top);
    end

    //////////////////////////////////////////////////////
    // Test Task (Reusable)
    //////////////////////////////////////////////////////
    task run_test;
        input [15:0] a;
        input [15:0] b;
        input [1:0]  op;
        input [127:0] name;
    begin
        $display("\n---- %s ----", name);

        operand_a = a;
        operand_b = b;
        opcode    = op;

        start = 1;
        @(posedge clk);
        start = 0;

        wait(done);
        @(posedge clk);

      if (error)
    $display("ERROR detected!");
else
    $display("Result = %0d, Overflow = %b", result, overflow);

    end
    endtask

    //////////////////////////////////////////////////////
    // Test Sequence
    //////////////////////////////////////////////////////
    initial begin

        // Initialize
        reset = 1;
        start = 0;
        opcode = 0;
        operand_a = 0;
        operand_b = 0;

        #20;
        reset = 0;
        #10;

        //////////////////////////////////////////////////
        // Run Tests
        //////////////////////////////////////////////////

        // --- Basic Arithmetic ---
    run_test(16'd100, 16'd50,  2'b00, "ADD");      // Result: 150
    run_test(16'd200, 16'd150, 2'b01, "SUB");      // Result: 50
    run_test(16'd120, 16'd10,  2'b10, "DIV");      // Result: 12
    run_test(16'd25,  16'd4,   2'b11, "MUL");      // Result: 100

    // --- Corner Cases ---
    run_test(16'd120, 16'd0,   2'b10, "DIV_0");    // Result: Undefined/Error flag
    
    // --- Signed Arithmetic (2's Complement) ---
    // -20 is 16'hFFEC | 5 is 16'h0005
    run_test(16'shFFEC, 16'sh0005, 2'b00, "S_ADD"); // Result: -15 (16'hFFF1)
    run_test(16'shFFEC, 16'sh0005, 2'b01, "S_SUB"); // Result: -25 (16'hFFE7)
    
    // --- Overflow Tests ---
    // 32760 + 10 = 32770 (Exceeds max signed positive 32767)
    run_test(16'sd32760, 16'sd10,  2'b00, "OVFL");  // Result: -32766 (Wraps around)






        //////////////////////////////////////////////////
        $display("\nAll tests completed successfully.");
        #20;
        $finish;

    end

endmodule
