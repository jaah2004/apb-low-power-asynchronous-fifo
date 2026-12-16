// ============================================================
// APB-Controlled Asynchronous FIFO
// Top module: apb_async_fifo
// Baseline parameters: DATA_WIDTH=8, FIFO_DEPTH=16
//
// Notes:
// - FIFO_DEPTH must be a power of two and >= 4.
// - DATA_WIDTH must be between 1 and 32 (APB PWDATA is 32-bit).
// - Occupancy is a write-clock-domain estimate based on the
//   synchronized read pointer; it is not an instantaneous global count.
// ============================================================

module async_fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int FIFO_DEPTH = 16
)(
    input  logic                         wclk,
    input  logic                         rclk,
    input  logic                         rst_n,

    input  logic                         wr_en,
    input  logic [DATA_WIDTH-1:0]        wr_data,
    output logic                         full,

    input  logic                         rd_en,
    output logic [DATA_WIDTH-1:0]        rd_data,
    output logic                         empty,

    // Approximate occupancy in the write-clock domain.
    output logic [$clog2(FIFO_DEPTH):0]  wr_occupancy
);

    localparam int ADDR_WIDTH = $clog2(FIFO_DEPTH);
    localparam int PTR_WIDTH  = ADDR_WIDTH + 1;

    logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

    logic [PTR_WIDTH-1:0] wbin, wgray;
    logic [PTR_WIDTH-1:0] rbin, rgray;

    logic [PTR_WIDTH-1:0] wbin_next, wgray_next;
    logic [PTR_WIDTH-1:0] rbin_next, rgray_next;

    (* ASYNC_REG = "TRUE" *) logic [PTR_WIDTH-1:0] rgray_sync1, rgray_sync2;
    (* ASYNC_REG = "TRUE" *) logic [PTR_WIDTH-1:0] wgray_sync1, wgray_sync2;

    logic full_next, empty_next;

    function automatic logic [PTR_WIDTH-1:0]
        bin_to_gray(input logic [PTR_WIDTH-1:0] binary);
        bin_to_gray = (binary >> 1) ^ binary;
    endfunction

    function automatic logic [PTR_WIDTH-1:0]
        gray_to_bin(input logic [PTR_WIDTH-1:0] gray);
        logic [PTR_WIDTH-1:0] binary;
        integer i;
        begin
            binary[PTR_WIDTH-1] = gray[PTR_WIDTH-1];
            for (i = PTR_WIDTH-2; i >= 0; i = i-1)
                binary[i] = binary[i+1] ^ gray[i];
            gray_to_bin = binary;
        end
    endfunction

    always_comb begin
        wbin_next  = wbin + (wr_en && !full);
        wgray_next = bin_to_gray(wbin_next);
        full_next  = (wgray_next ==
                     {~rgray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
                        rgray_sync2[PTR_WIDTH-3:0]});

        rbin_next  = rbin + (rd_en && !empty);
        rgray_next = bin_to_gray(rbin_next);
        empty_next = (rgray_next == wgray_sync2);
    end

    // Write pointer and full flag
    always_ff @(posedge wclk or negedge rst_n) begin
        if (!rst_n) begin
            wbin <= '0;
            wgray <= '0;
            full <= 1'b0;
        end else begin
            wbin <= wbin_next;
            wgray <= wgray_next;
            full <= full_next;
        end
    end

    // Dual-clock FIFO storage write port
    always_ff @(posedge wclk) begin
        if (rst_n && wr_en && !full)
            mem[wbin[ADDR_WIDTH-1:0]] <= wr_data;
    end

    // Read pointer and empty flag
    always_ff @(posedge rclk or negedge rst_n) begin
        if (!rst_n) begin
            rbin <= '0;
            rgray <= '0;
            empty <= 1'b1;
        end else begin
            rbin <= rbin_next;
            rgray <= rgray_next;
            empty <= empty_next;
        end
    end

    // Registered FIFO read data
    always_ff @(posedge rclk or negedge rst_n) begin
        if (!rst_n)
            rd_data <= '0;
        else if (rd_en && !empty)
            rd_data <= mem[rbin[ADDR_WIDTH-1:0]];
    end

    // Synchronize read Gray pointer into write domain
    always_ff @(posedge wclk or negedge rst_n) begin
        if (!rst_n) begin
            rgray_sync1 <= '0;
            rgray_sync2 <= '0;
        end else begin
            rgray_sync1 <= rgray;
            rgray_sync2 <= rgray_sync1;
        end
    end

    // Synchronize write Gray pointer into read domain
    always_ff @(posedge rclk or negedge rst_n) begin
        if (!rst_n) begin
            wgray_sync1 <= '0;
            wgray_sync2 <= '0;
        end else begin
            wgray_sync1 <= wgray;
            wgray_sync2 <= wgray_sync1;
        end
    end

    // Write-domain occupancy estimate:
    // local write pointer minus synchronized read pointer.
    always_comb begin
        wr_occupancy = wbin - gray_to_bin(rgray_sync2);
    end

endmodule


module apb_async_fifo #(
    parameter int DATA_WIDTH = 8,
    parameter int FIFO_DEPTH = 16
)(
    // APB3 interface
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [7:0]  PADDR,
    input  logic [31:0] PWDATA,
    output logic [31:0] PRDATA,
    output logic        PREADY,
    output logic        PSLVERR,

    // Independent FIFO read clock
    input  logic        rclk
);

    localparam int ADDR_WIDTH = $clog2(FIFO_DEPTH);
    localparam int PTR_WIDTH  = ADDR_WIDTH + 1;

    localparam logic [7:0] ADDR_STATUS  = 8'h00;
    localparam logic [7:0] ADDR_DATA    = 8'h04;
    localparam logic [7:0] ADDR_CONTROL = 8'h08;
    localparam logic [7:0] ADDR_COUNT   = 8'h0C;

    logic fifo_enable;
    logic fifo_wr_en;
    logic fifo_rd_en;
    logic fifo_full, fifo_empty;

    logic [DATA_WIDTH-1:0] fifo_wr_data;
    logic [DATA_WIDTH-1:0] fifo_rd_data;
    logic [PTR_WIDTH-1:0]  occupancy_estimate;

    // APB read request/response toggle handshake
    logic read_req_toggle;
    (* ASYNC_REG = "TRUE" *) logic read_req_sync1, read_req_sync2;
    logic read_req_seen;

    logic read_ack_toggle;
    (* ASYNC_REG = "TRUE" *) logic read_ack_sync1, read_ack_sync2;
    logic read_ack_seen;

    logic read_pending;
    logic read_issued;
    logic read_response_valid;
    logic read_response_error;

    logic [DATA_WIDTH-1:0] read_data_hold;
    logic [DATA_WIDTH-1:0] read_data_reg;
    logic read_error_hold;

    typedef enum logic [1:0] {
        RD_IDLE,
        RD_WAIT_FIFO,
        RD_CAPTURE
    } read_state_t;

    read_state_t read_state;

    logic apb_access;
    logic apb_write;
    logic apb_data_write;
    logic apb_control_write;
    logic apb_data_read;

    assign apb_access = PSEL && PENABLE;
    assign apb_write = apb_access && PWRITE;

    assign apb_data_write =
        apb_write && (PADDR == ADDR_DATA);

    assign apb_control_write =
        apb_write && (PADDR == ADDR_CONTROL);

    assign apb_data_read =
        apb_access && !PWRITE && (PADDR == ADDR_DATA);

    assign fifo_wr_data = PWDATA[DATA_WIDTH-1:0];

    assign fifo_wr_en =
        apb_data_write && fifo_enable && !fifo_full;

    // APB wait-state response for DATA reads
    always_comb begin
        PREADY = 1'b1;
        if (apb_data_read)
            PREADY = read_response_valid;
    end

    // APB error response
    always_comb begin
        PSLVERR = 1'b0;

        if (apb_access) begin
            if (PWRITE) begin
                case (PADDR)
                    ADDR_DATA:
                        PSLVERR = fifo_full || !fifo_enable;
                    ADDR_CONTROL:
                        PSLVERR = 1'b0;
                    default:
                        PSLVERR = 1'b1;
                endcase
            end else begin
                case (PADDR)
                    ADDR_STATUS, ADDR_CONTROL, ADDR_COUNT:
                        PSLVERR = 1'b0;
                    ADDR_DATA:
                        PSLVERR =
                            read_response_valid && read_response_error;
                    default:
                        PSLVERR = 1'b1;
                endcase
            end
        end
    end

    // FIFO enable register
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn)
            fifo_enable <= 1'b1;
        else if (apb_control_write)
            fifo_enable <= PWDATA[0];
    end

    // APB read data mux
    always_comb begin
        PRDATA = 32'h00000000;

        if (apb_access && !PWRITE) begin
            case (PADDR)
                ADDR_STATUS: begin
                    PRDATA[0] = fifo_empty;
                    PRDATA[1] = fifo_full;
                    PRDATA[2] = fifo_enable;
                end

                ADDR_DATA: begin
                    if (read_response_valid)
                        PRDATA[DATA_WIDTH-1:0] = read_data_reg;
                end

                ADDR_CONTROL:
                    PRDATA[0] = fifo_enable;

                ADDR_COUNT:
                    PRDATA[PTR_WIDTH-1:0] = occupancy_estimate;

                default:
                    PRDATA = 32'h00000000;
            endcase
        end
    end

    // APB-domain request and response controller
    always_ff @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            read_req_toggle <= 1'b0;
            read_ack_sync1 <= 1'b0;
            read_ack_sync2 <= 1'b0;
            read_ack_seen <= 1'b0;
            read_pending <= 1'b0;
            read_issued <= 1'b0;
            read_response_valid <= 1'b0;
            read_response_error <= 1'b0;
            read_data_reg <= '0;
        end else begin
            read_ack_sync1 <= read_ack_toggle;
            read_ack_sync2 <= read_ack_sync1;

            if (!apb_data_read) begin
                read_issued <= 1'b0;
                read_response_valid <= 1'b0;
                read_pending <= 1'b0;
            end else begin
                if (!read_issued && !read_pending &&
                    !read_response_valid) begin
                    read_req_toggle <= ~read_req_toggle;
                    read_issued <= 1'b1;
                    read_pending <= 1'b1;
                end

                if (read_ack_sync2 != read_ack_seen) begin
                    read_ack_seen <= read_ack_sync2;
                    read_data_reg <= read_data_hold;
                    read_response_error <= read_error_hold;
                    read_pending <= 1'b0;
                    read_response_valid <= 1'b1;
                end
            end
        end
    end

    // Synchronize APB read request into FIFO read-clock domain
    always_ff @(posedge rclk or negedge PRESETn) begin
        if (!PRESETn) begin
            read_req_sync1 <= 1'b0;
            read_req_sync2 <= 1'b0;
        end else begin
            read_req_sync1 <= read_req_toggle;
            read_req_sync2 <= read_req_sync1;
        end
    end

    // FIFO read-domain controller
    always_ff @(posedge rclk or negedge PRESETn) begin
        if (!PRESETn) begin
            read_req_seen <= 1'b0;
            read_ack_toggle <= 1'b0;
            fifo_rd_en <= 1'b0;
            read_state <= RD_IDLE;
            read_data_hold <= '0;
            read_error_hold <= 1'b0;
        end else begin
            fifo_rd_en <= 1'b0;

            case (read_state)
                RD_IDLE: begin
                    if (read_req_sync2 != read_req_seen) begin
                        read_req_seen <= read_req_sync2;

                        if (fifo_empty) begin
                            read_data_hold <= '0;
                            read_error_hold <= 1'b1;
                            read_ack_toggle <= read_req_sync2;
                        end else begin
                            fifo_rd_en <= 1'b1;
                            read_state <= RD_WAIT_FIFO;
                        end
                    end
                end

                RD_WAIT_FIFO: begin
                    read_state <= RD_CAPTURE;
                end

                RD_CAPTURE: begin
                    read_data_hold <= fifo_rd_data;
                    read_error_hold <= 1'b0;
                    read_ack_toggle <= read_req_seen;
                    read_state <= RD_IDLE;
                end

                default: begin
                    read_state <= RD_IDLE;
                end
            endcase
        end
    end

    // Asynchronous FIFO instance
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) fifo_inst (
        .wclk(PCLK),
        .rclk(rclk),
        .rst_n(PRESETn),
        .wr_en(fifo_wr_en),
        .wr_data(fifo_wr_data),
        .full(fifo_full),
        .rd_en(fifo_rd_en),
        .rd_data(fifo_rd_data),
        .empty(fifo_empty),
        .wr_occupancy(occupancy_estimate)
    );

endmodule
