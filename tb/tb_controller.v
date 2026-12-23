`timescale 1ns/1ps
// Self-checking testbench: reads CSV vectors, drives the DUT, compares outputs.
// Run options: +DATA=<input.csv> +OUT=<results.csv> +VCD=<wave.vcd>
module tb_controller;
    reg reset, enable, input_a, input_b;
    wire out;

    controller dut (.reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .out(out));

    reg [8*256-1:0] line, data_file, out_file, vcd_file;
    reg [8*16-1:0] field [0:5];
    integer len [0:5];
    integer fd, fo, n, i, k, col;
    integer total, passed, failed, rejected;
    reg [7:0] c;
    reg bad;

    // Split one line at commas; empty fields keep length 0.
    task split;
        begin
            col = 0;
            for (k = 0; k < 6; k = k + 1) begin field[k] = 0; len[k] = 0; end
            for (i = n - 1; i >= 0; i = i - 1) begin
                c = line[8*i +: 8];
                if (c == ",") col = col + 1;
                else if (c != 8'h0A && c != 8'h0D && col < 6) begin
                    field[col] = {field[col], c};
                    len[col] = len[col] + 1;
                end
            end
        end
    endtask

    initial begin
        if (!$value$plusargs("DATA=%s", data_file)) data_file = "data/practice-data.csv";
        if (!$value$plusargs("OUT=%s", out_file)) out_file = "results/practice-results.csv";
        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_controller);
        end

        fd = $fopen(data_file, "r");
        if (fd == 0) begin $display("ERROR: cannot open %0s", data_file); $fatal(1); end
        fo = $fopen(out_file, "w");
        $fdisplay(fo, "case_id,reset,enable,input_a,input_b,expected,observed,status");
        total = 0; passed = 0; failed = 0; rejected = 0;

        n = $fgets(line, fd); // header
        n = $fgets(line, fd);
        while (n > 0) begin
            split;
            total = total + 1;
            bad = (col != 5);
            for (k = 1; k < 6; k = k + 1)
                if (len[k] != 1 || (field[k][7:0] != "0" && field[k][7:0] != "1")) bad = 1;

            if (bad) begin
                rejected = rejected + 1;
                $display("%0s REJECTED: missing or non-binary field", field[0]);
                $fdisplay(fo, "%0s,%0s,%0s,%0s,%0s,%0s,,REJECTED",
                          field[0], field[1], field[2], field[3], field[4], field[5]);
            end else begin
                reset   = (field[1][7:0] == "1");
                enable  = (field[2][7:0] == "1");
                input_a = (field[3][7:0] == "1");
                input_b = (field[4][7:0] == "1");
                #10;
                if (out === (field[5][7:0] == "1")) begin
                    passed = passed + 1;
                    $display("%0s PASS expected=%0s observed=%b", field[0], field[5], out);
                    $fdisplay(fo, "%0s,%b,%b,%b,%b,%0s,%b,PASS",
                              field[0], reset, enable, input_a, input_b, field[5], out);
                end else begin
                    failed = failed + 1;
                    $display("%0s FAIL expected=%0s observed=%b", field[0], field[5], out);
                    $fdisplay(fo, "%0s,%b,%b,%b,%b,%0s,%b,FAIL",
                              field[0], reset, enable, input_a, input_b, field[5], out);
                end
            end
            n = $fgets(line, fd);
        end
        $fclose(fd); $fclose(fo);
        if (total == 0) $display("ERROR: no test vectors in input");
        $display("SUMMARY total=%0d pass=%0d fail=%0d rejected=%0d", total, passed, failed, rejected);
        $finish;
    end
endmodule
