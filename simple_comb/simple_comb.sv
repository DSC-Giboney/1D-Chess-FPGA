module simple_comb(
    input logic clk, reset,
    input logic b1, b2, b3, b4, b5, b6, b7, b8,
    output logic[7:0] disp0, disp1, disp2, disp3, disp4, disp5, disp6, disp7
);
    localparam int SLOW_CLK_CYCLES = 1000000;
    localparam int CNT_WIDTH = (SLOW_CLK_CYCLES > 1) ? $clog2(SLOW_CLK_CYCLES) : 1;

    logic [2:0] s1, s2, s3, s4, s5, s6, s7, s8;
    logic [2:0] w1, w2, w3, w4, w5, w6, w7, w8;
    logic       e1, e2, e3, e4, e5, e6, e7, e8;
    logic       f1, f2, f3, f4, f5, f6, f7, f8;
    logic [2:0] d0, d1, d2, d3, d4, d5, d6, d7;
    //    +-a-+
    //    |   |
    //    f   b
    //    |   |
    //    +-g-+
    //    |   |
    //    e   c
    //    |   |
    //    +-d-+ h
    //
    function automatic logic [7:0] decode_disp(input logic [2:0] d);
        logic [7:0] seg;
        seg[0] = d[1];
        seg[1] = d[1];
        seg[2] = d[0];
        seg[3] = 1'b0;
        seg[4] = d[0];
        seg[5] = d[0];
        seg[6] = d[1];
        seg[7] = d[2];
        decode_disp = seg;
    endfunction

    always_comb begin
        disp0 = decode_disp(d0);
        disp1 = decode_disp(d1);
        disp2 = decode_disp(d2);
        disp3 = decode_disp(d3);
        disp4 = decode_disp(d4);
        disp5 = decode_disp(d5);
        disp6 = decode_disp(d6);
        disp7 = decode_disp(d7);
    end

    logic [CNT_WIDTH-1:0] clk_count;
    logic                 slow_clock;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            clk_count  <= '0;
            slow_clock <= 1'b0;
        end else if (clk_count == CNT_WIDTH'(SLOW_CLK_CYCLES - 1)) begin
            clk_count  <= '0;
            slow_clock <= ~slow_clock;
        end else begin
            clk_count  <= clk_count + 1'b1;
        end
    end

    control chesscontrol(
        .clock(clk),
        .reset(reset),
        .s1(s1), .s2(s2), .s3(s3), .s4(s4),
        .s5(s5), .s6(s6), .s7(s7), .s8(s8),
        .b1(b1), .b2(b2), .b3(b3), .b4(b4),
        .b5(b5), .b6(b6), .b7(b7), .b8(b8),
        .w1(w1), .w2(w2), .w3(w3), .w4(w4),
        .w5(w5), .w6(w6), .w7(w7), .w8(w8),
        .e1(e1), .e2(e2), .e3(e3), .e4(e4),
        .e5(e5), .e6(e6), .e7(e7), .e8(e8),
        .f1(f1), .f2(f2), .f3(f3), .f4(f4),
        .f5(f5), .f6(f6), .f7(f7), .f8(f8)
    );
    single_square #(3'b011) Display0(
        .write_signal(w1),
        .write_enable(e1),
        .flash_enable(f1),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s1),
        .display_signal(d0)
    );

    single_square #(3'b010) Display1(
        .write_signal(w2),
        .write_enable(e2),
        .flash_enable(f2),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s2),
        .display_signal(d1)
    );

    single_square #(3'b001) Display2(
        .write_signal(w3),
        .write_enable(e3),
        .flash_enable(f3),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s3),
        .display_signal(d2)
    );

    single_square #(3'b000) Display3(
        .write_signal(w4),
        .write_enable(e4),
        .flash_enable(f4),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s4),
        .display_signal(d3)
    );

    single_square #(3'b000) Display4(
        .write_signal(w5),
        .write_enable(e5),
        .flash_enable(f5),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s5),
        .display_signal(d4)
    );

    single_square #(3'b101) Display5(
        .write_signal(w6),
        .write_enable(e6),
        .flash_enable(f6),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s6),
        .display_signal(d5)
    );

    single_square #(3'b110) Display6(
        .write_signal(w7),
        .write_enable(e7),
        .flash_enable(f7),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s7),
        .display_signal(d6)
    );

    single_square #(3'b111) Display7(
        .write_signal(w8),
        .write_enable(e8),
        .flash_enable(f8),
        .clock(clk),
        .reset(reset),
        .slow_clock(slow_clock),
        .read_signal(s8),
        .display_signal(d7)
    );

endmodule

module single_square #(parameter piece_value = 3'b000)(
    input  logic[2:0] write_signal,
    input  logic write_enable,
    input  logic flash_enable,
    input  logic clock, reset, slow_clock,
    output logic[2:0] read_signal,
    output logic[2:0] display_signal
);
    flopre #(3, piece_value) current_state(
        .clk(clock),
        .reset(reset),
        .enable(write_enable),
        .d(write_signal),
        .q(read_signal)
        );
    always_comb begin
        if (flash_enable && slow_clock) begin
            display_signal = 3'b000;
        end else begin
            display_signal = read_signal;
        end
    end
endmodule

module control(
    input  logic      clock, reset,
    input  logic[2:0] s1, s2, s3, s4, s5, s6, s7, s8, // Signal bits coming from squares 1-8
    input  logic      b1, b2, b3, b4, b5, b6, b7, b8, // Buttons 1-8 on the display
    output logic[2:0] w1, w2, w3, w4, w5, w6, w7, w8, // Write signals 1-8 going to squares 1-8
    output logic      e1, e2, e3, e4, e5, e6, e7, e8, // Write Enable signals for squares 1-8
    output logic      f1, f2, f3, f4, f5, f6, f7, f8  // Flash Signals for squares 1-8
);
logic search_mode;
logic[2:0] current_piece, next_piece, last_piece_location;

always_ff @(posedge clock or posedge reset) begin
    if (reset) begin
        search_mode <= 0;
        current_piece <= 3'b000;
        next_piece <= 3'b000;
        last_piece_location <= 3'b000;
        w1 <= 0; w2 <= 0; w3 <= 0; w4 <= 0; w5 <= 0; w6 <= 0; w7 <= 0; w8 <= 0;
        e1 <= 0; e2 <= 0; e3 <= 0; e4 <= 0; e5 <= 0; e6 <= 0; e7 <= 0; e8 <= 0;
    end else begin
        e1 <= 0; e2 <= 0; e3 <= 0; e4 <= 0; e5 <= 0; e6 <= 0; e7 <= 0; e8 <= 0;
        w1 <= 0; w2 <= 0; w3 <= 0; w4 <= 0; w5 <= 0; w6 <= 0; w7 <= 0; w8 <= 0;

        if (~search_mode) begin // If not in search mode, check if any buttons are pressed
            if (b1 && s1 != 0 && s1 != 3'b100 && s1 != current_piece) begin
                search_mode <= 1;
                current_piece <= s1;
                next_piece <= s1;
                last_piece_location <= 0;
            end else if(b2 && s2 != 0 && s2 != 3'b100 && s2 != current_piece) begin
                search_mode <= 1;
                current_piece <= s2;
                next_piece <= s2;
                last_piece_location <= 1;
            end else if(b3 && s3 != 0 && s3 != 3'b100 && s3 != current_piece) begin
                search_mode <= 1;
                current_piece <= s3;
                next_piece <= s3;
                last_piece_location <= 2;
            end else if(b4 && s4 != 0 && s4 != 3'b100 && s4 != current_piece) begin
                search_mode <= 1;
                current_piece <= s4;
                next_piece <= s4;
                last_piece_location <= 3;
            end else if(b5 && s5 != 0 && s5 != 3'b100 && s5 != current_piece) begin
                search_mode <= 1;
                current_piece <= s5;
                next_piece <= s5;
                last_piece_location <= 4;
            end else if(b6 && s6 != 0 && s6 != 3'b100 && s6 != current_piece) begin
                search_mode <= 1;
                current_piece <= s6;
                next_piece <= s6;
                last_piece_location <= 5;
            end else if(b7 && s7 != 0 && s7 != 3'b100 && s7 != current_piece) begin
                search_mode <= 1;
                current_piece <= s7;
                next_piece <= s7;
                last_piece_location <= 6;
            end else if(b8 && s8 != 0 && s8 != 3'b100 && s8 != current_piece) begin
                search_mode <= 1;
                current_piece <= s8;
                next_piece <= s8;
                last_piece_location <= 7;
            end
        end else begin // In search mode: move piece to flashing square if the button is pressed and clear the prior square
            if (b1 && f1) begin
                search_mode <= 0;
                w1 <= next_piece; e1 <= 1;
                if (last_piece_location != 0) begin
                    case (last_piece_location)
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b2 && f2) begin
                search_mode <= 0;
                w2 <= next_piece; e2 <= 1;
                if (last_piece_location != 1) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b3 && f3) begin
                search_mode <= 0;
                w3 <= next_piece; e3 <= 1;
                if (last_piece_location != 2) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b4 && f4) begin
                search_mode <= 0;
                w4 <= next_piece; e4 <= 1;
                if (last_piece_location != 3) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b5 && f5) begin
                search_mode <= 0;
                w5 <= next_piece; e5 <= 1;
                if (last_piece_location != 4) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b6 && f6) begin
                search_mode <= 0;
                w6 <= next_piece; e6 <= 1;
                if (last_piece_location != 5) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b7 && f7) begin
                search_mode <= 0;
                w7 <= next_piece; e7 <= 1;
                if (last_piece_location != 6) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        7: begin w8 <= 3'b000; e8 <= 1; end
                    endcase
                end
            end else if(b8 && f8) begin
                search_mode <= 0;
                w8 <= next_piece; e8 <= 1;
                if (last_piece_location != 7) begin
                    case (last_piece_location)
                        0: begin w1 <= 3'b000; e1 <= 1; end
                        1: begin w2 <= 3'b000; e2 <= 1; end
                        2: begin w3 <= 3'b000; e3 <= 1; end
                        3: begin w4 <= 3'b000; e4 <= 1; end
                        4: begin w5 <= 3'b000; e5 <= 1; end
                        5: begin w6 <= 3'b000; e6 <= 1; end
                        6: begin w7 <= 3'b000; e7 <= 1; end
                    endcase
                end
            end
        end
    end
end

logic [2:0] sq [0:7];
logic       flash_next [0:7];
logic       is_white_piece, is_black_piece; // Whose piece is being moved
logic       blocked; //use instead of break in order to allow it to be simulated properly
int         pos, i;

always_comb begin
    sq[0] = s1; sq[1] = s2; sq[2] = s3; sq[3] = s4;
    sq[4] = s5; sq[5] = s6; sq[6] = s7; sq[7] = s8;

    for (i = 0; i < 8; i++) begin
        flash_next[i] = 1'b0;
    end

    pos = 0;
    is_white_piece = 1'b0;
    is_black_piece = 1'b0;
    blocked = 0;

    if (search_mode) begin
    pos = int'(last_piece_location);
    is_white_piece = (next_piece == 3'b001) || (next_piece == 3'b010) || (next_piece == 3'b011);
    is_black_piece = (next_piece == 3'b101) || (next_piece == 3'b110) || (next_piece == 3'b111);
    case (next_piece)
        3'b001, 3'b101: begin // White Rook, Black Rook
                blocked = 1'b0; // Scan left
                for (i = 1; i < 8; i++) begin
                    if (!blocked && (pos - i >= 0)) begin
                        if (sq[pos - i] == 3'b000 || sq[pos - i] == 3'b100) begin
                            flash_next[pos - i] = 1'b1;
                        end else begin
                            if ((is_white_piece && (sq[pos - i] >= 3'b101)) ||
                                (is_black_piece && (sq[pos - i] >= 3'b001 && sq[pos - i] <= 3'b011))) begin
                                flash_next[pos - i] = 1'b1;
                            end
                            blocked = 1'b1;
                        end
                    end
                end
                // Scan right
                blocked = 1'b0;
                for (i = 1; i < 8; i++) begin
                    if (!blocked && (pos + i < 8)) begin
                        if (sq[pos + i] == 3'b000 || sq[pos + i] == 3'b100) begin
                            flash_next[pos + i] = 1'b1;
                        end else begin
                            if ((is_white_piece && (sq[pos + i] >= 3'b101)) ||
                                (is_black_piece && (sq[pos + i] >= 3'b001 && sq[pos + i] <= 3'b011))) begin
                                flash_next[pos + i] = 1'b1;
                            end
                            blocked = 1'b1;
                        end
                    end
                end
            end

        3'b010, 3'b110: begin // White Knight, Black Knight (2 squares, jumps)
            if (pos - 2 >= 0) begin
                if ((sq[pos - 2] == 3'b000 || sq[pos - 2] == 3'b100) ||
                    (is_white_piece && sq[pos - 2] >= 3'b101) ||
                    (is_black_piece && sq[pos - 2] >= 3'b001 && sq[pos - 2] <= 3'b011)) begin
                    flash_next[pos - 2] = 1'b1;
                end
            end
            if (pos + 2 < 8) begin
                if ((sq[pos + 2] == 3'b000 || sq[pos + 2] == 3'b100) ||
                    (is_white_piece && sq[pos + 2] >= 3'b101) ||
                    (is_black_piece && sq[pos + 2] >= 3'b001 && sq[pos + 2] <= 3'b011)) begin
                    flash_next[pos + 2] = 1'b1;
                end
            end
        end

        3'b011, 3'b111: begin // White King, Black King (1 square)
            if (pos - 1 >= 0) begin
                if ((sq[pos - 1] == 3'b000 || sq[pos - 1] == 3'b100) ||
                    (is_white_piece && sq[pos - 1] >= 3'b101) ||
                    (is_black_piece && sq[pos - 1] >= 3'b001 && sq[pos - 1] <= 3'b011)) begin
                    flash_next[pos - 1] = 1'b1;
                end
            end
            if (pos + 1 < 8) begin
                if ((sq[pos + 1] == 3'b000 || sq[pos + 1] == 3'b100) ||
                    (is_white_piece && sq[pos + 1] >= 3'b101) ||
                    (is_black_piece && sq[pos + 1] >= 3'b001 && sq[pos + 1] <= 3'b011)) begin
                    flash_next[pos + 1] = 1'b1;
                end
            end
        end

        default: begin // 3'b000, 3'b100 (empty)
            // Shouldn't happen (hopefully)
        end
    endcase
    end

    f1 = flash_next[0]; f2 = flash_next[1]; f3 = flash_next[2]; f4 = flash_next[3];
    f5 = flash_next[4]; f6 = flash_next[5]; f7 = flash_next[6]; f8 = flash_next[7];
end

endmodule

module flopre #(parameter WIDTH = 8, parameter PIECEVALUE = 3'b000)
    (input  logic             clk, reset,
    input logic              enable,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q);
always_ff @(negedge clk, posedge reset)
    if (reset)       q <= PIECEVALUE;
    else if(enable)  q <= d;
endmodule
