% Find parameters for Q > 1
clear all; clc;

fprintf('===========================================\n');
fprintf('  FINDING Q BREAKEVEN CONDITIONS\n');
fprintf('===========================================\n\n');

B_G = 31.4;
C1 = 5.51e-20;
Q_DHe3 = 18.3e6 * 1.602e-19;

fprintf('Scanning B_max from 15 to 50 T:\n\n');
fprintf('B_max | Comp  | T_peak | n_peak     | E_fus  |   Q   \n');
fprintf('(T)   | Ratio | (keV)  | (m^-3)     | (MJ)   |       \n');
fprintf('------|-------|--------|------------|--------|-------\n');

for B_max = 15:2.5:50
    % Parameters
    B_initial = 3;
    n_initial = 5e20;
    T_initial = 1;
    V_initial = 0.5;  % m^3
    t_fusion = 200e-6;  % s
    W_input = 100e6;  % J

    % Compression
    CR = B_max / B_initial;

    % Peak conditions
    n_peak = n_initial * CR^2;
    T_peak = T_initial * CR^2;
    V_compressed = V_initial / CR;

    % Fusion reactivity
    if T_peak >= 1
        sigma_v = C1 * T_peak^(-2/3) * exp(-B_G / T_peak^(1/3));
    else
        sigma_v = 0;
    end

    % Fusion energy
    E_fus = (n_peak/2)^2 * sigma_v * Q_DHe3 * V_compressed * t_fusion;

    % Q-factor
    Q = E_fus / W_input;

    fprintf('%5.1f | %5.2f | %6.1f | %10.2e | %6.2f | %5.3f', ...
            B_max, CR, T_peak, n_peak, E_fus/1e6, Q);

    if Q > 1
        fprintf(' ✓✓ NET ENERGY!\n');
        break;
    elseif Q > 0.5
        fprintf(' ✓ Close!\n');
    elseif Q > 0.1
        fprintf('\n');
    else
        fprintf('\n');
    end
end

fprintf('------|-------|--------|------------|--------|-------\n\n');

if Q >= 1
    fprintf('✓✓ BREAKEVEN ACHIEVED!\n');
    fprintf('Required parameters:\n');
    fprintf('  B_max >= %.1f T\n', B_max);
    fprintf('  n_initial = %.0e m^-3\n', n_initial);
else
    fprintf('⚠ Breakeven not achieved in range tested.\n');
    fprintf('Current Q = %.4f at B_max = %.1f T\n', Q, B_max);
    fprintf('\nNOTE: D-³He fusion is VERY difficult!\n');
    fprintf('These calculations assume perfect confinement.\n');
    fprintf('Helion targets Q ~ 1-1.2 with B_max ~ 10-15 T,\n');
    fprintf('using advanced plasma physics and direct recovery.\n');
end

fprintf('\n===========================================\n');
