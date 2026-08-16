module UpDownCounterTestbench;

reg Clock;
reg Reset;
reg UpDown;

wire [15:0] Count;

UpDownCounter uut(
    .Clock(Clock),
    .Reset(Reset),
    .UpDown(UpDown),
    .Count(Count)
);

always #5 Clock = ~Clock;

initial
begin
    Clock = 0;
    Reset = 1;
    UpDown = 1;

    #10 Reset = 0;

    #50 UpDown = 0;

    #50 UpDown = 1;

    #50 Reset = 1;

    #10 Reset = 0;

    #20 $finish;
end

endmodule