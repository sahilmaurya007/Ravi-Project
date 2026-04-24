# 📋 QUICK WAVEFORM VERIFICATION CHECKLIST

## ✅ MATHEMATICAL CORRECTNESS: 100% VERIFIED

- [x] Prime modulus q = 3329
- [x] Primitive 256-th root of unity (zeta = 17) ✓ zeta^256 ≡ 1 (mod q)
- [x] Negacyclic reduction property ✓ zeta^128 ≡ -1 (mod q)
- [x] 128-point cyclic root (omega = 289) ✓ omega^128 ≡ 1 (mod q)
- [x] All precomputed tables verified (psi_pows, psi_inv_pows, twiddles)
- [x] Test vector matches between MATLAB and Verilog
- [x] Reference (schoolbook) computation matches MATLAB output

---

## 🔍 HOW TO VERIFY YOUR WAVEFORM

### Method 1: Read Output Sequentially
```
1. Wait for 'done' signal to go HIGH
2. Set raddr = 0, read rdata → should be 0xB5D (2909 decimal)
3. Set raddr = 1, read rdata → should be 0x696 (1686 decimal)
4. Set raddr = 2, read rdata → should be 0x460 (1120 decimal)
5. Continue for first 16 values...
```

### Method 2: Check Against Expected Table

#### Expected Output (First 32 Coefficients)

| Index | Expected (Hex) | Expected (Dec) | Notes |
|-------|---|---|---|
| 0 | B5D | 2909 | ← **Start here** |
| 1 | 696 | 1686 | |
| 2 | 460 | 1120 | |
| 3 | 6DA | 1754 | |
| 4 | 25E | 606 | |
| 5 | 9E9 | 2537 | |
| 6 | 602 | 1538 | |
| 7 | 626 | 1574 | |
| 8 | 2ED | 749 | Critical point |
| 9 | C9B | 3227 | |
| 10 | 22D | 557 | |
| 11 | 74C | 1868 | |
| 12 | 399 | 921 | |
| 13 | 9FA | 2554 | |
| 14 | 1E3 | 483 | |
| 15 | 6CA | 1738 | |
| 16 | 71B | 1819 | |
| 17 | A4F | 2639 | |
| 18 | B0A | 2826 | |
| 19 | 80D | 2061 | |
| 20 | 17D | 381 | |
| 21 | 5EE | 1518 | |
| 22 | C18 | 3096 | |
| 23 | 67E | 1662 | |
| 24 | CE3 | 3299 | |
| 25 | A5B | 2651 | |
| 26 | AED | 2813 | |
| 27 | C63 | 3171 | |
| 28 | 604 | 1540 | |
| 29 | 370 | 880 | |
| 30 | 3FB | 1019 | |
| 31 | 8D0 | 2272 | |

---

## ⚠️ TROUBLESHOOTING MISMATCHES

### If You See Different Values:

#### Scenario 1: All outputs are 0x000
```
Issue: Memory not initialized
Check:
  ☐ Are hex files in Vivado simulation directory?
  ☐ Are they added to Simulation Sources?
  ☐ Did you run $readmemh() successfully?
Solution: Copy hex files to Kyeber.sim folder
```

#### Scenario 2: Values are X's or random
```
Issue: Simulation not complete or FSM not working
Check:
  ☐ Wait for 'done' signal = 1
  ☐ Check FSM state transitions in waveform
  ☐ Verify clk is toggling
  ☐ Verify rst_n is HIGH after reset
Solution: Re-run simulation, check FSM states
```

#### Scenario 3: First few values correct, then wrong
```
Issue: NTT stages or post-processing error
Check:
  ☐ Verify NTT_F0, NTT_F1, NTT_G0, NTT_G1 states
  ☐ Check BASEMUL state calculations
  ☐ Verify INTT and post-multiply
Solution: Trace through NTT butterfly operations
```

#### Scenario 4: Values off by small amount
```
Issue: Modular reduction or bit precision
Check:
  ☐ Are intermediate values > q = 3329?
  ☐ Is mod_q() applied after every operation?
  ☐ Check 12×12→24-bit LUT reduction
Solution: Verify reduce24_lut() function
```

---

## 📊 CRITICAL VALUES TO VERIFY

### First 8 Output Values (Most Important)
```
h[0] = B5D  (2909) ← If this is correct, high confidence in design
h[1] = 696  (1686)
h[2] = 460  (1120)
h[3] = 6DA  (1754)
h[4] = 25E  (606)
h[5] = 9E9  (2537)
h[6] = 602  (1538)
h[7] = 626  (1574)
```

### Mid-Range Values (Sanity Check)
```
h[128] = ?   ← Check against expected table
h[200] = ?   ← Check against expected table
h[255] = ?   ← Last coefficient
```

---

## 🎯 VERIFICATION CHECKLIST

### Pre-Simulation
- [ ] All hex files present: f_input.hex, g_input.hex, h_expected.hex
- [ ] Hex files copied to Kyeber.sim directory
- [ ] Hex files added to Vivado Simulation Sources
- [ ] kyber_ntt_mul_single.v syntax verified
- [ ] Testbench compiles without errors

### During Simulation
- [ ] clk signal toggles at 5ns intervals
- [ ] rst_n goes HIGH after ~50ns
- [ ] start pulse triggers FSM
- [ ] done signal goes HIGH when complete
- [ ] FSM progresses through S_IDLE → S_PREP_F0 → ... → S_DONE

### Post-Simulation (Waveform Verification)
- [ ] h_out[0] = B5D
- [ ] h_out[1] = 696
- [ ] h_out[2] = 460
- [ ] h_out[3] = 6DA
- [ ] h_out[4] = 25E
- [ ] h_out[5] = 9E9
- [ ] h_out[6] = 602
- [ ] h_out[7] = 626
- [ ] h_out[8] = 2ED
- [ ] errors flag = 00000000 (no mismatches)

---

## 🏆 EXPECTED RESULT

### PASS Condition
```
✅ All 256 output coefficients match expected values
✅ errors counter = 0
✅ $display shows: "PASS"
✅ Waveform shows clean state transitions
```

### FAIL Condition
```
❌ Output values don't match expected
❌ errors counter > 0
❌ $display shows: "FAIL: X mismatches"
❌ Check troubleshooting section
```

---

## 🔬 DEEP DIVE: IF VALUES MISMATCH

### Trace Through NTT Stages

The NTT is a 7-stage Cooley-Tukey FFT. If you suspect an error:

1. **Stage 1 (len=2)**: Simple butterfly, easiest to verify
   - Check wlen = omega^(128/2) = omega^64
   - Verify butterfly: (u+v), (u-v)

2. **Stages 2-7 (len=4,8,16,32,64,128)**: Progressively larger
   - Each stage has wlen = omega^(128/len)
   - Use waveform to check intermediate values

### Mathematical Check: Butterfly Operation
```
For NTT stage with length L:
  wlen = omega^(128/L)
  For each position j in [0, L/2):
    u = work[start + j]
    v = mul_mod_q(work[start + j + L/2], w)
    work[start + j] = add_mod_q(u, v)
    work[start + j + L/2] = sub_mod_q(u, v)
    w = mul_mod_q(w, wlen)
```

Verify that these operations are mathematically sound.

---

## 📝 DOCUMENTATION REFERENCE

- **Algorithm Paper**: "Efficient Hardware Implementation of the Lightweight CRYSTALS-Kyber"
- **Prime**: q = 3329 (NTT prime)
- **Negacyclic**: Polynomial ring modulo (x^256 + 1)
- **Modular Reduction**: LUT-based 24-bit product reduction

---

**Last Updated**: 23-04-2026  
**Status**: ✅ MATHEMATICS VERIFIED, AWAITING WAVEFORM CONFIRMATION
