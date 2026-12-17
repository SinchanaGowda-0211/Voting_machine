
`timescale 1ns/1ps

module tb_voting_machine;

    reg clk;
    reg reset;
    reg vote_A, vote_B, vote_C, vote_D;

    wire [3:0] count_A;
    wire [3:0] count_B;
    wire [3:0] count_C;
    wire [3:0] count_D;
    wire vote_done;

    voting_machine uut (
        .clk(clk),
        .reset(reset),
        .vote_A(vote_A),
        .vote_B(vote_B),
        .vote_C(vote_C),
        .vote_D(vote_D),
        .count_A(count_A),
        .count_B(count_B),
        .count_C(count_C),
        .count_D(count_D),
        .vote_done(vote_done)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Task to cast one vote
    task cast_vote;
        input [1:0] candidate;
        begin
            @(negedge clk);

            case(candidate)
                2'b00: vote_A = 1;
                2'b01: vote_B = 1;
                2'b10: vote_C = 1;
                2'b11: vote_D = 1;
            endcase

            @(negedge clk);

            vote_A = 0;
            vote_B = 0;
            vote_C = 0;
            vote_D = 0;

            @(negedge clk);
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;

        vote_A = 0;
        vote_B = 0;
        vote_C = 0;
        vote_D = 0;

        #12;
        reset = 0;

        // Cast votes
        cast_vote(2'b00);
        cast_vote(2'b00);

        cast_vote(2'b01);

        cast_vote(2'b10);
        cast_vote(2'b10);
        cast_vote(2'b10);

        cast_vote(2'b11);

        // Display results
        #10;

        $display("--------------------------------");
        $display("       VOTING MACHINE RESULTS   ");
        $display("--------------------------------");

        $display("Candidate A: %0d votes", count_A);
        $display("Candidate B: %0d votes", count_B);
        $display("Candidate C: %0d votes", count_C);
        $display("Candidate D: %0d votes", count_D);

        // Check expected results
        if (count_A == 2 &&
            count_B == 1 &&
            count_C == 3 &&
            count_D == 1)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        // Reset test
        reset = 1;
        #10;

        if (count_A == 0 &&
            count_B == 0 &&
            count_C == 0 &&
            count_D == 0)
            $display("RESET TEST PASSED");
        else
            $display("RESET TEST FAILED");

        $display("--------------------------------");

        $finish;
    end

endmodule
