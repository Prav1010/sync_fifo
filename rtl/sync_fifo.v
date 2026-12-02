// Synchronous FIFO. DEPTH = 2**ADDR_W
module sync_fifo #(
    parameter DATA_W = 8,
    parameter ADDR_W = 4
)(
    input                   clk,
    input                   rst_n,
    input                   wr_en,
    input                   rd_en,
    input      [DATA_W-1:0] din,
    output reg [DATA_W-1:0] dout,
    output                  full,
    output                  empty
);
    reg [DATA_W-1:0] mem [0:(1<<ADDR_W)-1];
    reg [ADDR_W:0]   wptr, rptr;   // extra MSB tells full from empty

    assign empty = (wptr == rptr);
    assign full  = (wptr[ADDR_W] != rptr[ADDR_W]) &&
                   (wptr[ADDR_W-1:0] == rptr[ADDR_W-1:0]);

    wire do_wr = wr_en && !full;
    wire do_rd = rd_en && !empty;

    always @(posedge clk)
        if (do_wr) mem[wptr[ADDR_W-1:0]] <= din;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wptr <= 0;
            rptr <= 0;
            dout <= 0;
        end else begin
            if (do_wr) wptr <= wptr + 1'b1;
            if (do_rd) begin
                dout <= mem[rptr[ADDR_W-1:0]];
                rptr <= rptr + 1'b1;
            end
        end
    end
endmodule
