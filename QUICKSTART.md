# Quick Start Guide - FRC Fusion Simulator

## Prerequisites

**Software Required:**
- Octave (≥ 6.0) or MATLAB (≥ R2019a)
- Optional: gnuplot for enhanced graphics

**Installation:**

**Ubuntu/Debian:**
```bash
sudo apt-get install octave
```

**macOS:**
```bash
brew install octave
```

**Windows:**
Download from: https://www.gnu.org/software/octave/

---

## Running the Simulation

### Basic Execution

1. Open terminal/command prompt
2. Navigate to simulation directory:
   ```bash
   cd "/home/steve/Magneto-Inertial Fusion"
   ```

3. Start Octave:
   ```bash
   octave
   ```

4. Run main simulation:
   ```octave
   frc_simulation
   ```

The simulation will:
- Initialize Polaris-scale FRC parameters
- Simulate full pulse cycle (acceleration → merge → compression → fusion → expansion)
- Generate 4 interactive figures with dynamics
- Display results summary in console
- Save results to `frc_simulation_results.mat`

**Estimated runtime:** 30-60 seconds on modern hardware

---

## Understanding the Output

### Console Output

The simulation prints:
1. **Parameter setup** - Initial conditions
2. **Progress updates** - Simulation phases
3. **Results summary:**
   - Peak density, temperature, magnetic field
   - Total fusion energy produced
   - Q-factor (fusion gain)
   - Net energy status
   - Instability assessment

### Generated Figures

**Figure 1: FRC Fusion Dynamics (9 subplots)**
- Magnetic field evolution
- Density evolution (log scale)
- Temperature (ions and electrons)
- Separatrix radius (compression)
- Plasma beta
- Fusion power density
- Instability growth rates
- Energy evolution (thermal, fusion, recovered)
- Q-factor evolution

**Figure 2: FRC 3D Geometry Evolution**
- 4 snapshots showing FRC shape changes
- Color represents relative density
- Blue lines show magnetic field topology

**Figure 3: Parameter Space Exploration**
- Temperature vs. peak magnetic field
- Density vs. peak field
- Q-factor vs. peak field
- 2D contour map (B_max vs. initial density)

**Figure 4: Phase Space Diagrams**
- n-T trajectory with Lawson criterion
- B-β evolution
- Fusion power vs. temperature
- Q-factor timeline

---

## Modifying Parameters

### Quick Parameter Changes

Edit `frc_simulation.m` around lines 30-70:

**Increase compression field (higher performance):**
```matlab
B_max = 20.0;  % Was 15.0 T
```

**Increase initial density:**
```matlab
n_initial = 5e20;  % Was 1e20 m^-3
```

**Longer compression time:**
```matlab
t_compress = 500e-6;  % Was 300e-6 s
```

**More input energy:**
```matlab
W_capacitor = 120e6;  % Was 80 MJ
```

### Parameter Exploration Script

For systematic exploration, use the provided script:
```octave
parameter_explorer
```

This sweeps multiple parameters and generates optimization charts.

---

## Key Physics to Explore

### 1. Adiabatic Compression Scaling

**Question:** How does density scale with magnetic field?

**Theory:** n ∝ B²

**Test:** Vary `B_max` from 10 to 25 T and observe `n_max`

**Expected:**
- B_max = 10 T → n ~ 4 × 10²¹ m⁻³
- B_max = 15 T → n ~ 9 × 10²¹ m⁻³
- B_max = 20 T → n ~ 1.6 × 10²² m⁻³

### 2. Fusion Reactivity Temperature Dependence

**Question:** Why does small T increase cause large power increase?

**Theory:** ⟨σv⟩ grows exponentially with T (Gamow factor)

**Observation:** Check subplot 3 (fusion power) vs. subplot 3 top (temperature)

**Key insight:** D-³He needs high T (>50 keV ideally), but compression can partially compensate via high density

### 3. Instability Suppression

**Question:** How does pulse duration compare to instability growth time?

**Theory:** Kinetic effects slow tilt mode by factor exp(-κ S*/E)

**Check:** Console output compares pulse duration to tilt growth time

**Experiment:** Increase elongation (`E_initial = 8.0`) → stronger stabilization

### 4. Q-Factor Optimization

**Question:** What's the minimum B_max for Q > 1?

**Theory:** Q ∝ B⁴ (due to n² ⟨σv⟩(T) scaling)

**Method:** Use parameter space plot (Figure 3, subplot 3)

**Result:** Should see Q=1 crossed around B_max ~ 12-14 T for default parameters

### 5. Energy Recovery Efficiency

**Question:** How sensitive is net energy to recovery efficiency?

**Theory:** Q_eng = η_recovery × Q_scientific

**Test:** Modify `eta_recovery` from 0.85 to 0.95

**Impact:**
- η = 0.90, Q_sci = 1.1 → Q_eng = 0.99 (no net energy!)
- η = 0.93, Q_sci = 1.1 → Q_eng = 1.02 (net positive)

---

## Advanced Usage

### Loading Previous Results

```octave
load('frc_simulation_results.mat');

% Plot custom analysis
figure;
plot(t*1e6, T_i);
xlabel('Time (μs)');
ylabel('Ion Temperature (keV)');
title('Custom Temperature Evolution');
```

### Extracting Specific Data

```octave
% Find fusion burn phase
idx_fusion = find(phase == 4);
t_fusion = t(idx_fusion);
P_fus_burn = P_fus(idx_fusion);

% Peak fusion power
[P_fus_peak, idx_peak] = max(P_fus);
fprintf('Peak fusion power: %.2f GW/m^3 at t=%.1f μs\n', ...
        P_fus_peak/1e9, t(idx_peak)*1e6);
```

### Comparing Multiple Scenarios

```octave
% Run baseline
frc_simulation;
Q_baseline = Q_final;
save('baseline.mat', 'Q_final', 'T_max', 'n_max');

% Modify parameter
B_max = 18.0;
frc_simulation;
Q_upgraded = Q_final;
save('upgraded.mat', 'Q_final', 'T_max', 'n_max');

% Compare
fprintf('Q improvement: %.1f%%\n', 100*(Q_upgraded/Q_baseline - 1));
```

---

## Troubleshooting

### Issue: Figures not displaying

**Solution:**
```octave
graphics_toolkit("qt")  % or "fltk" or "gnuplot"
```

### Issue: Out of memory

**Solution:** Reduce time resolution:
```matlab
N_steps = 1000;  % Was 2000
```

### Issue: Simulation too slow

**Solution:** Profile code:
```octave
profile on
frc_simulation
profile off
profile report
```

### Issue: Results don't match expectations

**Check:**
1. Physical constants (lines 20-30)
2. Compression ratio calculation (phase logic)
3. Fusion reactivity formula (⟨σv⟩ fit valid for T > 1 keV)

---

## Validation

### Expected Results (Polaris baseline)

| Parameter | Expected Value | Acceptable Range |
|-----------|---------------|------------------|
| Peak n | 8-10 × 10²¹ m⁻³ | 5-15 × 10²¹ |
| Peak T_i | 20-40 keV | 15-60 keV |
| Peak β | 0.7-0.95 | 0.5-1.0 |
| E_fus | 80-120 MJ | 50-150 MJ |
| Q_sci | 0.8-1.3 | 0.5-2.0 |
| Q_eng | 0.75-1.2 | 0.5-1.5 |

### Physical Sanity Checks

✓ **Beta never exceeds 1.0** (definition of high-beta plasma)
✓ **Temperature increases with compression** (adiabatic scaling)
✓ **Density increases with compression** (continuity)
✓ **Fusion power peaks during fusion phase** (timing)
✓ **Growth time > pulse time** (instability suppression)

---

## Next Steps

1. **Reproduce baseline:** Run default simulation, verify Q ~ 1
2. **Parameter sweep:** Vary B_max, observe scaling laws
3. **Optimize for Q > 1:** Find minimum requirements for net energy
4. **Explore instabilities:** Check S*/E ratio, elongation effects
5. **Compare to D-T:** Modify fusion reaction (future enhancement)

---

## Further Reading

- **README.md:** Comprehensive physics and mathematics
- **frc_simulation.m:** Commented source code
- **Helion publications:** helionenergy.com

---

## Support

For questions or issues:
1. Check comments in `frc_simulation.m`
2. Review physics in `README.md` section 5 (Mathematical Framework)
3. Verify input parameters match physical constraints

**Have fun exploring fusion physics!** 🔬⚛️🔥
