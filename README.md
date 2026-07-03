# FSM in Verilog

This repository has 2 Finite State Machines programmed in verilog.

1. Sequence Detector FSM.
   This FSM, takes in a randomized input stream of (singular) bits with the goal of detecting a pattern. It has the following port list

   ```verilog
   input clk,
   input rst,
   input in,
   output reg [CNTR_WIDTH-1:0] counter
   ```

   In my case this pattern is *1001110*. I first created a bubble diagrame of the state transitions, then I created the FSM.v file.
   The file includes all of the control logic for the FSM. The FSM's output is actually a counter which indicates how many times
   the given pattern was found. The counter is of with 2^8th, so once it's full I've made it stop. It does not wrap around.

   To verify my design I have used a custom implementation of a shift register, inside the test bench. A shift register
   is a series of standard D flip flops, which are connected one after the other created a chain of D flip flops.
   Starting with a reset value of 0, this means every clock cycle we taken in a bit, and shift it to the right/left depending on the type of shift register.
   In my design I used a right-to-left shift register. This means the first bit always enters as the least significant bit, and is move to the left on every clock pulse.

   Both the FSM and the Shift_register are forced to way 7 clock pulses after the reset signal has gone low, to start checking the data.
   This is in order to avoid mismatches caused by the shfit register.

   With some patterns, the shift register might find the pattern earlier then expect (because the registers inside have 0's from the reset signal).
   Having a counter that counts up until the shift_register is full of data ensures that everything is alright.

   The test bench includes a checker which monitors the FSM counter and shift register counter. If they are different it rains the `err_flag`.
   It also includes commented out lines, which were me testing if the FSM and shift registers can detect a stream which constantly provides the target pattern.

   All in all, a fairly simple design.
   
2. Camera Recorder FSM.
   This FSM is a little more complicated. It is designed to control a camera.

   The port list is the following:
   ```verilog
   input reg clk,
   input reg rst,
   input reg [2:0] command,
   output reg playback,
   output reg [1:0] scroll, // 00 – idle | 01 – Rewind | 11 – Fast Forward
   output reg [3:0] camera_state
   ```

   With the following states:
   ``` verilog
   IDLE = 3'b000,
   PLAY,
   STOP,
   FAST_FORWARD,
   REWIND,
   RECORD,
   PAUSE
   ```

  Compared to the previous FSM, here the states provide more information, since it is much more convenient than naming them STATE1... 2... and so on. 
  In the previous FSM, the states didn't correspond to anything. They just indicated if we are closer to reaching our pattern, so naming was irrelevant.
  
  It is important to note, that our only `IDLE, PLAY, FF, REWIND, RECORD`, are states, while `PAUSE` and `STOP` are just commands.
  Additionally, you may notice that the states and commands are 3 bit, which allows us to have 8 unique states, but we only have 7. 
  The assignment doesn't include another state/command, so there's one remaining bit.

  The FSM includes additional sequential logic for remembering if it has recorded footage and if it is paused. 
  The states `PLAY, REWIND, FF` are only available after we have been through `RECORD`, at least once after the reset signal.
  This is monitored through the `has_footage` sticky flag. 

  The FSM can also store it's previous state upon receiving `PAUSE` as a command. Since our `camera_state` output is 4 bits, we have 1 additional bit in reserver.
  We can use that bit to indicate if the current state is paused. Upon receiving the `PLAY` command we resume the state the FSM was in before we paused.

  STOP is a command used to interrupt whatever the FSM is doing, and force it into the IDLE state. You cannot transition from IDLE to PAUSE.

  To verify this design, I've created a switch statement in the test bench. 
  Based on the command we receive, we drive our expected scroll. and playback the same way we did in the test bench.
  However, since our FSM's output is delayed by two clocks we need to delay the test bench's combinational logic outputs 2 clocks as well.
  This is why we have a delay line.

  As mentioned previosly, not all operations are states. With that being the case, the test bench required that we cover the cases
  where the last command wasn't a "valid" (it wasn't a state). This what `last_valid_state` achieves. It also allows us to have expected outputs in the case the FSM is paused.

  Looking over the code, I certainly could've made it a lot cleaner, and simpler in both cases. I might do that in my free time, but I'd have to verify the designs work as expected.

  Anyways, hopefully this makes it clear what the designs aimed to achieve.
