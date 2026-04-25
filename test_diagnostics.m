% Quick diagnostic to check simulation logic
clear all;
clc;

fprintf('=== SIMULATION DIAGNOSTICS ===\n\n');

% Test fusion reactivity at different temperatures
fprintf('1. Testing D-He3 fusion reactivity:\n');
T_test = [10, 20, 37.5, 50, 100, 200];  % keV
B_G = 31.4;
C1 = 5.51e-20;

fprintf('   T (keV)  |  <sigma*v> (m^3/s)\n');
fprintf('   ---------+-------------------\n');
for T = T_test
    if T >= 1
        sigma_v = C1 * T^(-2/3) * exp(-B_G / T^(1/3));
        fprintf('   %6.1f   |  %.3e\n', T, sigma_v);
    end
end

% Calculate fusion power at baseline peak conditions
fprintf('\n2. Fusion power at baseline peak (T=37.5 keV, n=2.5e21):\n');
n = 2.5e21;  % m^-3
T = 37.5;    % keV
sigma_v = C1 * T^(-2/3) * exp(-B_G / T^(1/3));
Q_DHe3 = 18.3e6 * 1.602e-19;  % J
P_fus = (n/2)^2 * sigma_v * Q_DHe3;  % W/m^3
fprintf('   P_fus = %.2e W/m^3 = %.2f kW/m^3\n', P_fus, P_fus/1e3);

V = 0.1;  % m^3
t_fus = 200e-6;  % s
E_fus = P_fus * V * t_fus;
fprintf('   Over V=0.1 m^3, t=200 μs: E_fus = %.2e J = %.2e MJ\n', E_fus, E_fus/1e6);
fprintf('   => This is ~%.1e times smaller than 100 MJ input!\n', 100e6/E_fus);

% What temperature do we need for significant fusion?
fprintf('\n3. Temperature needed for Q ~ 1 (crude estimate):\n');
fprintf('   Need E_fus ~ 100 MJ\n');
fprintf('   E_fus = (n/2)^2 * sigma_v * Q * V * t\n');
fprintf('   sigma_v_needed = E_fus / [(n/2)^2 * Q * V * t]\n');
sigma_v_needed = 100e6 / ((n/2)^2 * Q_DHe3 * V * t_fus);
fprintf('   sigma_v_needed = %.2e m^3/s\n', sigma_v_needed);

% Solve for T (approximately)
fprintf('\n   Testing temperatures for this reactivity:\n');
for T = [50, 100, 150, 200, 300, 500]
    sigma_v = C1 * T^(-2/3) * exp(-B_G / T^(1/3));
    if sigma_v >= sigma_v_needed
        fprintf('   T = %d keV: sigma_v = %.2e (SUFFICIENT!)\n', T, sigma_v);
        break;
    else
        fprintf('   T = %d keV: sigma_v = %.2e (too low)\n', T, sigma_v);
    end
end

% What B_max do we need?
fprintf('\n4. Required B_max for Q ~ 1:\n');
fprintf('   T scales as: T = T_initial * (B/B_initial)^2\n');
fprintf('   T_initial = 1 keV, B_initial = 3 T\n');
T_target = 200;  % keV from above
B_initial = 3;
T_initial = 1;
B_needed = B_initial * sqrt(T_target / T_initial);
fprintf('   For T = %d keV: B_needed = %.1f T\n', T_target, B_needed);

% Test instability calculation
fprintf('\n5. Testing instability growth rate calculation:\n');
e = 1.602e-19;
m_p = 1.673e-27;
m_D = 2.014 * m_p;
mu_0 = 4*pi*1e-7;
epsilon_0 = 8.854e-12;
c = 2.998e8;

B = 15;  % T
n = 2.5e21;  % m^-3
R_s = 0.05;  % m (compressed)
Z_s = 3.0;  % m
E = Z_s / R_s;

v_A = B / sqrt(mu_0 * n * m_D);
gamma_MHD = v_A / Z_s;
d_i = c / sqrt((n * e^2) / (epsilon_0 * m_D));
S_star = R_s / d_i;
S_E_ratio = S_star / E;
kappa = 0.8;
gamma_kin = gamma_MHD * exp(-kappa * S_E_ratio);

fprintf('   Alfven speed: %.2e m/s\n', v_A);
fprintf('   gamma_MHD: %.2e s^-1 (growth time: %.2f μs)\n', gamma_MHD, 1e6/gamma_MHD);
fprintf('   S* = %.2f, E = %.2f, S*/E = %.2f\n', S_star, E, S_E_ratio);
fprintf('   gamma_kinetic: %.2e s^-1 (growth time: %.2f ms)\n', gamma_kin, 1e3/gamma_kin);

if gamma_kin == 0 || isinf(1/gamma_kin)
    fprintf('   WARNING: Instability calculation issue!\n');
end

fprintf('\n=== END DIAGNOSTICS ===\n');
