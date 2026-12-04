
module simple_dual_port_ram (
    input [3:0] wr_addr,
    input [3:0] rd_addr,
    input clk,
    input re,
    input we,
    input [7:0] data,
    output reg [7:0] rd_data
);

    reg [7:0] q [0:15];

    always @(posedge clk)
    begin
        if (re == 1'b1 && we == 1'b0)
        begin
            rd_data <= q[rd_addr];
        end

        else if (re == 1'b0 && we == 1'b1)
        begin
            q[wr_addr] <= data;
            rd_data <= rd_data;
        end

        else if (re == 1'b1 && we == 1'b1 && rd_addr != wr_addr)
        begin
            rd_data <= q[rd_addr];
            q[wr_addr] <= data;
        end

        else if (re == 1'b1 && we == 1'b1 && rd_addr == wr_addr)
        begin
            rd_data <= q[rd_addr];
            q[wr_addr] <= data;
        end

        else
        begin
            rd_data <= rd_data;
        end
    end

endmodule

