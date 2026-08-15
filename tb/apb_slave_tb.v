`timescale 1ns/1ps

module apb_slave_tb;

    reg        PCLK;
    reg        PRESETn;

    reg        PSEL;
    reg        PENABLE;
    reg        PWRITE;

    reg [31:0] PADDR;
    reg [31:0] PWDATA;

    wire [31:0] PRDATA;
    wire        PREADY;
    wire        PSLVERR;

    wire        control_reg;
    wire [31:0] tx_data_reg;
    wire [31:0] rx_data_reg;
    wire        status_reg;


    // ==================================================
    // DUT
    // ==================================================

    apb_slave dut (

        .PCLK       (PCLK),
        .PRESETn    (PRESETn),

        .PSEL       (PSEL),
        .PENABLE    (PENABLE),
        .PWRITE     (PWRITE),

        .PADDR      (PADDR),
        .PWDATA     (PWDATA),

        .PRDATA     (PRDATA),
        .PREADY     (PREADY),
        .PSLVERR    (PSLVERR),

        .control_reg(control_reg),
        .tx_data_reg(tx_data_reg),
        .rx_data_reg(rx_data_reg),
        .status_reg (status_reg)
    );


    // ==================================================
    // CLOCK
    // ==================================================

    always #5 PCLK = ~PCLK;


    // ==================================================
    // APB WRITE TASK
    // ==================================================

    task apb_write;

        input [31:0] addr;
        input [31:0] data;

        begin

            // -----------------------------
            // SETUP PHASE
            // -----------------------------

            @(negedge PCLK);

            PADDR   = addr;
            PWDATA  = data;
            PWRITE  = 1'b1;
            PSEL    = 1'b1;
            PENABLE = 1'b0;


            // -----------------------------
            // ACCESS PHASE
            // -----------------------------

            @(negedge PCLK);

            PENABLE = 1'b1;


            // Complete transfer
            @(posedge PCLK);


            // -----------------------------
            // Return to IDLE
            // -----------------------------

            @(negedge PCLK);

            PSEL    = 1'b0;
            PENABLE = 1'b0;
            PWRITE  = 1'b0;
            PADDR   = 32'b0;
            PWDATA  = 32'b0;

        end

    endtask


    // ==================================================
    // APB READ TASK
    // ==================================================

    task apb_read;

        input  [31:0] addr;
        output [31:0] data;

        begin

            // -----------------------------
            // SETUP PHASE
            // -----------------------------

            @(negedge PCLK);

            PADDR   = addr;
            PWRITE  = 1'b0;
            PSEL    = 1'b1;
            PENABLE = 1'b0;


            // -----------------------------
            // ACCESS PHASE
            // -----------------------------

            @(negedge PCLK);

            PENABLE = 1'b1;


            // Allow combinational PRDATA
            #1;

            data = PRDATA;


            // -----------------------------
            // Return to IDLE
            // -----------------------------

            @(negedge PCLK);

            PSEL    = 1'b0;
            PENABLE = 1'b0;
            PADDR   = 32'b0;

        end

    endtask


    // ==================================================
    // TEST
    // ==================================================

    reg [31:0] read_value;

    initial begin

        // ------------------------------------------------
        // Waveform
        // ------------------------------------------------

        $dumpfile("apb_slave.vcd");
        $dumpvars(0, apb_slave_tb);


        // ------------------------------------------------
        // Initial values
        // ------------------------------------------------

        PCLK    = 1'b0;
        PRESETn = 1'b0;

        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWRITE  = 1'b0;

        PADDR   = 32'b0;
        PWDATA  = 32'b0;


        // ------------------------------------------------
        // Reset
        // ------------------------------------------------

        #20;

        PRESETn = 1'b1;

        #10;


        $display("----------------------------------------");
        $display("APB SLAVE TEST");
        $display("----------------------------------------");


        // ==================================================
        // TEST 1: CONTROL REGISTER
        // ==================================================

        apb_write(32'h00, 32'h00000001);

        apb_read(32'h00, read_value);

        if (read_value == 32'h00000001)

            $display(
                "PASS: CONTROL register = 0x%08h",
                read_value
            );

        else

            $display(
                "FAIL: CONTROL expected 0x00000001, got 0x%08h",
                read_value
            );


        // ==================================================
        // TEST 2: TX DATA REGISTER
        // ==================================================

        apb_write(32'h04, 32'hA5A5A5A5);

        apb_read(32'h04, read_value);

        if (read_value == 32'hA5A5A5A5)

            $display(
                "PASS: TX_DATA register = 0x%08h",
                read_value
            );

        else

            $display(
                "FAIL: TX_DATA expected 0xA5A5A5A5, got 0x%08h",
                read_value
            );


        // ==================================================
        // TEST 3: RX DATA REGISTER
        // ==================================================

        apb_write(32'h08, 32'h12345678);

        apb_read(32'h08, read_value);

        if (read_value == 32'h12345678)

            $display(
                "PASS: RX_DATA register = 0x%08h",
                read_value
            );

        else

            $display(
                "FAIL: RX_DATA expected 0x12345678, got 0x%08h",
                read_value
            );


        // ==================================================
        // TEST 4: STATUS REGISTER
        // ==================================================

        apb_write(32'h0C, 32'h00000001);

        apb_read(32'h0C, read_value);

        if (read_value == 32'h00000001)

            $display(
                "PASS: STATUS register = 0x%08h",
                read_value
            );

        else

            $display(
                "FAIL: STATUS expected 0x00000001, got 0x%08h",
                read_value
            );


        // ==================================================
        // TEST 5: PREADY
        // ==================================================

        if (PREADY == 1'b1)

            $display("PASS: PREADY asserted");

        else

            $display("FAIL: PREADY not asserted");


        // ==================================================
        // TEST 6: PSLVERR
        // ==================================================

        if (PSLVERR == 1'b0)

            $display("PASS: PSLVERR inactive");

        else

            $display("FAIL: PSLVERR unexpectedly asserted");


        // ==================================================
        // COMPLETE
        // ==================================================

        $display("----------------------------------------");
        $display("APB SLAVE TEST COMPLETE");
        $display("----------------------------------------");

        #50;

        $finish;

    end

endmodule
