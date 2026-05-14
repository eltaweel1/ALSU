module alsu_tb();

parameter INPUT_PRIORITY_tb = 1; // A = 1 & B = 0
parameter FULL_ADDER_tb = 1;     // ON = 1 & OFF = 0

reg clk, rst_tb;
reg [2 : 0] A_tb, B_tb, opcode_tb;
reg cin_tb; //carry in bit only valid to be used if the parameter FULL_ADDER is "ON" 
reg serial_in_tb; //serial in bit used in shift only 
reg red_op_A_tb, red_op_B_tb;
reg bypass_A_tb, bypass_B_tb;
reg direction_tb;

wire [15 : 0] leds_tb;
wire [5 : 0] out_tb;

reg [5 : 0] out_expected;
reg [5 : 0] out_shiting;
reg [15 : 0] leds_expected;


alsu #(.INPUT_PRIORITY(INPUT_PRIORITY_tb) , .FULL_ADDER(FULL_ADDER_tb)) uut 
(
    clk, rst_tb, A_tb, B_tb, opcode_tb, cin_tb, serial_in_tb, 
    red_op_A_tb, red_op_B_tb, bypass_A_tb, bypass_B_tb, direction_tb, leds_tb, out_tb
);

initial begin 
    clk = 0;
    forever begin 
        #1 clk = ~clk;
    end 
end 

initial begin 
    A_tb = 0;
    B_tb = 0;
    opcode_tb = 0;
    cin_tb = 0; 
    serial_in_tb = 0;
    red_op_A_tb = 0; 
    red_op_B_tb = 0;
    bypass_A_tb = 0;
    bypass_B_tb = 0;
    direction_tb = 0;

    out_expected = 0;
    leds_expected = 0;
    out_shiting = 0;

// Verify Asynchronous rst Functionality
/*
    Drive rst to 1.
    Force remaining inputs to zero.
    Wait for the negative edge of the clock.
    Add a condition for output out and leds to enable self-checking.
*/
    rst_tb = 1;
    @(negedge clk);
    @(negedge clk); //two clock cycle becase i make the reset to be cleared in the second clock edge 
    out_expected = 0;
    leds_expected = 0;
    if(out_expected != out_tb) begin 
        $display("ERROR reset fail in out");
    end 
    else if (leds_expected != leds_tb) begin 
        $display("ERROR reset fail in leds");
    end 
    else begin 
        $display("reset pass");
    end 
    rst_tb = 0;

//2.2 Verify Bypass Functionality
/*
    Drive bypass_A and bypass_B to 1 and deactivate the rst.
    Randomize A, B, and opcode (opcode valid values only using $urandom_range) inside a for loop.
    Wait for two negative edges of the clock (since the design has 2 stages of registers).
    Self-check output out for correctness.
*/
    bypass_A_tb = 1;
    bypass_B_tb = 1; // both bypass = 1 , so the priority will work -> INPUT_PRIORITY = "A"
    repeat(10) begin 
        A_tb = $random;
        B_tb = $random;
        opcode_tb = $urandom_range(0 , 5);
        repeat(2) @(negedge clk);
        out_expected = A_tb; //because A has high priority than b 
        // this operation doesn't depend on opcode 
        if(out_expected != out_tb) begin 
            $display("ERROR in bypass");
        end 
        else begin
            $display("bypass pass");
        end 
    end

//2.3 Verify opcode 0 Functionality (ANDing)
/*
    Drive bypass_A, bypass_B, and opcode to 0.
    Randomize A, B, red_op_A and red_op_B inside a for loop.
    Wait for two negative edges of the clock.
    Self-check output out for correctness.
*/
    bypass_A_tb = 0;
    bypass_B_tb = 0;
    opcode_tb = 0; //anding 
    repeat(10) begin
        A_tb = $random;
        B_tb = $random;
        red_op_A_tb = $random;
        red_op_B_tb = $random;
        repeat(2) @(negedge clk);
            if (red_op_A_tb && red_op_B_tb) begin 
                if(INPUT_PRIORITY_tb) begin 
                    out_expected = &A_tb;
                end 
                else begin 
                    out_expected = &B_tb;
                end 
            end 
            else if(red_op_A_tb) begin 
                    out_expected = &A_tb;
            end 
            else if(red_op_B_tb) begin 
                    out_expected = &B_tb;
            end
            else begin
                out_expected = A_tb & B_tb; 
            end 

            if(out_expected != out_tb) begin 
                $display("ERROR in opcode 0 -> ANDING");
            end 
            else begin 
                $display("opcode 0 -> ANDING pass");
            end 
    end 

// 2.4 Verify opcode 1 Functionality (XORing)
/*
    Drive opcode to 1.
    Randomize A, B, red_op_A and red_op_B inside a for loop.
    Wait for two negative edges of the clock.
    Self-check output out for correctness.
*/
    bypass_A_tb = 0;
    bypass_B_tb = 0;
    opcode_tb = 1; //xoring 
    repeat(10) begin
        A_tb = $random;
        B_tb = $random;
        red_op_A_tb = $random;
        red_op_B_tb = $random;
        repeat(2) @(negedge clk);
        if (red_op_A_tb && red_op_B_tb) begin 
                if(INPUT_PRIORITY_tb) begin 
                    out_expected = ^A_tb;
                end 
                else begin 
                    out_expected = ^B_tb;
                end 
            end 
            else if(red_op_A_tb) begin 
                    out_expected = ^A_tb;
            end 
            else if(red_op_B_tb) begin 
                    out_expected = ^B_tb;
            end
            else begin
                out_expected = A_tb ^ B_tb; 
            end 

            if(out_expected != out_tb) begin 
                $display("ERROR in opcode 1 -> XORing");
            end 
            else begin 
                $display("opcode 1 -> XORing pass");
            end 
    end 
    
// 2.5 Verify opcode 2 Functionality (ADDition)
/*
    Drive opcode to 2 and drive red_op_A and red_op_B to 0.
    Randomize A, B, and cin inside a for loop.
    Wait for two negative edges of the clock.
    Self-check output out for correctness.
*/
    bypass_A_tb = 0;
    bypass_B_tb = 0;
    opcode_tb = 2; //addition 
    red_op_A_tb = 0;
    red_op_B_tb = 0;
    repeat(10) begin 
        A_tb = $random;
        B_tb = $random;
        cin_tb = $random;
        repeat(2) @(negedge clk);
        if(FULL_ADDER_tb) begin 
            out_expected = A_tb + B_tb + cin_tb;
        end 
        else begin 
            out_expected = A_tb + B_tb;
        end 
        if(out_expected != out_tb) begin 
            $display("ERROR in opcode 2 -> ADDition");
        end 
        else begin
            $display("opcode 2 -> ADDition pass");
        end 
    end 

// 2.6 Verify opcode 3 Functionality (MULtiplication)
/*
    Drive opcode to 3.
    Randomize A, B inside a for loop.
    Wait for two negative edges of the clock.
    Self-check output out for correctness.
*/
    bypass_A_tb = 0;
    bypass_B_tb = 0;
    opcode_tb = 3; //MULtiplication 
    red_op_A_tb = 0;
    red_op_B_tb = 0;
    repeat(10) begin
        A_tb = $random;
        B_tb = $random;
        repeat(2) @(negedge clk);
        out_expected = A_tb * B_tb;
        if(out_expected != out_tb) begin 
            $display("ERROR in opcode 3 -> MULtiplication");
        end 
        else begin 
            $display("opcode 3 -> MULtiplication pass");
        end 
    end 
// 2.7 Verify opcode 4 Functionality (shifting)
/*
    Drive opcode to 4.
    Randomize A, B, direction and serial_in inside a for loop.
    Wait for two negative edges of the clock.
    Check the waveform for shifting functionality
*/

    bypass_A_tb = 0;
    bypass_B_tb = 0;
    opcode_tb = 4; //shifting 
    red_op_A_tb = 0;
    red_op_B_tb = 0;
    out_shiting = out_tb;
    repeat(10) begin
        A_tb = $random;
        B_tb = $random;
        direction_tb = $random;
        serial_in_tb = $random;
        if(direction_tb) begin 
            out_expected = {out_shiting[4 : 0] , serial_in_tb};
        end 
        else begin 
            out_expected = {serial_in_tb, out_shiting[5 : 1]};
        end
        repeat(2) @(negedge clk);
        if(out_expected != out_tb) begin 
            $display("ERROR in opcode 4 -> shifting");
        end 
        else begin 
            $display("opcode 4 -> shifting pass");
        end 
        out_shiting = out_tb;
    end 

// 2.8 Verify opcode 5 Functionality (rotate)
/*
Drive opcode to 5.
Randomize A, B, direction and serial_in inside a for loop.
Wait for two negative edges of the clock.
Check the waveform for rotating functionality
*/
    bypass_A_tb = 0;
    bypass_B_tb = 0;
    opcode_tb = 5; //rotate 
    red_op_A_tb = 0;
    red_op_B_tb = 0;
    out_shiting = out_tb;
    repeat(10) begin
        A_tb = $random;
        B_tb = $random;
        direction_tb = $random;
        serial_in_tb = $random;
        if(direction_tb) begin 
            out_expected = {out_shiting[4 : 0] , out_shiting[5]};
        end 
        else begin 
            out_expected = {out_shiting[0], out_shiting[5 : 1]};
        end
        repeat(2) @(negedge clk);
        if(out_expected != out_tb) begin 
            $display("ERROR in opcode 5 -> rotate");
        end 
        else begin 
            $display("opcode 5 -> rotate pass");
        end 
        out_shiting = out_tb;
    end 
        

    
    $stop;

end 
endmodule 
