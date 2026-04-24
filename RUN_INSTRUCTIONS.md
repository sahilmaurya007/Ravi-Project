# CRYSTALS-Kyber NTT Polynomial Multiplication
## Step-by-Step Run Instructions (MATLAB + Vivado)

---

## PART 1: MATLAB (Golden Model + Test Vectors)

### Step 1: Open MATLAB
```
Start → Search "MATLAB" → Click MATLAB R20XX
```

### Step 2: Set Working Directory
```
In MATLAB Command Window:
cd "C:\Users\shiva\OneDrive\Desktop\Ravi Project"
```

### Step 3: Run the Golden Model
```
In MATLAB Command Window:
matlabcode
```

**Expected Output:**
```
=== CRYSTALS-Kyber NTT Golden Model ===
Parameters: n=256, q=3329, zeta=17

=== Generating Test Vectors ===

=== Verifying (Schoolbook vs NTT) ===

--- TV1 (1 * 1) ---
Max |ref-ntt| = 0
h_ref[0..7] = 1 0 0 0 0 0 0 0 
h_ntt[0..7] = 1 0 0 0 0 0 0 0 

--- TV2 ((1+x)*(1+x)) ---
Max |ref-ntt| = 0
h_ref[0..7] = 1 2 1 0 0 0 0 0 
h_ntt[0..7] = 1 2 1 0 0 0 0 0 

--- TV3 (Random) ---
Max |ref-ntt| = 0
h_ref[0..7] = XXXX XXXX XXXX ... (random values)
h_ntt[0..7] = XXXX XXXX XXXX ... (same as h_ref)

--- TV4 (Fixed) ---
Max |ref-ntt| = 0
h_ref[0..7] = XXXX XXXX XXXX ...
h_ntt[0..7] = XXXX XXXX XXXX ...

=== Exporting Verilog Test Vectors ===
Wrote: f_input.hex, g_input.hex, h_expected.hex
Wrote: psi_pows.hex, psi_inv_pows.hex, twiddle_table.hex

=== SUMMARY ===
TV1 err=0  PASS=1
TV2 err=0  PASS=1
TV3 err=0  PASS=1
TV4 err=0  PASS=1
```

### Step 4: Verify Files Generated
Files created in `C:\Users\shiva\OneDrive\Desktop\Ravi Project`:
- ✅ `f_input.hex` (input polynomial f)
- ✅ `g_input.hex` (input polynomial g)
- ✅ `h_expected.hex` (expected output h = f*g)
- ✅ `psi_pows.hex` (psi^i, i=0..127)
- ✅ `psi_inv_pows.hex` (psi^{-i}, i=0..127)
- ✅ `twiddle_table.hex` (psi^(2i+1), i=0..127)

---

## PART 2: Icarus Verilog Simulation (Quick Local Test)

### Step 5: Compile Verilog
```
Open PowerShell or Command Prompt in the project folder:
cd "C:\Users\shiva\OneDrive\Desktop\Ravi Project"

Run:
iverilog -g2005-sv -o simv kyber_ntt_mul_single.v
```

### Step 6: Simulate
```
Run:
vvp simv
```

**Expected Output:**
```
Table check: psi_pows[0]=0x001 psi_pows[1]=0x011 psi_inv_pows[1]=0x497 twiddles[0]=0x011
Input check: f_vec[0]=0xXXX g_vec[0]=0xXXX | dut.f_in[0]=0xXXX dut.g_in[0]=0xXXX
After done: dut.state=0 h_out[0]=0xXXX h_out[1]=0xXXX
PASS
```

---

## PART 3: Vivado Simulation (Hardware Simulation)

### Step 7: Create Vivado Project
1. **Open Vivado**
   ```
   Start → Search "Vivado" → Click Vivado Design Suite
   ```

2. **Create New Project**
   - Click: `File` → `Create Project`
   - Project location: `C:\Users\shiva\OneDrive\Desktop\Ravi Project\vivado_proj`
   - Project name: `kyber_ntt_sim`
   - RTL Project (checkbox: do NOT check "Create subdirectory")
   - Click Next → Finish

### Step 8: Add Verilog Source Files
1. **Add Design Sources**
   - Right-click `Sources` (in Project Explorer) → `Add Sources`
   - Select: `Add or create design sources`
   - Click: `Add Files`
   - Choose: `kyber_ntt_mul_single.v`
   - Click OK

2. **Files in Project Hierarchy:**
   ```
   kyber_ntt_mul_single.v
     ├── kyber_poly_mul_ntt (DUT)
     └── tb_kyber_poly_mul_ntt (Testbench)
   ```

### Step 9: Copy .hex Files to Simulation Directory
```
Copy these files to: C:\Users\shiva\OneDrive\Desktop\Ravi Project\vivado_proj\kyber_ntt_sim.sim\sim_1\behav
```
Files to copy:
- `f_input.hex`
- `g_input.hex`
- `h_expected.hex`
- `psi_pows.hex`
- `psi_inv_pows.hex`
- `twiddle_table.hex`

*Note: If the folder doesn't exist yet, create it manually or Vivado will create it on first simulation.*

### Step 10: Run Behavioral Simulation
1. **Set TB as Top Module**
   - Right-click `tb_kyber_poly_mul_ntt` in hierarchy → `Set as Top`

2. **Run Simulation**
   - Click: `Simulation` → `Run Behavioral Simulation`
   - Wait for waveform window to open (~30 seconds)

3. **Check Output in Console**
   - Look at the **Tcl Console** at the bottom of Vivado
   - You should see:
     ```
     Table check: psi_pows[0]=0x001 psi_pows[1]=0x011 ...
     Input check: f_vec[0]=0x... g_vec[0]=0x...
     After done: dut.state=0 h_out[0]=0x... h_out[1]=0x...
     PASS
     ```

### Step 11: View Waveforms (Optional)
1. **Expand Signals in Waveform**
   - In Waveform window, expand `tb_kyber_poly_mul_ntt` → `dut`
   - Watch key signals:
     - `clk`, `rst_n`, `start`, `done`
     - `state` (control FSM)
     - `h_out[0]`, `h_out[1]` (outputs)

2. **Timeline**
   - T=0ns: Reset
   - T=50ns-500ns: Write f_vec to `f_in`
   - T=500ns-1000ns: Write g_vec to `g_in`
   - T=1000ns: Pulse `start`
   - T=1000ns-50000ns: Computation (FSM states S_PREP_F0 → ... → S_DONE)
   - T=50000ns: `done` rises, outputs valid

### Step 12: Close Simulation
- Click: `File` → `Close Simulation`
- Vivado returns to normal project view

---

## PART 4: Vivado Synthesis & Implementation (Optional, for FPGA)

### Step 13: Synthesis
1. **Run Synthesis**
   - Click: `Synthesis` → `Run Synthesis`
   - Wait for ~2-5 minutes

2. **Check Results**
   - Should see: `Synthesis completed successfully`
   - Utilization report will show LUT/BRAM usage

### Step 14: Implementation
1. **Run Place & Route**
   - Click: `Implementation` → `Run Implementation`
   - Wait for ~5-10 minutes

2. **Check Timing**
   - Click: `Implementation` → `Open Implemented Design`
   - Check: `Reports` → `Timing Summary`
   - Slack should be ≥ 0 (meets timing)

### Step 15: Generate Bitstream
1. **Create Programming File**
   - Click: `Program and Debug` → `Generate Bitstream`
   - Wait for ~5-10 minutes

2. **Output File**
   - Bitstream: `kyber_ntt_sim.bit` (ready for FPGA programming)

---

## PART 5: Mathematics Overview (Step-by-Step)

### Algorithm: Kyber-Style Parity-Split NTT

**Input:** f, g (256-coefficient polynomials, q=3329)

**Output:** h = f·g mod (x^256 + 1) mod q

#### Step A: Split into Even/Odd Halves
```
f0 = [f[0], f[2], f[4], ..., f[254]]     (128 coeffs)
f1 = [f[1], f[3], f[5], ..., f[255]]     (128 coeffs)
g0 = [g[0], g[2], g[4], ..., g[254]]
g1 = [g[1], g[3], g[5], ..., g[255]]
```

#### Step B: 128-Point Negacyclic NTT (Forward)
For each half:
```
1. Preprocess: a'[j] = a[j] * psi^j  (multiply by powers of psi=17)
2. Bit-reversal permute: a''[br(j)] = a'[j]  (bit-reverse 7-bit indices)
3. Cyclic CT-NTT with omega=psi^2:
   - 7 stages (length 2, 4, 8, ..., 128)
   - Each stage: butterfly with twiddle w = omega^(len/2)
```

Apply to: f0 → F0, f1 → F1, g0 → G0, g1 → G1

#### Step C: Point-wise Multiplication (Recombination)
For i = 0..127:
```
y = psi^(2i+1)  (twiddle factor from table)

H0[i] = F0[i]·G0[i] + F1[i]·G1[i]·y
H1[i] = F0[i]·G1[i] + F1[i]·G0[i]
```

#### Step D: 128-Point Negacyclic Inverse NTT
For each half (H0, H1):
```
1. Cyclic INTT with omega_inv (using inverse twiddles)
2. Bit-reversal permute
3. Postprocess: h[j] = (h_pre[j] / 128) * psi^{-j}
```

Result: h0 (128 coeffs), h1 (128 coeffs)

#### Step E: Interleave Back to 256 Coeffs
```
h[0]   = h0[0]    h[1]   = h1[0]
h[2]   = h0[1]    h[3]   = h1[1]
...
h[254] = h0[127]  h[255] = h1[127]
```

**Final Result:** h[0..255] = f·g mod (x^256+1) mod 3329 ✓

---

## PART 6: Parameter Summary

| Parameter | Value | Notes |
|-----------|-------|-------|
| Prime modulus | q = 3329 | |
| Poly degree | n = 256 | x^256 + 1 |
| Root of unity | zeta = 17 | zeta^128 ≡ -1 (mod q) |
| NTT psi | psi = 17 | |
| NTT omega | omega = psi^2 = 289 | 128-th primitive root |
| NTT size | 128 (split) | Even/odd parity |
| Twiddle table | psi^(2i+1) | i = 0..127 |
| Multiplier width | 12 bits | |
| Product width | 24 bits | Paper LUT reduction |
| Modular inverse (128) | 3303 | For INTT scaling |

---

## Troubleshooting

### ❌ MATLAB Error: "undefined function or variable"
**Solution:** Ensure you're in the correct directory:
```
cd "C:\Users\shiva\OneDrive\Desktop\Ravi Project"
```

### ❌ Verilog Simulation: "Cannot open file 'f_input.hex'"
**Solution:** Copy all `.hex` files to the simulation directory:
```
cd "C:\Users\shiva\OneDrive\Desktop\Ravi Project"
iverilog -g2005-sv -o simv kyber_ntt_mul_single.v
vvp simv
```
(Icarus reads files from current directory by default)

### ❌ Vivado Simulation: "FAIL" instead of "PASS"
**Possible causes:**
1. `.hex` files not copied to sim directory
2. Table mismatch (regenerate MATLAB vectors)
3. HDL bug (check FSM state transitions)

**Debug:**
- Re-run MATLAB to regenerate `.hex`
- Manually copy files to `vivado_proj/.../behav`
- Re-run Vivado simulation

---

## Quick Reference: Key Files

| File | Purpose |
|------|---------|
| `matlabcode.m` | Golden model (256-coeff negacyclic mul) |
| `kyber_ntt_mul_single.v` | DUT + self-checking TB |
| `f_input.hex` | Test vector f (256 × 12-bit) |
| `g_input.hex` | Test vector g (256 × 12-bit) |
| `h_expected.hex` | Expected output h (256 × 12-bit) |
| `psi_pows.hex` | Precompute psi^i (128 entries) |
| `psi_inv_pows.hex` | Precompute psi^{-i} (128 entries) |
| `twiddle_table.hex` | Precompute psi^(2i+1) (128 entries) |

---

## Expected Performance (Vivado, Zynq-7000)

- **Frequency:** 100–200 MHz (depends on slicing)
- **Latency:** ~50µs (50,000 cycles @ 100 MHz)
- **LUT usage:** ~2–4k
- **BRAM usage:** ~4–8 blocks (128×12 + 256×12)
- **Throughput:** ~20k ops/sec

---

**All Done!** 🎉  
You now have:
✅ MATLAB golden model verified  
✅ Icarus simulation PASS  
✅ Vivado simulation PASS  
✅ Ready for FPGA implementation
