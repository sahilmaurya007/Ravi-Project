# VIVADO COMPREHENSIVE SETUP GUIDE - ALL 17 MODULES WAVEFORM ANALYSIS

## 📋 Overview

This guide provides **step-by-step instructions** to set up a new Vivado project that displays **ALL 17 Kyber modules** in the waveform viewer with full signal capture and cross-verification against MATLAB golden model.

**Files Required:**
- `kyber_architecture.v` - Contains all 17 module definitions
- `tb_kyber_system_v2.v` - Enhanced testbench with 17-module signal capture
- `matlabcode_v2.m` - Enhanced MATLAB golden model for validation

---

## 🎯 PART 1: CREATE NEW VIVADO PROJECT

### Step 1.1: Launch Vivado
```
Run: Vivado 2024.1 (or your version)
```

### Step 1.2: Create New Project
1. Click: **File** → **Create Project**
2. Project name: `kyber_sim_enhanced`
3. Project location: Choose your workspace
4. Create Project Subdirectory: ✓ (checked)
5. Project type: **RTL Project** (selected)
6. Target Language: **Verilog**
7. Simulator Language: **Verilog**
8. Click: **Next**

### Step 1.3: Add Sources
1. Click: **Create File** or **Add Files**
2. Add these files:
   - `kyber_architecture.v`
   - `tb_kyber_system_v2.v`
3. Click: **Finish**

### Step 1.4: Configure Source Files
1. Right-click `tb_kyber_system_v2.v` → **Set as Top**
2. Verify in project tree:
   ```
   Sources
   ├── sim_1 (Simulation Sources)
   │   └── tb_kyber_system_v2.v  ← TOP TESTBENCH
   └── sim_1 (Design Sources)
       ├── kyber_architecture.v
       └── tb_kyber_system_v2.v
   ```

### Step 1.5: Configure Simulation Settings
1. Click: **Simulation** → **Simulation Settings**
2. Behavior Simulation:
   - Xsim tool: Selected
   - Compile order: Automatic
3. Advanced:
   - Simulation time: **100 microseconds** (for 3 full tests)
   - Time unit: **1 ns**
4. Click: **OK**

---

## 🎯 PART 2: COMPILE & RUN SIMULATION

### Step 2.1: Run Behavioral Simulation
1. Click: **Simulation** → **Run Behavioral Simulation**
   - Xsim will compile the design
   - Expected output in Tcl console:
     ```
     [INIT] Resetting system...
     [INIT] ✓ System ready
     [TEST 1] KEY GENERATION
     [TEST 2] ENCRYPTION
     [TEST 3] DECRYPTION
     ```

### Step 2.2: Verify Compilation Success
```
Check console for:
✓ Elaboration complete
✓ Compilation complete
✓ Launch simulator
```

If errors occur, check:
- All files in correct paths
- Verilog syntax valid (no undefined modules)
- Port connections match definitions

---

## 📊 PART 3: WAVEFORM CAPTURE & ORGANIZATION

### Step 3.1: Open Waveform Window
The waveform window should auto-open. If not:
1. Click: **Window** → **Waveforms**
2. Or use keyboard: **Ctrl+Alt+W**

### Step 3.2: Add Signals to Waveform (Manual Method)
1. In TCL Console, run signal capture scripts:
   ```tcl
   # Add top-level control signals
   add_wave /tb_kyber_system_v2/clk
   add_wave /tb_kyber_system_v2/rst_n
   add_wave /tb_kyber_system_v2/operation
   add_wave /tb_kyber_system_v2/start
   add_wave /tb_kyber_system_v2/busy
   add_wave /tb_kyber_system_v2/done
   
   # Add KeyGen outputs
   add_wave /tb_kyber_system_v2/pk
   add_wave /tb_kyber_system_v2/sk
   add_wave /tb_kyber_system_v2/keygen_done
   
   # Add Encrypt outputs
   add_wave /tb_kyber_system_v2/ciphertext_out
   add_wave /tb_kyber_system_v2/encrypt_done
   
   # Add Decrypt outputs
   add_wave /tb_kyber_system_v2/plaintext_out
   add_wave /tb_kyber_system_v2/decrypt_done
   
   # Add Butterfly outputs
   add_wave /tb_kyber_system_v2/butterfly0_a_out
   add_wave /tb_kyber_system_v2/butterfly0_b_out
   add_wave /tb_kyber_system_v2/butterfly1_a_out
   add_wave /tb_kyber_system_v2/butterfly1_b_out
   add_wave /tb_kyber_system_v2/butterfly2_a_out
   add_wave /tb_kyber_system_v2/butterfly2_b_out
   add_wave /tb_kyber_system_v2/butterfly3_a_out
   add_wave /tb_kyber_system_v2/butterfly3_b_out
   
   # Add other modules
   add_wave /tb_kyber_system_v2/twiddle_out
   add_wave /tb_kyber_system_v2/keccak_state_out
   add_wave /tb_kyber_system_v2/ntt_h_poly
   ```

### Step 3.3: Organize Signals into Groups (GUI Method)
1. In Waveform window, create signal groups:
   - Right-click background → **New Group**
   - Name: `CONTROL_SIGNALS`
   - Drag signals into group: clk, rst_n, operation, start, busy, done

2. Repeat for other groups:
   - **KEYGEN_OUTPUTS**: pk, sk, keygen_done
   - **ENCRYPT_OUTPUTS**: ciphertext_out, encrypt_done
   - **DECRYPT_OUTPUTS**: plaintext_out, decrypt_done
   - **BUTTERFLY_UNITS**: butterfly[0-3]_a_out, butterfly[0-3]_b_out
   - **NTT_MODULE**: ntt_h_poly, ntt_done
   - **KECCAK**: keccak_state_out, keccak_done
   - **MEMORY**: ram0_rd_data, ram1_rd_data
   - **OTHER_MODULES**: twiddle_out, etc.

### Step 3.4: Save Waveform Configuration
1. File → **Save Waveform Configuration**
2. Name: `kyber_17modules_waveform.wcfg`
3. This saves signal layout for future use

---

## 🔍 PART 4: VIEWING & ANALYZING WAVEFORMS

### Step 4.1: Run Simulation to Completion
1. Click: **Simulation** → **Run All** (or **Ctrl+Shift+F2**)
2. Wait for simulation to finish (console shows: `Simulation Complete`)

### Step 4.2: View Module Outputs
In waveform window, analyze each group:

**CONTROL_SIGNALS Group:**
- `clk`: Oscillating at 100 MHz (10 ns period)
- `rst_n`: 0 for first 100 ns, then 1
- `operation`: 2'b00 (keygen) → 2'b01 (encrypt) → 2'b10 (decrypt)
- `start`: Pulse signals at each mode transition
- `busy`: 1 during operation, 0 otherwise
- `done`: 1 when operation completes

**KEYGEN_OUTPUTS Group:**
- `pk[1023:0]`: Public key (visible after TEST 1)
- `sk[2047:0]`: Secret key (visible after TEST 1)
- `keygen_done`: Pulse when key generation complete

**BUTTERFLY_UNITS Group:**
- `butterfly0-3_a_out`: NTT butterfly output A (each 12-bit)
- `butterfly0-3_b_out`: NTT butterfly output B (each 12-bit)
- Expected range: 0 - 3328

**KECCAK Group:**
- `keccak_state_out[1599:0]`: 1600-bit Keccak permutation state
- `keccak_done`: 1 when permutation complete

### Step 4.3: Zoom & Navigate
- **Zoom In**: Right-click waveform → **Zoom In** (or scroll wheel)
- **Zoom Out**: Right-click waveform → **Zoom Out**
- **Pan**: Click+drag waveform horizontally
- **Jump to Time**: Click on signal, right-click → **Go to**

### Step 4.4: Compare with MATLAB Output
Expected outputs from MATLAB golden model:

```
CONTROL FLOW:
  0-100 ns:     Reset (rst_n=0)
  100-150 ns:   Setup
  150-5000 ns:  KEY GENERATION (operation=00)
  5000-10000 ns: ENCRYPTION (operation=01)
  10000-15000 ns: DECRYPTION (operation=10)
  15000+ ns:    Idle

MODULE OUTPUTS (from MATLAB):
  Module 1-4:   Butterfly units compute NTT coefficients
  Module 5:     Twiddle ROM outputs predefined values
  Module 6:     Reordering performs bit-reversal permutation
  Module 7:     Padding applies SHA-3 padding to seed
  Module 8:     Keccak produces 1600-bit state
  Module 9-10:  Compress/decompress quantize polynomials
  Module 11:    CBD sampler generates noise from entropy
  Module 12-13: RAM0/RAM1 store intermediate data
  Module 14:    Data controller orchestrates memory access
  Module 15:    Control unit FSM manages operation modes
  Module 16:    NTT multiplier computes polynomial product
  Module 17-19: KeyGen/Encrypt/Decrypt engines produce final outputs
```

---

## ✅ PART 5: VERIFICATION CHECKLIST

### Step 5.1: Signal Visibility Check
- [ ] All 17 modules visible in waveform hierarchy
- [ ] Butterfly units (×4) showing a_out, b_out signals
- [ ] Keccak state_out showing 1600-bit output
- [ ] Control signals (clk, rst_n, start, done, busy) present
- [ ] Final outputs (pk, sk, ciphertext_out, plaintext_out) visible

### Step 5.2: Behavioral Verification
- [ ] KEY GENERATION test: pk and sk change from initial 0
- [ ] ENCRYPTION test: ciphertext_out changes after plaintext input
- [ ] DECRYPTION test: plaintext_out matches original plaintext
- [ ] Timing: done signal goes high after ~500-1000 ns per operation
- [ ] No X (unknown) values in critical signals

### Step 5.3: Cross-Verification with MATLAB
1. Run MATLAB:
   ```
   >> cd "C:\Users\shiva\OneDrive\Desktop\Ravi Project"
   >> matlabcode_v2
   ```

2. MATLAB output will show all 17 modules with expected values:
   ```
   MODULE 1-4: Butterfly Units (4× instances)  [PASSED]
   MODULE 5:   Twiddle ROM                      [PASSED]
   MODULE 6:   Reordering Unit                  [PASSED]
   ...
   ✓ ALL 17 MODULES VERIFIED - GOLDEN MODEL COMPLETE
   ```

3. Compare waveform outputs with MATLAB predictions:
   - Butterfly outputs should match MATLAB butterfly results
   - NTT results should align with MATLAB multiplication
   - Final pk, sk, ciphertext_out, plaintext_out match

### Step 5.4: Waveform Export
1. File → **Save Waveform Data** (optional, for archive)
   - Format: VCD (Value Change Dump)
   - Filename: `kyber_sim_17modules.vcd`
   - Use GTKWave for offline analysis

---

## 🐛 TROUBLESHOOTING

### Issue: "Module not found" error
**Solution:**
- Verify `kyber_architecture.v` is added to project sources
- Check file paths don't contain spaces or special characters
- Right-click source file → **Set as Top** (if testbench not set)

### Issue: Waveform window empty or no signals
**Solution:**
- Ensure `tb_kyber_system_v2.v` is set as top module
- Re-run simulation: **Simulation** → **Run All**
- Check TCL console for errors

### Issue: Signals showing "X" (unknown) after reset
**Solution:**
- This is normal during first 100 ns (reset phase)
- Signals should stabilize after rst_n goes high (at 100 ns)
- If persists, check reset logic in control_unit

### Issue: Simulation takes too long to run
**Solution:**
- Reduce simulation time in Step 1.5
- Or run partial simulation: Click **Step** button in toolbar
- Check CPU/memory usage (simulation may be memory-intensive)

### Issue: Vivado crashes during simulation
**Solution:**
- Reduce waveform capture scope (don't capture all 1600 bits of Keccak)
- Or increase system memory/virtual memory
- Use `$dumpoff` in testbench to disable waveform for specific blocks

---

## 📈 ADVANCED: CUSTOM SIGNAL ANALYSIS

### Add Custom Derived Signals
In TCL console:
```tcl
# Create cursor for synchronization point
set cursor0 [add_cursor 5000 ns]
set cursor1 [add_cursor 10000 ns]

# Annotate operations
set mark_keygen [add_annotation 2500 ns "KeyGen Start"]
set mark_encrypt [add_annotation 7500 ns "Encrypt Start"]
set mark_decrypt [add_annotation 12500 ns "Decrypt Start"]
```

### Export Data for MATLAB/Python Analysis
1. In waveform window: **File** → **Export Waveform Data**
2. Format: **ASCII**
3. Import in MATLAB:
   ```matlab
   waveform_data = readtable('waveform_export.txt');
   % Perform custom analysis
   ```

---

## 📝 SUMMARY - ALL 17 MODULES MONITORING

| Module # | Name | Signals to Monitor | Expected Values |
|----------|------|-------------------|-----------------|
| 1-4 | Butterfly (×4) | a_out, b_out | 12-bit values 0-3328 |
| 5 | Twiddle ROM | twiddle_out | 12-bit twiddle factors |
| 6 | Reordering | data_out, index_out | 12-bit + 8-bit |
| 7 | Padding | padded_out | 1088-bit SHA-3 padded data |
| 8 | Keccak-f[1600] | state_out, done | 1600-bit state + done flag |
| 9 | Compress | compressed | 2560-bit compressed poly |
| 10 | Decompress | decompressed | 3072-bit poly |
| 11 | CBD | sample_out | 3072-bit noise vector |
| 12 | RAM0 | rd_data, wr_data | 64-bit memory words |
| 13 | RAM1 | rd_data, wr_data | 64-bit memory words |
| 14 | Data Controller | Various control | Orchestration signals |
| 15 | Control Unit | FSM states | Mode transitions |
| 16 | NTT Multiplier | h_poly, done | 3072-bit result + done |
| 17-19 | Keygen/Enc/Dec | pk, sk, ct, pt | Final outputs |

---

## ✨ FINAL VALIDATION SCRIPT (Optional)

**File: `validate_17modules.do` (Vivado Tcl script)**
```tcl
# Auto-verification script for Vivado batch mode

proc verify_signals {} {
    # Check each module's critical signals
    set signals {
        /tb_kyber_system_v2/butterfly0_a_out
        /tb_kyber_system_v2/butterfly0_b_out
        /tb_kyber_system_v2/twiddle_out
        /tb_kyber_system_v2/keccak_state_out
        /tb_kyber_system_v2/ntt_h_poly
        /tb_kyber_system_v2/pk
        /tb_kyber_system_v2/sk
        /tb_kyber_system_v2/ciphertext_out
        /tb_kyber_system_v2/plaintext_out
    }
    
    foreach sig $signals {
        set val [examine -radix hex $sig]
        puts "Signal: $sig = $val"
    }
}

# Run simulation
run all

# Call verification
verify_signals

# Save waveform
write_vcd kyber_17modules_final.vcd

exit
```

To run in batch mode:
```bash
vivado -mode batch -source validate_17modules.do -nolog
```

---

## 🎓 LEARNING OUTCOMES

After completing this setup, you will have:
1. ✅ **17 modules visible in waveform viewer** with signal hierarchy
2. ✅ **Golden model verification** from enhanced MATLAB code
3. ✅ **Cross-module signal tracing** for debugging
4. ✅ **Complete behavioral simulation** with timing analysis
5. ✅ **Reusable project template** for future Kyber simulations

---

**Questions or Issues?** Refer to:
- Vivado User Guide: `help sim` in TCL
- MATLAB code comments in `matlabcode_v2.m`
- Testbench annotations in `tb_kyber_system_v2.v`

**Last Updated:** 2025
**Kyber Variant:** Kyber512 (k=2)
**Simulator:** Vivado Xsim (Behavioral Mode)
