module UpDownCounter(
    input Clock,
    input Reset,
    input UpDown,
    output reg [15:0] Count
);

always @(posedge Clock)
begin
    if (Reset)
        Count <= 16'b0;
    else if (UpDown == 1'b1)
    begin
        if (Count == 16'hFFFF)
            Count <= 16'b0;
        else
            Count <= Count + 1'b1;
    end
    else
    begin
        if (Count == 16'b0)
            Count <= 16'hFFFF;
        else
            Count <= Count - 1'b1;
    end
end

endmodule