# UP_DOWN COUNTER USING VERILOG

PROJECT_IDEA

The idea of this project is to design a 16-bit Up/Down Counter using Verilog HDL. The counter can operate in two modes: up-counting and down-counting, depending on the UpDown control input. It has a 16-bit Count output, allowing it to count from 0 to 65535. A reset input is provided to initialize the counter to zero. 

WORKING_PRINCOPLE 

The overall operation is simply:

Reset → Count Up → Count Down → Count Up → Reset → Stop.

             The counter operates on every positive edge of the clock. When Reset is high, the counter is immediately set to 0000. When reset is inactive, the UpDown input determines the direction of counting. 

When UpDown = 1, the counter works in up-counting mode. The count increases by one on every positive clock edge. When the counter reaches its maximum value FFFF (65535), the next count rolls over to 0000. 

When UpDown = 0, the counter works in down-counting mode. The count decreases by one on every positive clock edge. When the counter reaches 0000, the next count rolls over to FFFF. 

The testbench generates the clock with a 10 ns period and initially sets Reset = 1 and UpDown = 1, so the counter starts from zero and counts upward. After 50 ns, UpDown is changed to 0, causing the counter to count downward. After another 50 ns, UpDown is changed back to 1, making the counter count upward again. The reset is then applied once more to verify that the counter returns to zero. 

