
module tb_async_fifo;

    logic PCLK = 0;
    logic rclk = 0;
    logic PRESETn = 0;

    logic PSEL = 0;
    logic PENABLE = 0;
    logic PWRITE = 0;
    logic [7:0] PADDR = 0;
    logic [31:0] PWDATA = 0;

    logic [31:0] PRDATA;
    logic PREADY;
    logic PSLVERR;

    int pass_count = 0;

    always #5 PCLK = ~PCLK;
    always #15 rclk = ~rclk;

    apb_async_fifo #(
        .DATA_WIDTH(8),
        .FIFO_DEPTH(16)
    ) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR),
        .rclk(rclk)
    );

    // APB write transaction
    task automatic apb_write(
        input logic [7:0] address,
        input logic [31:0] data,
        input logic expected_error
    );
        @(negedge PCLK);
        PSEL = 1'b1;
        PENABLE = 1'b0;
        PWRITE = 1'b1;
        PADDR = address;
        PWDATA = data;

        @(negedge PCLK);
        PENABLE = 1'b1;

        @(posedge PCLK);
        #1;

        if (PSLVERR !== expected_error) begin
            $display("FAIL: APB WRITE address=%h error=%b expected=%b",
                     address, PSLVERR, expected_error);
            $fatal(1);
        end else begin
            $display("PASS: APB WRITE address=%h data=%h",
                     address, data);
            pass_count++;
        end

        @(negedge PCLK);
        PSEL = 1'b0;
        PENABLE = 1'b0;
        PWRITE = 1'b0;
    endtask

    // APB read transaction with wait-state support
    task automatic apb_read(
        input logic [7:0] address,
        input logic [31:0] expected_data,
        input logic [31:0] mask,
        input logic expected_error
    );
        logic completed;
        logic [31:0] received_data;
        logic received_error;

        completed = 1'b0;

        @(negedge PCLK);
        PSEL = 1'b1;
        PENABLE = 1'b0;
        PWRITE = 1'b0;
        PADDR = address;

        @(negedge PCLK);
        PENABLE = 1'b1;

        // Wait until APB slave asserts PREADY
        while (!completed) begin
            @(posedge PCLK);

            if (PREADY) begin
                #1;
                received_data = PRDATA;
                received_error = PSLVERR;
                completed = 1'b1;
            end
        end

        if (received_error !== expected_error) begin
            $display("FAIL: APB READ address=%h error=%b expected=%b",
                     address, received_error, expected_error);
            $fatal(1);
        end

        if ((received_data & mask) !== (expected_data & mask)) begin
            $display("FAIL: APB READ address=%h expected=%h received=%h",
                     address, expected_data, received_data);
            $fatal(1);
        end

        $display("PASS: APB READ address=%h data=%h error=%b",
                 address, received_data, received_error);
        pass_count++;

        @(negedge PCLK);
        PSEL = 1'b0;
        PENABLE = 1'b0;
    endtask

    initial begin
        $dumpfile("apb_fifo_full_integration.vcd");
        $dumpvars(0, tb_async_fifo);

        $display("======================================");
        $display("APB ASYNCHRONOUS FIFO INTEGRATION TEST");
        $display("======================================");

        // Reset
        #40;
        PRESETn = 1'b1;

        repeat (5) @(posedge PCLK);

        // Test 1: Initial status
        $display("--------------------------------------");
        $display("TEST 1: REGISTER ACCESS");

        apb_read(8'h00, 32'h00000005, 32'h00000007, 1'b0);
        apb_read(8'h08, 32'h00000001, 32'h00000001, 1'b0);

        // Test 2: APB writes FIFO data
        $display("--------------------------------------");
        $display("TEST 2: APB FIFO WRITE");

        for (int i = 0; i < 8; i++) begin
            apb_write(8'h04, 32'h00000010 + i, 1'b0);
        end

        // Allow write pointer to synchronize into read domain
        repeat (6) @(posedge rclk);

        // Test 3: Check occupancy
        $display("--------------------------------------");
        $display("TEST 3: FIFO STATUS");

        apb_read(8'h00, 32'h00000004, 32'h00000007, 1'b0);
        apb_read(8'h0C, 32'h00000008, 32'h0000001F, 1'b0);

        // Test 4: Read FIFO data through APB DATA register
        $display("--------------------------------------");
        $display("TEST 4: APB FIFO DATA READ");

        for (int i = 0; i < 8; i++) begin
            apb_read(
                8'h04,
                32'h00000010 + i,
                32'h000000FF,
                1'b0
            );
        end

        repeat (6) @(posedge PCLK);

        // Test 5: FIFO empty
        $display("--------------------------------------");
        $display("TEST 5: FIFO EMPTY");

        apb_read(8'h00, 32'h00000005, 32'h00000007, 1'b0);

        // Test 6: Empty FIFO data read must return error
        apb_read(8'h04, 32'h00000000, 32'h000000FF, 1'b1);

        // Test 7: Disable FIFO
        $display("--------------------------------------");
        $display("TEST 6: FIFO CONTROL");

        apb_write(8'h08, 32'h00000000, 1'b0);
        apb_read(8'h08, 32'h00000000, 32'h00000001, 1'b0);

        // Test 8: Write while disabled must return error
        apb_write(8'h04, 32'h000000AA, 1'b1);

        // Test 9: Re-enable FIFO
        apb_write(8'h08, 32'h00000001, 1'b0);
        apb_read(8'h08, 32'h00000001, 32'h00000001, 1'b0);

        $display("======================================");
        $display("APB FIFO INTEGRATION TEST COMPLETED");
        $display("TOTAL PASS CHECKS: %0d", pass_count);
        $display("======================================");

        #30;
        $finish;
    end

    initial begin
        #100000;
        $display("FAIL: Simulation timeout");
        $fatal(1);
    end

endmodule
