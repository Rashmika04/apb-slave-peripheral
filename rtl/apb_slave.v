`timescale 1ns/1ps

module apb_slave (
    input        PCLK,
    input        PRESETn,

    input        PSEL,
    input        PENABLE,
    input        PWRITE,

    input  [31:0] PADDR,
    input  [31:0] PWDATA,

    output reg [31:0] PRDATA,
    output            PREADY,
    output            PSLVERR,

    output reg [31:31] control_reg,
    output reg [31:0] tx_data_reg,
    output reg [31:0] rx_data_reg,
    output reg [31:31] status_reg
);

    // APB register addresses
    localparam ADDR_CONTROL = 8'h00;
    localparam ADDR_TX_DATA = 8'h04;
    localparam ADDR_RX_DATA = 8'h08;
    localparam ADDR_STATUS  = 8'h0C;

    // --------------------------------------------------
    // APB transfer
    //
    // Transfer occurs during ACCESS phase:
    // PSEL = 1
    // PENABLE = 1
    // --------------------------------------------------

    wire apb_access;

    assign apb_access = PSEL && PENABLE;

    // Single-cycle peripheral
    assign PREADY = 1'b1;

    // No error for implemented register accesses
    assign PSLVERR = 1'b0;


    // --------------------------------------------------
    // Write registers
    // --------------------------------------------------

    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin

            control_reg <= 1'b0;
            tx_data_reg <= 32'h00000000;
            rx_data_reg <= 32'h00000000;
            status_reg  <= 1'b0;

        end

        else if (apb_access && PWRITE) begin

            case (PADDR[7:0])

                ADDR_CONTROL:
                    control_reg <= PWDATA[0];

                ADDR_TX_DATA:
                    tx_data_reg <= PWDATA;

                ADDR_RX_DATA:
                    rx_data_reg <= PWDATA;

                ADDR_STATUS:
                    status_reg <= PWDATA[0];

                default:
                    begin
                        // Ignore undefined addresses
                    end

            endcase

        end

    end


    // --------------------------------------------------
    // Read registers
    // --------------------------------------------------

    always @(*) begin

        PRDATA = 32'h00000000;

        if (apb_access && !PWRITE) begin

            case (PADDR[7:0])

                ADDR_CONTROL:
                    PRDATA = {31'b0, control_reg};

                ADDR_TX_DATA:
                    PRDATA = tx_data_reg;

                ADDR_RX_DATA:
                    PRDATA = rx_data_reg;

                ADDR_STATUS:
                    PRDATA = {31'b0, status_reg};

                default:
                    PRDATA = 32'h00000000;

            endcase

        end

    end

endmodule
