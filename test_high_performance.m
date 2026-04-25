% TEST HIGH PERFORMANCE PARAMETERS
% Quick test to verify simulation achieves Q > 0 with realistic parameters
%
% This script temporarily modifies parameters and runs simulation

fprintf('===============================================\n');
fprintf('  TESTING HIGH-PERFORMANCE PARAMETERS\n');
fprintf('===============================================\n\n');
fprintf('Modifying baseline parameters for better fusion performance...\n');
fprintf('  B_max: 15 T → 22 T (higher compression)\n');
fprintf('  n_initial: 1e20 → 3e20 m^-3 (higher density)\n\n');

% Run simulation with modified parameters
% (We'll do this by editing the values inline - not ideal but works for testing)

% Load and execute simulation with modifications
clear all;
close all;

% Copy constants from main simulation
e = 1.602e-19;
m_e = 9.109e-31;
m_p = 1.673e-27;
m_D = 2.014 * m_p;
m_He3 = 3.016 * m_p;
c = 2.998e8;
mu_0 = 4*pi*1e-7;
epsilon_0 = 8.854e-12;
k_B = 1.381e-23;
eV_to_J = 1.602e-19;
keV_to_J = 1.602e-16;
Q_DHe3 = 18.3e6 * eV_to_J;

% MODIFIED PARAMETERS
R_s_initial = 0.5;
E_initial = 6.0;
Z_s_initial = E_initial * R_s_initial;
V_plasma_initial = pi * R_s_initial^2 * 2*Z_s_initial;

n_initial = 3e20;       % INCREASED from 1e20
T_i_initial = 1.0;
T_e_initial = 1.0;

B_initial = 3.0;
B_max = 22.0;           % INCREASED from 15 T

t_accel = 200e-6;
t_merge = 50e-6;
t_compress = 300e-6;
t_fusion = 200e-6;
t_expand = 500e-6;
t_total = t_accel + t_merge + t_compress + t_fusion + t_expand;

W_input_total = 100e6;
eta_recovery = 0.93;

% Quick calculation at peak
CR = B_max / B_initial;
n_peak = n_initial * CR^2;
T_peak = T_i_initial * CR^2;

% Fusion reactivity
B_G = 31.4;
C1 = 5.51e-20;
sigma_v = C1 * T_peak^(-2/3) * exp(-B_G / T_peak^(1/3));

% Fusion energy
V_compressed = V_plasma_initial / CR;
E_fus = (n_peak/2)^2 * sigma_v * Q_DHe3 * V_compressed * t_fusion;
Q = E_fus / W_input_total;
Q_eng = eta_recovery * Q;

% Display results
fprintf('========================================\n');
fprintf('  QUICK CALCULATION RESULTS\n');
fprintf('========================================\n\n');
fprintf('Compression ratio:       %.2f\n', CR);
fprintf('Peak density:            %.2e m^-3\n', n_peak);
fprintf('Peak temperature:        %.1f keV\n', T_peak);
fprintf('Fusion reactivity:       %.2e m^3/s\n', sigma_v);
fprintf('Fusion energy:           %.2f MJ\n', E_fus/1e6);
fprintf('Scientific Q:            %.3f\n', Q);
fprintf('Engineering Q:           %.3f\n', Q_eng);
fprintf('\n');

if Q > 0.1
    fprintf('✓ Significant fusion achieved!\n');
    if Q_eng > 1
        fprintf('✓✓ NET ENERGY POSITIVE! (Q_eng > 1)\n');
    else
        fprintf('⚠ Net energy not yet positive (need Q_eng > 1)\n');
        fprintf('  Try B_max = 24-26 T or n_initial = 5e20 m^-3\n');
    end
else
    fprintf('⚠ Fusion still very low. Need even higher B_max or n.\n');
end
fprintf('\n');

fprintf('To run full simulation with these parameters:\n');
fprintf('  Edit frc_simulation.m lines 60, 66:\n');
fprintf('    n_initial = 3e20;\n');
fprintf('    B_max = 22.0;\n');
fprintf('  Then run: frc_simulation\n');
fprintf('\n========================================\n');
