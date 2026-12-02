`timescale 1ns/1ps
module tb_sync_fifo;
    reg clk = 0, rst_n = 0, wr_en = 0, rd_en = 0;
    reg  [7:0] din = 0;
    wire [7:0] dout;
    wire full, empty;

    sync_fifo #(.DATA_W(8), .ADDR_W(4)) dut (
        .clk(clk), .rst_n(rst_n), .wr_en(wr_en), .rd_en(rd_en),
        .din(din), .dout(dout), .full(full), .empty(empty));

    always #5 clk = ~clk;

    reg [7:0] model [0:15];
    reg [7:0] expected;
    integer head = 0, tail = 0, count = 0, errors = 0, i;
    reg w_ok, r_ok;

    // Drive one clock cycle and compare against the reference model
    task cycle(input w, input r);
        begin
            @(negedge clk);
            wr_en = w; rd_en = r; din = $random;
            w_ok = w && (count < 16);
            r_ok = r && (count > 0);
            if (r_ok) begin expected = model[head]; head = (head + 1) % 16; end
            if (w_ok) begin model[tail] = din;      tail = (tail + 1) % 16; end
            count = count + w_ok - r_ok;
            @(posedge clk); #1;
            if (r_ok && dout !== expected) begin
                errors = errors + 1;
                $display("FAIL data: got %h, expected %h", dout, expected);
            end
            if (full !== (count == 16) || empty !== (count == 0)) begin
                errors = errors + 1;
                $display("FAIL flags: count=%0d full=%b empty=%b", count, full, empty);
            end
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;
        for (i = 0; i < 20; i = i + 1) cycle(1, 0);   // fill and overflow
        for (i = 0; i < 20; i = i + 1) cycle(0, 1);   // drain and underflow
        for (i = 0; i < 8;  i = i + 1) cycle(1, 0);
        for (i = 0; i < 40; i = i + 1) cycle(1, 1);   // simultaneous read/write
        for (i = 0; i < 1000; i = i + 1) cycle($random, $random);
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
