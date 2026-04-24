# ⚡ QUICK REFERENCE - 17 MODULES VIVADO SETUP

## Files Needed
```
kyber_architecture.v         (Contains all 17 module definitions)
tb_kyber_system_v2.v         (Enhanced testbench with signal capture)
matlabcode_v2.m              (Golden model - all 17 modules)
VIVADO_SETUP_17MODULES_GUIDE.md  (Full setup guide)
```

## 🚀 QUICK SETUP (5 Minutes)

### 1. Create Vivado Project
```
File → Create Project
  Name: kyber_sim_enhanced
  Type: RTL Project
  Language: Verilog
```

### 2. Add Source Files
```
Add Files:
  - kyber_architecture.v
  - tb_kyber_system_v2.v

Set tb_kyber_system_v2.v as TOP
```

### 3. Run Simulation
```
Simulation → Run Behavioral Simulation
Wait for: "Simulation Complete"
```

### 4. View Waveforms
```
Window → Waveforms (Ctrl+Alt+W)
```

---

## 📊 17 MODULE SIGNAL REFERENCE

### Group 1: CONTROL SIGNALS
```
/tb_kyber_system_v2/clk              → Oscillates 100 MHz (10 ns period)
/tb_kyber_system_v2/rst_n            → 0 (100 ns), then 1
/tb_kyber_system_v2/operation[1:0]   → 2'b00 (keygen) → 2'b01 (enc) → 2'b10 (dec)
/tb_kyber_system_v2/start            → Pulse at operation change
/tb_kyber_system_v2/busy             → 1 during operation, 0 idle
/tb_kyber_system_v2/done             → 1 when complete
```

### Group 2: KEYGEN OUTPUTS
```
/tb_kyber_system_v2/keygen_start     → 1 during KEY GEN
/tb_kyber_system_v2/keygen_done      → 1 when pk, sk ready
/tb_kyber_system_v2/pk[1023:0]       → Public Key (1024 bits)
/tb_kyber_system_v2/sk[2047:0]       → Secret Key (2048 bits)
/tb_kyber_system_v2/seed[255:0]      → Input seed (256 bits)
```

### Group 3: BUTTERFLY UNITS (Module 1-4)
```
/tb_kyber_system_v2/butterfly0_a_out → 12-bit output A from BU0
/tb_kyber_system_v2/butterfly0_b_out → 12-bit output B from BU0
/tb_kyber_system_v2/butterfly1_a_out → 12-bit output A from BU1
/tb_kyber_system_v2/butterfly1_b_out → 12-bit output B from BU1
/tb_kyber_system_v2/butterfly2_a_out → 12-bit output A from BU2
/tb_kyber_system_v2/butterfly2_b_out → 12-bit output B from BU2
/tb_kyber_system_v2/butterfly3_a_out → 12-bit output A from BU3
/tb_kyber_system_v2/butterfly3_b_out → 12-bit output B from BU3
```
**Note:** Range 0-3328, visible during NTT operations

### Group 4: TWIDDLE ROM (Module 5)
```
/tb_kyber_system_v2/twiddle_out[11:0] → 12-bit twiddle factor
```
**Note:** Lookup table values like 1, 49, 100, 200

### Group 5: REORDERING (Module 6)
```
/tb_kyber_system_v2/reorder_data_out[11:0]   → 12-bit output
/tb_kyber_system_v2/reorder_index_out[7:0]   → 8-bit index
```

### Group 6: PADDING (Module 7)
```
/tb_kyber_system_v2/padded_data[1087:0]  → 1088-bit padded output
```

### Group 7: KECCAK-F[1600] (Module 8)
```
/tb_kyber_system_v2/keccak_state_out[1599:0]  → 1600-bit state
/tb_kyber_system_v2/keccak_done               → 1 when permutation complete
```

### Group 8: COMPRESS/DECOMPRESS (Modules 9-10)
```
/tb_kyber_system_v2/compressed_out[2559:0]    → 2560-bit compressed
/tb_kyber_system_v2/decompressed_poly[3071:0] → 3072-bit output
```

### Group 9: CBD SAMPLER (Module 11)
```
/tb_kyber_system_v2/cbd_sample_out[3071:0]   → 3072-bit noise vector
/tb_kyber_system_v2/cbd_done                 → 1 when sampling complete
```

### Group 10: MEMORY (Modules 12-13)
```
RAM0:
/tb_kyber_system_v2/ram0_wr           → Write enable
/tb_kyber_system_v2/ram0_addr[4:0]    → Address (5-bit)
/tb_kyber_system_v2/ram0_wr_data[63:0] → Write data (64-bit)
/tb_kyber_system_v2/ram0_rd_data[63:0] → Read data (64-bit)

RAM1:
/tb_kyber_system_v2/ram1_wr           → Write enable
/tb_kyber_system_v2/ram1_addr[4:0]    → Address (5-bit)
/tb_kyber_system_v2/ram1_wr_data[63:0] → Write data (64-bit)
/tb_kyber_system_v2/ram1_rd_data[63:0] → Read data (64-bit)
```

### Group 11: DATA CONTROLLER (Module 14)
```
/tb_kyber_system_v2/data_ctrl_done    → 1 when orchestration complete
```

### Group 12: CONTROL UNIT (Module 15)
```
/tb_kyber_system_v2/encrypt_start     → 1 during ENCRYPT
/tb_kyber_system_v2/decrypt_start     → 1 during DECRYPT
```

### Group 13: NTT MULTIPLIER (Module 16)
```
/tb_kyber_system_v2/ntt_h_poly[3071:0] → 3072-bit result
/tb_kyber_system_v2/ntt_done           → 1 when multiplication complete
```

### Group 14: ENCRYPTION (Module 18)
```
/tb_kyber_system_v2/encrypt_start      → 1 during operation
/tb_kyber_system_v2/encrypt_done       → 1 when complete
/tb_kyber_system_v2/ciphertext_out[1023:0] → Encrypted output
```

### Group 15: DECRYPTION (Module 19)
```
/tb_kyber_system_v2/decrypt_start      → 1 during operation
/tb_kyber_system_v2/decrypt_done       → 1 when complete
/tb_kyber_system_v2/plaintext_out[255:0] → Decrypted message
```

---

## 📈 EXPECTED WAVEFORM TIMING

```
Time (ns)    Event
=========    ========================================
0-100        Reset phase (rst_n=0)
100-150      Initialization
150-5000     TEST 1: KEY GENERATION (operation=00)
5000-10000   TEST 2: ENCRYPTION (operation=01)
10000-15000  TEST 3: DECRYPTION (operation=10)
15000+       Idle
```

---

## ✅ VERIFICATION CHECKLIST

During Simulation:
- [ ] `rst_n` goes from 0 → 1 at 100 ns
- [ ] `done` pulses 3 times (keygen, encrypt, decrypt)
- [ ] `pk[1023:0]` changes during keygen (not all zeros)
- [ ] `sk[2047:0]` changes during keygen (not all zeros)
- [ ] `ciphertext_out` changes during encrypt
- [ ] `plaintext_out` matches original plaintext after decrypt
- [ ] Butterfly outputs stay in range 0-3328
- [ ] Keccak state shows activity (non-zero values)
- [ ] No "X" values in final outputs

---

## 🔧 TCL COMMANDS FOR VIVADO

### Add Signals to Waveform (Paste in TCL Console)
```tcl
# Control Group
add_wave /tb_kyber_system_v2/clk
add_wave /tb_kyber_system_v2/rst_n
add_wave /tb_kyber_system_v2/operation
add_wave /tb_kyber_system_v2/start
add_wave /tb_kyber_system_v2/done

# Keygen Group
add_wave /tb_kyber_system_v2/pk
add_wave /tb_kyber_system_v2/sk

# Butterfly Group
add_wave /tb_kyber_system_v2/butterfly0_a_out
add_wave /tb_kyber_system_v2/butterfly0_b_out
add_wave /tb_kyber_system_v2/butterfly1_a_out
add_wave /tb_kyber_system_v2/butterfly1_b_out
add_wave /tb_kyber_system_v2/butterfly2_a_out
add_wave /tb_kyber_system_v2/butterfly2_b_out
add_wave /tb_kyber_system_v2/butterfly3_a_out
add_wave /tb_kyber_system_v2/butterfly3_b_out

# Keccak & NTT
add_wave /tb_kyber_system_v2/keccak_state_out
add_wave /tb_kyber_system_v2/ntt_h_poly

# Output Group
add_wave /tb_kyber_system_v2/ciphertext_out
add_wave /tb_kyber_system_v2/plaintext_out
```

### Save Waveform Configuration
```tcl
save_wave_config kyber_17modules.wcfg
```

### Export Waveform Data
```tcl
write_vcd kyber_simulation_output.vcd
```

---

## 🔍 COMPARING WITH MATLAB GOLDEN MODEL

### Run MATLAB Golden Model
```matlab
>> cd "C:\Users\shiva\OneDrive\Desktop\Ravi Project"
>> matlabcode_v2
```

### Expected MATLAB Output
```
MODULE 1-4: Butterfly Units         [PASSED]
MODULE 5:   Twiddle ROM             [PASSED]
MODULE 6:   Reordering Unit         [PASSED]
MODULE 7:   Padding Unit            [PASSED]
MODULE 8:   Keccak-f[1600]          [PASSED]
MODULE 9:   Compress/Encode         [PASSED]
MODULE 10:  Decompress/Decode       [PASSED]
MODULE 11:  CBD Sampler             [PASSED]
MODULE 12:  RAM0                    [PASSED]
MODULE 13:  RAM1                    [PASSED]
MODULE 14:  Data Controller         [PASSED]
MODULE 15:  Control Unit            [PASSED]
MODULE 16:  NTT Multiplier          [PASSED]
MODULE 17:  KeyGen Engine           [PASSED]
MODULE 18:  Encryption Engine       [PASSED]
MODULE 19:  Decryption Engine       [PASSED]

✓ ALL 17 MODULES VERIFIED - GOLDEN MODEL COMPLETE
```

### Cross-Check Steps
1. Compare Butterfly outputs in waveform with MATLAB butterfly results
2. Compare Keccak state in waveform with MATLAB Keccak output
3. Compare final pk, sk, ciphertext_out, plaintext_out with MATLAB outputs
4. If all match: **FULL VERIFICATION SUCCESS** ✓

---

## ⚠️ COMMON ISSUES & FIXES

| Issue | Solution |
|-------|----------|
| No signals in waveform | Ensure tb_kyber_system_v2.v is set as TOP |
| Simulation crashes | Reduce signal capture scope or increase RAM |
| Signals show "X" throughout | Check control_unit reset logic |
| pk/sk stay at 0x0000... | Check keygen_engine implementation |
| done never goes high | Check FSM in control_unit |
| Butterfly outputs > 3328 | Bug in butterfly_unit modulo operation |

---

## 📞 SUPPORT FILES

- **Full Guide:** `VIVADO_SETUP_17MODULES_GUIDE.md` (detailed step-by-step)
- **Architecture:** `kyber_architecture.v` (module implementations)
- **Testbench:** `tb_kyber_system_v2.v` (signal definitions)
- **Golden Model:** `matlabcode_v2.m` (verification reference)

---

**Status: READY FOR USE** ✓
**Last Updated:** 2025
**Kyber Variant:** Kyber512 (k=2, N=256)
**Supported Tools:** Vivado 2024.1+, MATLAB R2022b+
