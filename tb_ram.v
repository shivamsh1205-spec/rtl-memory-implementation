
`timescale 1ns/1ps

module tb_simple_dual_port_ram;

    reg [3:0] wr_addr;
    reg [3:0] rd_addr;
    reg clk;
    reg re;
    reg we;
    reg [7:0] data;

    wire [7:0] rd_data;

    integer i;
    integer errors;

    reg [7:0] expected;

    // DUT instantiation
    simple_dual_port_ram dut (
        .wr_addr(wr_addr),
        .rd_addr(rd_addr),
        .clk(clk),
        .re(re),
        .we(we),
        .data(data),
        .rd_data(rd_data)
    );

    // Clock generation
    initial
        clk = 0;

    always #5 clk = ~clk;

    // Test procedure
    initial
    begin
        $dumpfile("ram.vcd");
        $dumpvars(0, tb_simple_dual_port_ram);

        wr_addr = 0;
        rd_addr = 0;
        re = 0;
        we = 0;
        data = 0;
        errors = 0;

        // TEST 1: Write to all 16 locations
        $display("\nTEST 1: Writing all locations");

        for (i = 0; i < 16; i = i + 1)
        begin
            @(negedge clk);
            we = 1;
            re = 0;
            wr_addr = i;
            data = i * 8'h11;
        end

        @(negedge clk);
        we = 0;

        // TEST 2: Read all 16 locations
        $display("\nTEST 2: Reading all locations");

        for (i = 0; i < 16; i = i + 1)
        begin
            @(negedge clk);
            re = 1;
            we = 0;
            rd_addr = i;
            expected = i * 8'h11;

            @(posedge clk);
            #1;

            if (rd_data !== expected)
            begin
                $display("FAIL: Address %0d Expected %h Got %h",
                         i, expected, rd_data);
                errors = errors + 1;
            end
            else
                $display("PASS: Address %0d Data %h", i, rd_data);
        end

        // TEST 3: Simultaneous read and write
        $display("\nTEST 3: Simultaneous read/write");

        @(negedge clk);
        re = 1;
        we = 1;
        rd_addr = 2;
        wr_addr = 3;
        data = 8'hAA;

        @(posedge clk);
        #1;

        if (rd_data !== 8'h22)
        begin
            $display("FAIL: Simultaneous access");
            errors = errors + 1;
        end
        else
            $display("PASS: Simultaneous access");

        // Verify write
        @(negedge clk);
        re = 1;
        we = 0;
        rd_addr = 3;

        @(posedge clk);
        #1;

        if (rd_data !== 8'hAA)
        begin
            $display("FAIL: Write verification");
            errors = errors + 1;
        end
        else
            $display("PASS: Write verification");

        // TEST 4: Same-address collision
        $display("\nTEST 4: Same-address collision");

        @(negedge clk);
        re = 0;
        we = 1;
        wr_addr = 5;
        data = 8'h55;

        @(negedge clk);
        re = 1;
        we = 1;
        rd_addr = 5;
        wr_addr = 5;
        data = 8'h99;

        @(posedge clk);
        #1;

        if (rd_data !== 8'h55)
        begin
            $display("FAIL: Read-first collision");
            errors = errors + 1;
        end
        else
            $display("PASS: Read-first collision");

        // Verify newly written data
        @(negedge clk);
        we = 0;
        re = 1;
        rd_addr = 5;

        @(posedge clk);
        #1;

        if (rd_data !== 8'h99)
        begin
            $display("FAIL: Collision write verification");
            errors = errors + 1;
        end
        else
            $display("PASS: Collision write verification");

        // TEST 5: Both enables disabled
        $display("\nTEST 5: Both enables disabled");

        expected = rd_data;

        @(negedge clk);
        re = 0;
        we = 0;

        @(posedge clk);
        #1;

        if (rd_data !== expected)
        begin
            $display("FAIL: Output hold");
            errors = errors + 1;
        end
        else
            $display("PASS: Output hold");

        // Final result
        $display("\n============================");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TOTAL FAILURES: %0d", errors);

        $display("============================");

        $finish;
    end

endmodule

