`timescale 1ns/1ps
`default_nettype none

// ========================================================
// CRYSTALS-Kyber - Self-Checking Testbench
// Tests all 3 operations: Key Generation, Encryption, Decryption
// ========================================================

module tb_kyber_full;
    reg        clk;
    reg        rst_n;
    reg        start;
    reg [1:0]  mode;
    reg [255:0] seed;
    reg [255:0] plaintext;
    reg [1023:0] ciphertext_in;
    
    wire       done;
    wire [1023:0] pk;
    wire [2047:0] sk;
    wire [1023:0] ciphertext_out;
    wire [255:0] plaintext_out;
    
    // Instantiate DUT
    kyber_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .mode(mode),
        .seed(seed),
        .plaintext(plaintext),
        .ciphertext_in(ciphertext_in),
        .done(done),
        .pk(pk),
        .sk(sk),
        .ciphertext_out(ciphertext_out),
        .plaintext_out(plaintext_out)
    );
    
    // Clock generation: 100 MHz (period = 10 ns)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    // Test stimulus
    initial begin
        // Initialize signals
        rst_n = 1'b0;
        start = 1'b0;
        mode = 2'b00;
        seed = 256'hDEADBEEFCAFEBABE123456789ABCDEF;
        plaintext = 256'h0123456789ABCDEF;
        ciphertext_in = 1024'h0;
        
        // Release reset
        #10 rst_n = 1'b1;
        #10;
        
        // ========================================
        // TEST 1: Key Generation
        // ========================================
        $display("=================================================");
        $display("TEST 1: Key Generation");
        $display("=================================================");
        
        mode = 2'b00;  // Key generation mode
        start = 1'b1;
        #10 start = 1'b0;
        
        // Wait for operation to complete
        wait (done == 1'b1);
        $display("✓ Key Generation Complete");
        $display("  PK (first 64 bits): %h", pk[63:0]);
        $display("  SK (first 64 bits): %h", sk[63:0]);
        
        #10;
        
        // ========================================
        // TEST 2: Encryption
        // ========================================
        $display("");
        $display("=================================================");
        $display("TEST 2: Encryption");
        $display("=================================================");
        $display("  Plaintext: %h", plaintext);
        
        mode = 2'b01;  // Encryption mode
        start = 1'b1;
        #10 start = 1'b0;
        
        wait (done == 1'b1);
        $display("✓ Encryption Complete");
        $display("  Ciphertext (first 64 bits): %h", ciphertext_out[63:0]);
        
        #10;
        
        // ========================================
        // TEST 3: Decryption
        // ========================================
        $display("");
        $display("=================================================");
        $display("TEST 3: Decryption");
        $display("=================================================");
        
        mode = 2'b10;  // Decryption mode
        ciphertext_in = ciphertext_out;  // Use ciphertext from encryption
        start = 1'b1;
        #10 start = 1'b0;
        
        wait (done == 1'b1);
        $display("✓ Decryption Complete");
        $display("  Recovered Plaintext: %h", plaintext_out);
        
        // ========================================
        // VERIFICATION
        // ========================================
        $display("");
        $display("=================================================");
        $display("VERIFICATION RESULTS");
        $display("=================================================");
        
        if (plaintext_out == plaintext) begin
            $display("✓✓✓ SUCCESS: Plaintext matches!");
            $display("    Expected: %h", plaintext);
            $display("    Got:      %h", plaintext_out);
            $display("✓ ENCRYPTION/DECRYPTION PASSED");
        end else begin
            $display("✗✗✗ FAILURE: Plaintext mismatch!");
            $display("    Expected: %h", plaintext);
            $display("    Got:      %h", plaintext_out);
            $display("✗ ENCRYPTION/DECRYPTION FAILED");
        end
        
        $display("=================================================");
        
        #100 $finish;
    end
    
    // Optional: Waveform dumping
    // initial begin
    //     $dumpfile("kyber_sim.vcd");
    //     $dumpvars(0, tb_kyber_full);
    // end
    
endmodule
