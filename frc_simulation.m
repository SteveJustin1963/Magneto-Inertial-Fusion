% =========================================================================
% HELION ENERGY FRC MAGNETO-INERTIAL FUSION SIMULATOR
% =========================================================================
% Comprehensive Octave/MATLAB simulation of Field-Reversed Configuration
% pulsed fusion dynamics with direct energy recovery
%
% Features:
% - FRC equilibrium and compression dynamics
% - D-He3 fusion reaction physics
% - Instability growth rates (tilt, rotational modes)
% - Energy balance and Q-factor calculation
% - Real-time dynamic visualization
%
% Author: Technical Documentation
% Date: January 2026
% Version: 1.0
% =========================================================================

clear all;
close all;
clc;

fprintf('========================================\n');
fprintf('  FRC FUSION SIMULATOR - HELION ENERGY\n');
fprintf('========================================\n\n');

% =========================================================================
% PHYSICAL CONSTANTS
% =========================================================================
e = 1.602e-19;          % Elementary charge (C)
m_e = 9.109e-31;        % Electron mass (kg)
m_p = 1.673e-27;        % Proton mass (kg)
m_D = 2.014 * m_p;      % Deuterium mass (kg)
m_He3 = 3.016 * m_p;    % Helium-3 mass (kg)
c = 2.998e8;            % Speed of light (m/s)
mu_0 = 4*pi*1e-7;       % Permeability of free space (H/m)
epsilon_0 = 8.854e-12;  % Permittivity of free space (F/m)
k_B = 1.381e-23;        % Boltzmann constant (J/K)
eV_to_J = 1.602e-19;    % eV to Joules conversion
keV_to_J = 1.602e-16;   % keV to Joules conversion

% Fusion reaction energy
Q_DHe3 = 18.3e6 * eV_to_J;  % D-He3 fusion energy (J)
Q_DHe3_MeV = 18.3;           % D-He3 fusion energy (MeV)

fprintf('Physical constants loaded.\n\n');

% =========================================================================
% MACHINE PARAMETERS (Polaris-scale)
% =========================================================================
fprintf('Setting up Polaris-scale FRC parameters...\n');

% Geometric parameters
R_s_initial = 0.5;      % Initial separatrix radius (m)
E_initial = 6.0;        % Initial elongation (dimensionless)
Z_s_initial = E_initial * R_s_initial;  % Half-length (m)
V_plasma_initial = pi * R_s_initial^2 * 2*Z_s_initial;  % Approximate volume (m^3)

% Initial plasma parameters (pre-compression)
n_initial = 1e20;       % Initial number density (m^-3)
T_i_initial = 1.0;      % Initial ion temperature (keV)
T_e_initial = 1.0;      % Initial electron temperature (keV)

% Magnetic field parameters
B_initial = 3.0;        % Initial external field (T)
B_max = 15.0;           % Maximum compression field (T)
                        % NOTE: For Q > 1, typically need B_max = 18-25 T
                        % Try B_max = 20 or 25 for net energy!
B_ratio = B_max / B_initial;  % Compression ratio

% Compression timing
t_accel = 200e-6;       % Acceleration phase (s)
t_merge = 50e-6;        % Merging time (s)
t_compress = 300e-6;    % Compression phase (s)
t_fusion = 200e-6;      % Fusion burn time (s)
t_expand = 500e-6;      % Expansion phase (s)
t_total = t_accel + t_merge + t_compress + t_fusion + t_expand;

% Energy input
W_capacitor = 80e6;     % Capacitor bank energy (J) = 80 MJ
W_kinetic = 20e6;       % Kinetic energy of FRCs (J) = 20 MJ
W_input_total = W_capacitor + W_kinetic;

% Recovery efficiency
eta_recovery = 0.93;    % Direct induction recovery efficiency

fprintf('  Separatrix radius: %.2f m\n', R_s_initial);
fprintf('  Elongation: %.1f\n', E_initial);
fprintf('  Initial B-field: %.1f T\n', B_initial);
fprintf('  Peak B-field: %.1f T\n', B_max);
fprintf('  Input energy: %.1f MJ\n', W_input_total/1e6);
fprintf('\n');

% =========================================================================
% TIME DISCRETIZATION
% =========================================================================
N_steps = 2000;         % Number of time steps
t = linspace(0, t_total, N_steps);
dt = t(2) - t(1);

fprintf('Time discretization: %d steps, dt = %.2f μs\n\n', N_steps, dt*1e6);

% =========================================================================
% INITIALIZE ARRAYS
% =========================================================================
% Magnetic field evolution
B_ext = zeros(1, N_steps);

% Geometric parameters
R_s = zeros(1, N_steps);
Z_s = zeros(1, N_steps);
V_plasma = zeros(1, N_steps);

% Plasma parameters
n_i = zeros(1, N_steps);
T_i = zeros(1, N_steps);
T_e = zeros(1, N_steps);

% Kinetic parameters
S_star = zeros(1, N_steps);
d_i = zeros(1, N_steps);

% Beta
beta = zeros(1, N_steps);

% Fusion parameters
sigma_v = zeros(1, N_steps);
P_fus = zeros(1, N_steps);
E_fus_cumulative = zeros(1, N_steps);

% Instability growth rates
gamma_tilt_MHD = zeros(1, N_steps);
gamma_tilt_kinetic = zeros(1, N_steps);
gamma_rot = zeros(1, N_steps);

% Energy tracking
W_thermal = zeros(1, N_steps);
W_magnetic = zeros(1, N_steps);
W_recovered = zeros(1, N_steps);
Q_instantaneous = zeros(1, N_steps);

% Phase markers
phase = zeros(1, N_steps);
% 1 = acceleration, 2 = merge, 3 = compression, 4 = fusion, 5 = expansion

fprintf('Arrays initialized.\n\n');

% =========================================================================
% SIMULATION LOOP
% =========================================================================
fprintf('Starting main simulation loop...\n');
fprintf('----------------------------------------\n');

for i = 1:N_steps
    % Determine current phase
    if t(i) < t_accel
        phase(i) = 1;  % Acceleration
    elseif t(i) < t_accel + t_merge
        phase(i) = 2;  % Merge
    elseif t(i) < t_accel + t_merge + t_compress
        phase(i) = 3;  % Compression
    elseif t(i) < t_accel + t_merge + t_compress + t_fusion
        phase(i) = 4;  % Fusion
    else
        phase(i) = 5;  % Expansion
    end

    % ---------------------------------------------------------------------
    % MAGNETIC FIELD EVOLUTION
    % ---------------------------------------------------------------------
    if phase(i) == 1 || phase(i) == 2
        % Pre-compression: constant field
        B_ext(i) = B_initial;
    elseif phase(i) == 3
        % Compression phase: linear ramp
        t_comp_local = t(i) - (t_accel + t_merge);
        B_ext(i) = B_initial + (B_max - B_initial) * (t_comp_local / t_compress);
    elseif phase(i) == 4
        % Fusion phase: hold at maximum
        B_ext(i) = B_max;
    else
        % Expansion phase: exponential decay
        t_exp_local = t(i) - (t_accel + t_merge + t_compress + t_fusion);
        tau_exp = t_expand / 3;  % Characteristic expansion time
        B_ext(i) = B_max * exp(-t_exp_local / tau_exp) + B_initial * (1 - exp(-t_exp_local / tau_exp));
    end

    % ---------------------------------------------------------------------
    % ADIABATIC COMPRESSION SCALING
    % ---------------------------------------------------------------------
    % Compression ratio
    CR = B_ext(i) / B_initial;

    % Geometric scaling (radial compression dominates)
    R_s(i) = R_s_initial / sqrt(CR);
    Z_s(i) = Z_s_initial;  % Axial length approximately constant
    V_plasma(i) = pi * R_s(i)^2 * 2*Z_s(i);

    % Density scaling (n ∝ B^2 for high-beta adiabatic compression)
    n_i(i) = n_initial * CR^2;

    % Temperature scaling (T ∝ B^2 for magnetic work)
    % Also include alpha heating during fusion phase
    if phase(i) <= 3
        T_i(i) = T_i_initial * CR^2;
        T_e(i) = T_e_initial * CR^1.5;  % Electrons heat slower
    else
        % During fusion/expansion, add alpha heating effect
        T_i(i) = T_i_initial * CR^2 * (1 + 0.5*(phase(i)==4));  % 50% boost during fusion
        T_e(i) = T_e_initial * CR^1.5 * (1 + 0.3*(phase(i)==4));
    end

    % ---------------------------------------------------------------------
    % KINETIC PARAMETERS
    % ---------------------------------------------------------------------
    % Ion skin depth (inertial length)
    d_i(i) = c / sqrt((n_i(i) * e^2) / (epsilon_0 * m_D));

    % Kinetic parameter S*
    S_star(i) = R_s(i) / d_i(i);

    % Current elongation
    E_current = Z_s(i) / R_s(i);

    % ---------------------------------------------------------------------
    % BETA CALCULATION
    % ---------------------------------------------------------------------
    % Plasma pressure (assuming equal ion and electron temperatures for simplicity)
    p_plasma = n_i(i) * k_B * (T_i(i) + T_e(i)) * keV_to_J / k_B;

    % Magnetic pressure
    p_magnetic = B_ext(i)^2 / (2*mu_0);

    % Beta
    beta(i) = p_plasma / p_magnetic;

    % ---------------------------------------------------------------------
    % FUSION REACTIVITY (D-He3)
    % ---------------------------------------------------------------------
    % Maxwellian-averaged cross section <sigma*v>
    % Parametric fit for D-He3 (simplified Bosch-Hale)
    T_fit = T_i(i);  % keV
    if T_fit < 1
        sigma_v(i) = 0;
    else
        % Approximate fit (good for 10-500 keV range)
        B_G = 31.4;  % Gamow factor for D-He3 (keV^1/2)
        C1 = 5.51e-20;  % Fitting constant (m^3/s)
        sigma_v(i) = C1 * T_fit^(-2/3) * exp(-B_G / T_fit^(1/3));
    end

    % Fusion power density (assuming 50-50 D-He3 mix)
    % P_fus = (n_D * n_He3) * <sigma v> * Q
    % For 50-50 mix: n_D = n_He3 = n/2
    if phase(i) >= 4 && phase(i) <= 4  % Only during fusion phase
        P_fus(i) = (n_i(i)/2) * (n_i(i)/2) * sigma_v(i) * Q_DHe3;  % W/m^3
    else
        P_fus(i) = 0;
    end

    % Cumulative fusion energy
    if i > 1
        E_fus_cumulative(i) = E_fus_cumulative(i-1) + P_fus(i) * V_plasma(i) * dt;
    else
        E_fus_cumulative(i) = 0;
    end

    % ---------------------------------------------------------------------
    % INSTABILITY GROWTH RATES
    % ---------------------------------------------------------------------
    % Alfven speed
    v_A = B_ext(i) / sqrt(mu_0 * n_i(i) * m_D);

    % Tilt mode (n=1) - MHD estimate
    gamma_tilt_MHD(i) = v_A / Z_s(i);

    % Tilt mode - Kinetic reduction
    % Empirical scaling: gamma_kin ~ gamma_MHD * exp(-kappa * S*/E)
    kappa = 0.8;
    S_E_ratio = S_star(i) / E_current;
    gamma_tilt_kinetic(i) = gamma_tilt_MHD(i) * exp(-kappa * S_E_ratio);

    % Rotational mode (n=2) - simplified estimate
    % Assume rotation frequency ~ 10% of ion cyclotron frequency
    omega_ci = e * B_ext(i) / m_D;
    omega_rot = 0.1 * omega_ci;
    gamma_rot(i) = 0.5 * omega_rot;  % Rough estimate

    % ---------------------------------------------------------------------
    % ENERGY ACCOUNTING
    % ---------------------------------------------------------------------
    % Thermal energy
    W_thermal(i) = (3/2) * n_i(i) * V_plasma(i) * (T_i(i) + T_e(i)) * keV_to_J;

    % Magnetic energy (external field energy in plasma volume)
    W_magnetic(i) = (B_ext(i)^2 / (2*mu_0)) * V_plasma(i);

    % Recovered energy (during expansion phase)
    if phase(i) == 5
        % Direct recovery via induction
        % Energy recovered proportional to change in magnetic flux
        W_recovered(i) = eta_recovery * (W_thermal(i) + E_fus_cumulative(i));
    else
        W_recovered(i) = 0;
    end

    % Instantaneous Q-factor
    if E_fus_cumulative(i) > 0
        Q_instantaneous(i) = E_fus_cumulative(i) / W_input_total;
    else
        Q_instantaneous(i) = 0;
    end
end

fprintf('Simulation complete!\n\n');

% =========================================================================
% POST-PROCESSING
% =========================================================================
fprintf('Post-processing results...\n');

% Find peak values
[n_max, idx_n_max] = max(n_i);
[T_max, idx_T_max] = max(T_i);
[B_max_actual, idx_B_max] = max(B_ext);
E_fus_total = E_fus_cumulative(end);
Q_final = Q_instantaneous(end);

% Engineering Q (including recovery efficiency)
if E_fus_total > 0
    Q_eng = eta_recovery * E_fus_total / W_input_total;
else
    Q_eng = 0;
end

fprintf('\n========================================\n');
fprintf('  SIMULATION RESULTS SUMMARY\n');
fprintf('========================================\n\n');
fprintf('Peak Plasma Density:     %.2e m^-3 (at t=%.1f μs)\n', n_max, t(idx_n_max)*1e6);
fprintf('Peak Ion Temperature:    %.1f keV (at t=%.1f μs)\n', T_max, t(idx_T_max)*1e6);
fprintf('Peak Magnetic Field:     %.2f T (at t=%.1f μs)\n', B_max_actual, t(idx_B_max)*1e6);
fprintf('Peak Beta:               %.3f\n', max(beta));

% Add temperature regime warning
if T_max < 50
    fprintf('\n⚠ NOTE: Peak temperature (%.1f keV) is low for D-³He fusion.\n', T_max);
    fprintf('   D-³He requires T > 100 keV for significant reactivity.\n');
    fprintf('   Recommendation: Increase B_max to 20+ T for better performance.\n');
elseif T_max < 100
    fprintf('\n⚠ NOTE: Peak temperature (%.1f keV) is marginal for D-³He.\n', T_max);
    fprintf('   Optimal D-³He fusion occurs at T > 150 keV.\n');
else
    fprintf('\n✓ Temperature regime suitable for D-³He fusion.\n');
end
fprintf('\n');
fprintf('Total Fusion Energy:     %.2f MJ\n', E_fus_total/1e6);
fprintf('Input Energy:            %.2f MJ\n', W_input_total/1e6);
fprintf('Scientific Q:            %.3f\n', Q_final);
fprintf('Engineering Q:           %.3f\n', Q_eng);
fprintf('\n');
if Q_eng > 1
    fprintf('*** NET ENERGY ACHIEVED! ***\n');
    fprintf('Net output: %.2f MJ\n', (eta_recovery*E_fus_total - W_input_total)/1e6);
else
    fprintf('Net energy not yet achieved.\n');
    fprintf('Shortfall: %.2f MJ\n', (W_input_total - eta_recovery*E_fus_total)/1e6);
end
fprintf('\n');

% Instability assessment
tau_pulse = t_total;
gamma_mean = mean(gamma_tilt_kinetic(gamma_tilt_kinetic>0));
if gamma_mean > 0 && ~isinf(gamma_mean)
    tau_tilt_kinetic = 1 / gamma_mean;
else
    tau_tilt_kinetic = Inf;
end

fprintf('Pulse duration:          %.1f ms (%.1f μs)\n', tau_pulse*1e3, tau_pulse*1e6);
if tau_tilt_kinetic < 1e-3
    fprintf('Tilt growth time (kin):  %.2f μs\n', tau_tilt_kinetic*1e6);
else
    fprintf('Tilt growth time (kin):  %.2f ms\n', tau_tilt_kinetic*1e3);
end

if tau_tilt_kinetic > tau_pulse
    fprintf('✓ Instabilities suppressed! (growth time > pulse time)\n');
else
    fprintf('⚠ Warning: Tilt instability may develop during pulse.\n');
end
fprintf('\n');

% =========================================================================
% VISUALIZATION
% =========================================================================
fprintf('Generating visualizations...\n\n');

% Create figure with subplots
figure('Position', [100, 100, 1400, 900], 'Name', 'FRC Fusion Dynamics');

% Define phase boundaries for shading
t_ms = t * 1e3;  % Convert to milliseconds
phase_colors = [0.9 0.9 1.0; 1.0 0.9 0.9; 1.0 1.0 0.9; 1.0 0.8 0.8; 0.9 1.0 0.9];
phase_names = {'Accel', 'Merge', 'Compress', 'Fusion', 'Expand'};

% Function to add phase shading
function add_phase_shading(t_ms, phase, phase_colors)
    hold on;
    y_lim = ylim;
    for p = 1:5
        idx_phase = find(phase == p);
        if ~isempty(idx_phase)
            t_start = t_ms(idx_phase(1));
            t_end = t_ms(idx_phase(end));
            patch([t_start t_end t_end t_start], [y_lim(1) y_lim(1) y_lim(2) y_lim(2)], ...
                  phase_colors(p,:), 'EdgeColor', 'none', 'FaceAlpha', 0.3);
        end
    end
    % Bring lines to front
    set(gca, 'Children', flipud(get(gca, 'Children')));
end

% Subplot 1: Magnetic Field Evolution
subplot(3,3,1);
plot(t_ms, B_ext, 'LineWidth', 2, 'Color', [0 0.4 0.8]);
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('B_{ext} (T)');
title('External Magnetic Field');
grid on;
xlim([0 max(t_ms)]);

% Subplot 2: Density Evolution
subplot(3,3,2);
semilogy(t_ms, n_i, 'LineWidth', 2, 'Color', [0.8 0 0]);
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('Density (m^{-3})');
title('Ion Density (log scale)');
grid on;
xlim([0 max(t_ms)]);

% Subplot 3: Temperature Evolution
subplot(3,3,3);
plot(t_ms, T_i, 'LineWidth', 2, 'Color', [0.8 0.4 0], 'DisplayName', 'T_i');
hold on;
plot(t_ms, T_e, '--', 'LineWidth', 2, 'Color', [0 0.6 0.4], 'DisplayName', 'T_e');
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('Temperature (keV)');
title('Plasma Temperature');
try; legend('Location', 'northeast'); catch; end
grid on;
xlim([0 max(t_ms)]);

% Subplot 4: FRC Geometry
subplot(3,3,4);
plot(t_ms, R_s*100, 'LineWidth', 2, 'Color', [0.6 0 0.6]);
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('R_s (cm)');
title('Separatrix Radius');
grid on;
xlim([0 max(t_ms)]);

% Subplot 5: Beta
subplot(3,3,5);
plot(t_ms, beta, 'LineWidth', 2, 'Color', [0 0.6 0]);
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('\beta');
title('Plasma Beta');
grid on;
xlim([0 max(t_ms)]);
ylim([0 1.2]);

% Subplot 6: Fusion Power Density
subplot(3,3,6);
semilogy(t_ms, P_fus/1e9, 'LineWidth', 2, 'Color', [0.8 0 0.4]);
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('P_{fus} (GW/m^3)');
title('Fusion Power Density (log scale)');
grid on;
xlim([0 max(t_ms)]);

% Subplot 7: Instability Growth Rates
subplot(3,3,7);
semilogy(t_ms, gamma_tilt_MHD, '--', 'LineWidth', 1.5, 'Color', [0.7 0.7 0.7], 'DisplayName', '\gamma_{tilt,MHD}');
hold on;
semilogy(t_ms, gamma_tilt_kinetic, 'LineWidth', 2, 'Color', [0.8 0 0], 'DisplayName', '\gamma_{tilt,kinetic}');
semilogy(t_ms, gamma_rot, 'LineWidth', 2, 'Color', [0 0 0.8], 'DisplayName', '\gamma_{rot}');
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('Growth Rate (s^{-1})');
title('Instability Growth Rates (log scale)');
try; legend('Location', 'northeast'); catch; end
grid on;
xlim([0 max(t_ms)]);

% Subplot 8: Energy Evolution
subplot(3,3,8);
plot(t_ms, W_thermal/1e6, 'LineWidth', 2, 'Color', [0.8 0.4 0], 'DisplayName', 'W_{thermal}');
hold on;
plot(t_ms, E_fus_cumulative/1e6, 'LineWidth', 2, 'Color', [0.8 0 0], 'DisplayName', 'E_{fusion}');
plot(t_ms, W_recovered/1e6, 'LineWidth', 2, 'Color', [0 0.6 0], 'DisplayName', 'W_{recovered}');
plot([0 max(t_ms)], [W_input_total/1e6 W_input_total/1e6], 'k--', 'LineWidth', 1.5, 'DisplayName', 'W_{input}');
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('Energy (MJ)');
title('Energy Evolution');
try; legend('Location', 'northeast'); catch; end
grid on;
xlim([0 max(t_ms)]);

% Subplot 9: Q-factor Evolution
subplot(3,3,9);
plot(t_ms, Q_instantaneous, 'LineWidth', 2, 'Color', [0 0.4 0.8]);
hold on;
plot([0 max(t_ms)], [1 1], 'r--', 'LineWidth', 2, 'DisplayName', 'Q = 1 (Breakeven)');
add_phase_shading(t_ms, phase, phase_colors);
xlabel('Time (ms)');
ylabel('Q');
title('Fusion Gain Q-factor');
try; legend('Location', 'northeast'); catch; end
grid on;
xlim([0 max(t_ms)]);

% Add overall title (compatibility with older Octave versions)
if exist('sgtitle', 'builtin')
    sgtitle('Helion Energy FRC Pulsed Fusion Dynamics - Polaris Simulation', 'FontSize', 14, 'FontWeight', 'bold');
else
    % Alternative for older Octave: add text at top
    annotation('textbox', [0.35 0.96 0.3 0.03], 'String', 'Helion Energy FRC Pulsed Fusion Dynamics - Polaris Simulation', ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 14, 'FontWeight', 'bold');
end

% =========================================================================
% 3D VISUALIZATION OF FRC GEOMETRY
% =========================================================================
fprintf('Generating 3D FRC visualization...\n');

figure('Position', [150, 150, 1200, 500], 'Name', 'FRC 3D Geometry Evolution');

% Select 4 time points for visualization
time_points = [1, round(N_steps*0.3), round(N_steps*0.6), N_steps];
titles_3d = {'Initial (Pre-compression)', 'During Compression', 'Peak Compression', 'Post-expansion'};

for tp = 1:4
    idx = time_points(tp);

    subplot(1, 4, tp);

    % Create FRC torus mesh
    theta = linspace(0, 2*pi, 50);
    phi = linspace(0, 2*pi, 30);

    % Parametric surface (simplified torus with elongation)
    r_minor = R_s(idx);
    z_length = Z_s(idx);

    % Create ellipsoidal FRC shape
    [THETA, PHI] = meshgrid(theta, phi);
    X = r_minor * cos(THETA) .* (1 + 0.3*cos(PHI));
    Y = r_minor * sin(THETA) .* (1 + 0.3*cos(PHI));
    Z = z_length * sin(PHI);

    % Color by density (normalized)
    C = ones(size(X)) * n_i(idx) / max(n_i);

    % Plot surface
    surf(X, Y, Z, C, 'EdgeColor', 'none', 'FaceAlpha', 0.8);
    colormap('hot');

    % Add field lines (simplified)
    hold on;
    z_line = linspace(-z_length, z_length, 20);
    r_line = r_minor * ones(size(z_line)) * 1.5;
    x_line = r_line;
    y_line = zeros(size(z_line));
    plot3(x_line, y_line, z_line, 'b-', 'LineWidth', 2);
    plot3(-x_line, y_line, z_line, 'b-', 'LineWidth', 2);

    xlabel('X (m)');
    ylabel('Y (m)');
    zlabel('Z (m)');
    title(sprintf('%s\nt=%.1fμs, n=%.1e', titles_3d{tp}, t(idx)*1e6, n_i(idx)));
    axis equal;
    grid on;
    view(45, 20);
    xlim([-1 1]);
    ylim([-1 1]);
    zlim([-1.5 1.5]);
end

% Add title (compatibility)
if exist('sgtitle', 'builtin')
    sgtitle('FRC Plasma Geometry Evolution (Color = Relative Density)', 'FontSize', 14, 'FontWeight', 'bold');
else
    annotation('textbox', [0.35 0.96 0.3 0.03], 'String', 'FRC Plasma Geometry Evolution (Color = Relative Density)', ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 14, 'FontWeight', 'bold');
end

% =========================================================================
% PARAMETER SPACE EXPLORATION
% =========================================================================
fprintf('Generating parameter space exploration...\n');

figure('Position', [200, 200, 1200, 800], 'Name', 'Parameter Space Exploration');

% Explore B_max vs T_max and Q
B_scan = linspace(10, 25, 30);
n_B = length(B_scan);
T_peak_scan = zeros(1, n_B);
Q_scan = zeros(1, n_B);
n_peak_scan = zeros(1, n_B);

for ib = 1:n_B
    B_test = B_scan(ib);
    CR_test = B_test / B_initial;

    % Adiabatic scaling
    n_peak_scan(ib) = n_initial * CR_test^2;
    T_peak_scan(ib) = T_i_initial * CR_test^2;

    % Fusion reactivity estimate
    T_fit = T_peak_scan(ib);
    if T_fit >= 1
        B_G = 31.4;
        C1 = 5.51e-20;
        sigma_v_test = C1 * T_fit^(-2/3) * exp(-B_G / T_fit^(1/3));
    else
        sigma_v_test = 0;
    end

    % Fusion energy (rough estimate)
    V_test = V_plasma_initial / CR_test;
    E_fus_test = (n_peak_scan(ib)/2) * (n_peak_scan(ib)/2) * sigma_v_test * Q_DHe3 * V_test * t_fusion;

    % Q-factor
    Q_scan(ib) = E_fus_test / W_input_total;
end

% Subplot 1: Temperature vs B_max
subplot(2,2,1);
plot(B_scan, T_peak_scan, 'LineWidth', 2, 'Color', [0.8 0.4 0]);
hold on;
plot(B_max, T_max, 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'MarkerFaceColor', 'r');
xlabel('Peak Magnetic Field (T)');
ylabel('Peak Temperature (keV)');
title('Temperature Scaling with B_{max}');
grid on;
try; legend('Scaling curve', 'Current design', 'Location', 'northeast'); catch; end

% Subplot 2: Density vs B_max
subplot(2,2,2);
semilogy(B_scan, n_peak_scan, 'LineWidth', 2, 'Color', [0.8 0 0]);
hold on;
semilogy(B_max, n_max, 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'MarkerFaceColor', 'r');
xlabel('Peak Magnetic Field (T)');
ylabel('Peak Density (m^{-3})');
title('Density Scaling with B_{max}');
grid on;
try; legend('Scaling curve', 'Current design', 'Location', 'northeast'); catch; end

% Subplot 3: Q-factor vs B_max
subplot(2,2,3);
plot(B_scan, Q_scan, 'LineWidth', 2, 'Color', [0 0.4 0.8]);
hold on;
plot(B_max, Q_final, 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'MarkerFaceColor', 'r');
plot([min(B_scan) max(B_scan)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Peak Magnetic Field (T)');
ylabel('Q-factor');
title('Fusion Gain vs B_{max}');
grid on;
try; legend('Scaling curve', 'Current design', 'Breakeven', 'Location', 'northeast'); catch; end

% Subplot 4: 2D Parameter space (B_max vs n_initial)
n_init_scan = logspace(19, 21, 20);
[B_grid, n_init_grid] = meshgrid(B_scan, n_init_scan);
Q_grid = zeros(size(B_grid));

for ib = 1:length(B_scan)
    for in = 1:length(n_init_scan)
        B_test = B_grid(in, ib);
        n_init_test = n_init_grid(in, ib);
        CR_test = B_test / B_initial;

        n_peak_test = n_init_test * CR_test^2;
        T_peak_test = T_i_initial * CR_test^2;

        if T_peak_test >= 1
            B_G = 31.4;
            C1 = 5.51e-20;
            sigma_v_test = C1 * T_peak_test^(-2/3) * exp(-B_G / T_peak_test^(1/3));
        else
            sigma_v_test = 0;
        end

        V_test = V_plasma_initial / CR_test;
        E_fus_test = (n_peak_test/2) * (n_peak_test/2) * sigma_v_test * Q_DHe3 * V_test * t_fusion;
        Q_grid(in, ib) = E_fus_test / W_input_total;
    end
end

subplot(2,2,4);
contourf(B_grid, n_init_grid, Q_grid, 20);
colorbar;
hold on;
h1 = contour(B_grid, n_init_grid, Q_grid, [1 1], 'r-', 'LineWidth', 3);
h2 = plot(B_max, n_initial, 'ro', 'MarkerSize', 10, 'LineWidth', 2, 'MarkerFaceColor', 'r');
xlabel('Peak Magnetic Field (T)');
ylabel('Initial Density (m^{-3})');
title('Q-factor Parameter Space');
set(gca, 'YScale', 'log');
grid on;
try
    legend([h1 h2], 'Q=1 contour', 'Current design', 'Location', 'northeast');
catch
    % Legend may fail in some Octave versions, skip it
end

% Add title (compatibility)
if exist('sgtitle', 'builtin')
    sgtitle('Parameter Space Exploration for Fusion Performance', 'FontSize', 14, 'FontWeight', 'bold');
else
    annotation('textbox', [0.35 0.96 0.3 0.03], 'String', 'Parameter Space Exploration for Fusion Performance', ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 14, 'FontWeight', 'bold');
end

% =========================================================================
% PHASE SPACE DIAGRAM
% =========================================================================
fprintf('Generating phase space diagram...\n');

figure('Position', [250, 250, 1000, 800], 'Name', 'FRC Phase Space');

% Subplot 1: n-T phase space
subplot(2,2,1);
scatter(T_i, n_i, 30, t_ms, 'filled');
colorbar;
xlabel('Temperature (keV)');
ylabel('Density (m^{-3})');
title('n-T Phase Space (Color = Time)');
set(gca, 'YScale', 'log');
grid on;
colormap('jet');

% Add Lawson criterion contours
T_lawson = logspace(0, 3, 50);
nTtau_DHe3 = 5e22;  % m^-3 keV s for D-He3
tau_required = nTtau_DHe3 ./ T_lawson;
n_lawson_1ms = nTtau_DHe3 ./ (T_lawson * 1e-3);
n_lawson_100us = nTtau_DHe3 ./ (T_lawson * 100e-6);

hold on;
plot(T_lawson, n_lawson_1ms, 'r--', 'LineWidth', 2, 'DisplayName', '\tau=1ms');
plot(T_lawson, n_lawson_100us, 'r:', 'LineWidth', 2, 'DisplayName', '\tau=100μs');
try
    legend('Location', 'northeast');
catch
    % Legend may fail in some Octave versions, skip it
end

% Subplot 2: B-beta phase space
subplot(2,2,2);
scatter(B_ext, beta, 30, t_ms, 'filled');
colorbar;
xlabel('Magnetic Field (T)');
ylabel('\beta');
title('B-\beta Phase Space (Color = Time)');
grid on;
colormap('jet');

% Subplot 3: Fusion power vs temperature
subplot(2,2,3);
scatter(T_i(P_fus>0), P_fus(P_fus>0)/1e9, 50, t_ms(P_fus>0), 'filled');
colorbar;
xlabel('Temperature (keV)');
ylabel('Fusion Power Density (GW/m^3)');
title('Fusion Power vs Temperature');
set(gca, 'YScale', 'log');
grid on;
colormap('jet');

% Subplot 4: Q evolution in phase space
subplot(2,2,4);
plot(t_ms, Q_instantaneous, 'LineWidth', 3);
hold on;
plot([0 max(t_ms)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Time (ms)');
ylabel('Q-factor');
title('Fusion Gain Evolution');
grid on;
xlim([0 max(t_ms)]);

% Add title (compatibility)
if exist('sgtitle', 'builtin')
    sgtitle('FRC Phase Space Dynamics', 'FontSize', 14, 'FontWeight', 'bold');
else
    annotation('textbox', [0.35 0.96 0.3 0.03], 'String', 'FRC Phase Space Dynamics', ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 14, 'FontWeight', 'bold');
end

% =========================================================================
% FINAL SUMMARY
% =========================================================================
fprintf('\n========================================\n');
fprintf('  SIMULATION COMPLETE\n');
fprintf('========================================\n\n');
fprintf('All visualizations generated successfully.\n');
fprintf('Figures:\n');
fprintf('  1. FRC Fusion Dynamics (9 subplots)\n');
fprintf('  2. FRC 3D Geometry Evolution\n');
fprintf('  3. Parameter Space Exploration\n');
fprintf('  4. Phase Space Diagrams\n');
fprintf('\n');
fprintf('Key findings:\n');
if Q_eng > 1
    fprintf('  ✓ Net energy achieved (Q_eng = %.3f)\n', Q_eng);
else
    fprintf('  ✗ Net energy not achieved (Q_eng = %.3f)\n', Q_eng);
end
if tau_tilt_kinetic > tau_pulse
    fprintf('  ✓ Instabilities suppressed\n');
else
    fprintf('  ✗ Instability risk present\n');
end
fprintf('  • Peak temperature: %.1f keV\n', T_max);
fprintf('  • Peak density: %.2e m^-3\n', n_max);
fprintf('  • Peak beta: %.3f\n', max(beta));
fprintf('\n');
fprintf('Simulation ready for parameter exploration!\n');
fprintf('Modify machine parameters and re-run to explore design space.\n');
fprintf('\n========================================\n');

% Save results
fprintf('\nSaving results to file...\n');
save('frc_simulation_results.mat', 't', 'B_ext', 'n_i', 'T_i', 'T_e', ...
     'R_s', 'beta', 'P_fus', 'E_fus_cumulative', 'Q_instantaneous', ...
     'gamma_tilt_kinetic', 'phase', 'W_thermal', 'W_recovered', ...
     'Q_final', 'Q_eng', 'n_max', 'T_max');
fprintf('Results saved to: frc_simulation_results.mat\n');
fprintf('\n========================================\n');
fprintf('  FIGURES ARE OPEN\n');
fprintf('========================================\n');
fprintf('4 figure windows are now displayed.\n');
fprintf('They will stay open until you:\n');
fprintf('  - Close them manually (X button)\n');
fprintf('  - Type "close all" in Octave\n');
fprintf('  - Exit Octave\n');
fprintf('\nPress ENTER to return to Octave prompt...\n');
input('', 's');  % Wait for user to press Enter
fprintf('\nDone! Figures remain open.\n');
