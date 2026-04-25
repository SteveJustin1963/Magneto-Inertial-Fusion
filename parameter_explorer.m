% =========================================================================
% PARAMETER SPACE EXPLORER FOR FRC FUSION
% =========================================================================
% Systematic exploration of key parameters affecting fusion performance
%
% This script performs multi-parameter sweeps to find optimal operating
% conditions for net energy production (Q > 1)
%
% Version: 1.0
% =========================================================================

clear all;
close all;
clc;

fprintf('========================================\n');
fprintf('  FRC PARAMETER SPACE EXPLORER\n');
fprintf('========================================\n\n');

% =========================================================================
% CONSTANTS (same as main simulation)
% =========================================================================
e = 1.602e-19;
m_p = 1.673e-27;
m_D = 2.014 * m_p;
mu_0 = 4*pi*1e-7;
epsilon_0 = 8.854e-12;
c = 2.998e8;
keV_to_J = 1.602e-16;
Q_DHe3 = 18.3e6 * 1.602e-19;

% =========================================================================
% BASELINE PARAMETERS
% =========================================================================
baseline = struct();
baseline.R_s = 0.5;
baseline.E = 6.0;
baseline.n_initial = 1e20;
baseline.T_i_initial = 1.0;
baseline.B_initial = 3.0;
baseline.B_max = 15.0;
baseline.W_input = 100e6;
baseline.eta_recovery = 0.93;
baseline.t_fusion = 200e-6;
baseline.V_plasma_initial = pi * baseline.R_s^2 * 2*baseline.E*baseline.R_s;

fprintf('Baseline parameters loaded.\n');
fprintf('Starting parameter sweeps...\n\n');

% =========================================================================
% SWEEP 1: MAGNETIC FIELD (B_max)
% =========================================================================
fprintf('Sweep 1: Peak magnetic field (B_max)\n');

B_max_range = linspace(15, 35, 40);  % Extended range for Q > 0
n_B = length(B_max_range);

Q_vs_B = zeros(1, n_B);
T_vs_B = zeros(1, n_B);
n_vs_B = zeros(1, n_B);
P_vs_B = zeros(1, n_B);

for i = 1:n_B
    params = baseline;
    params.B_max = B_max_range(i);

    result = simulate_frc_simple(params);

    Q_vs_B(i) = result.Q;
    T_vs_B(i) = result.T_peak;
    n_vs_B(i) = result.n_peak;
    P_vs_B(i) = result.P_fus_avg;
end

fprintf('  Complete. Q range: %.3f to %.3f\n\n', min(Q_vs_B), max(Q_vs_B));

% =========================================================================
% SWEEP 2: INITIAL DENSITY
% =========================================================================
fprintf('Sweep 2: Initial plasma density (n_initial)\n');

n_initial_range = logspace(19, 21, 40);
n_n = length(n_initial_range);

Q_vs_n = zeros(1, n_n);
T_vs_n = zeros(1, n_n);

for i = 1:n_n
    params = baseline;
    params.n_initial = n_initial_range(i);

    result = simulate_frc_simple(params);

    Q_vs_n(i) = result.Q;
    T_vs_n(i) = result.T_peak;
end

fprintf('  Complete. Q range: %.3f to %.3f\n\n', min(Q_vs_n), max(Q_vs_n));

% =========================================================================
% SWEEP 3: FRC SIZE (R_s)
% =========================================================================
fprintf('Sweep 3: Separatrix radius (R_s)\n');

R_s_range = linspace(0.3, 1.0, 40);
n_R = length(R_s_range);

Q_vs_R = zeros(1, n_R);
tau_conf_vs_R = zeros(1, n_R);

for i = 1:n_R
    params = baseline;
    params.R_s = R_s_range(i);
    params.V_plasma_initial = pi * params.R_s^2 * 2*params.E*params.R_s;

    result = simulate_frc_simple(params);

    Q_vs_R(i) = result.Q;
    tau_conf_vs_R(i) = result.tau_conf;
end

fprintf('  Complete. Q range: %.3f to %.3f\n\n', min(Q_vs_R), max(Q_vs_R));

% =========================================================================
% SWEEP 4: ELONGATION (E)
% =========================================================================
fprintf('Sweep 4: FRC elongation (E)\n');

E_range = linspace(3, 12, 40);
n_E = length(E_range);

Q_vs_E = zeros(1, n_E);
S_E_vs_E = zeros(1, n_E);

for i = 1:n_E
    params = baseline;
    params.E = E_range(i);

    result = simulate_frc_simple(params);

    Q_vs_E(i) = result.Q;
    S_E_vs_E(i) = result.S_E_ratio;
end

fprintf('  Complete. Q range: %.3f to %.3f\n\n', min(Q_vs_E), max(Q_vs_E));

% =========================================================================
% 2D SWEEP: B_max vs n_initial
% =========================================================================
fprintf('2D Sweep: B_max vs n_initial (this may take a minute...)\n');

B_2d = linspace(15, 30, 25);  % Extended for better Q range
n_2d = logspace(19, 21, 25);

[B_grid, n_grid] = meshgrid(B_2d, n_2d);
Q_grid = zeros(size(B_grid));

for i = 1:size(B_grid, 1)
    for j = 1:size(B_grid, 2)
        params = baseline;
        params.B_max = B_grid(i,j);
        params.n_initial = n_grid(i,j);

        result = simulate_frc_simple(params);
        Q_grid(i,j) = result.Q;
    end
    if mod(i, 5) == 0
        fprintf('  Progress: %d%%\n', round(100*i/size(B_grid,1)));
    end
end

fprintf('  Complete.\n\n');

% =========================================================================
% VISUALIZATION
% =========================================================================
fprintf('Generating visualization...\n');

figure('Position', [100, 100, 1400, 1000], 'Name', 'Parameter Space Exploration Results');

% Subplot 1: Q vs B_max
subplot(3,3,1);
plot(B_max_range, Q_vs_B, 'LineWidth', 2.5, 'Color', [0 0.4 0.8]);
hold on;
plot([min(B_max_range) max(B_max_range)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Peak Magnetic Field B_{max} (T)');
ylabel('Q-factor');
title('Fusion Gain vs B_{max}');
grid on;
legend('Q(B_{max})', 'Breakeven', 'Location', 'best');

% Subplot 2: T and n vs B_max (dual y-axis - compatible version)
subplot(3,3,2);
[ax, h1, h2] = plotyy(B_max_range, T_vs_B, B_max_range, n_vs_B, @plot, @semilogy);
set(h1, 'LineWidth', 2.5, 'Color', [0 0.4 0.8]);
set(h2, 'LineWidth', 2.5, 'Color', [0.8 0 0]);
ylabel(ax(1), 'Temperature (keV)');
ylabel(ax(2), 'Density (m^{-3})');
xlabel('Peak Magnetic Field B_{max} (T)');
title('T and n vs B_{max}');
grid on;

% Subplot 3: Fusion power vs B_max
subplot(3,3,3);
semilogy(B_max_range, P_vs_B/1e9, 'LineWidth', 2.5, 'Color', [0.8 0 0]);
xlabel('Peak Magnetic Field B_{max} (T)');
ylabel('Fusion Power Density (GW/m^3)');
title('Fusion Power vs B_{max}');
grid on;

% Subplot 4: Q vs n_initial
subplot(3,3,4);
semilogx(n_initial_range, Q_vs_n, 'LineWidth', 2.5, 'Color', [0 0.6 0]);
hold on;
semilogx([min(n_initial_range) max(n_initial_range)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Initial Density n_{initial} (m^{-3})');
ylabel('Q-factor');
title('Fusion Gain vs Initial Density');
grid on;

% Subplot 5: Q vs R_s
subplot(3,3,5);
plot(R_s_range, Q_vs_R, 'LineWidth', 2.5, 'Color', [0.6 0 0.6]);
hold on;
plot([min(R_s_range) max(R_s_range)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Separatrix Radius R_s (m)');
ylabel('Q-factor');
title('Fusion Gain vs FRC Size');
grid on;

% Subplot 6: Confinement time vs R_s
subplot(3,3,6);
plot(R_s_range, tau_conf_vs_R*1e6, 'LineWidth', 2.5, 'Color', [0.8 0.4 0]);
xlabel('Separatrix Radius R_s (m)');
ylabel('Confinement Time (\mus)');
title('Confinement Scaling');
grid on;

% Subplot 7: Q vs Elongation
subplot(3,3,7);
plot(E_range, Q_vs_E, 'LineWidth', 2.5, 'Color', [0 0.4 0.4]);
hold on;
plot([min(E_range) max(E_range)], [1 1], 'r--', 'LineWidth', 2);
xlabel('Elongation E = Z_s/R_s');
ylabel('Q-factor');
title('Fusion Gain vs Elongation');
grid on;

% Subplot 8: S*/E vs Elongation (stability)
subplot(3,3,8);
plot(E_range, S_E_vs_E, 'LineWidth', 2.5, 'Color', [0.4 0 0.8]);
hold on;
plot([min(E_range) max(E_range)], [3 3], 'r--', 'LineWidth', 2);
xlabel('Elongation E = Z_s/R_s');
ylabel('S*/E (stability parameter)');
title('Kinetic Stability Parameter');
grid on;
legend('S*/E', 'Stability threshold', 'Location', 'best');
ylim([0 6]);

% Subplot 9: 2D contour plot
subplot(3,3,9);
contourf(B_grid, n_grid, Q_grid, 20);
colorbar;
hold on;
[C, h] = contour(B_grid, n_grid, Q_grid, [0.5 1.0 1.5 2.0], 'LineWidth', 2, 'LineColor', 'k');
clabel(C, h, 'FontSize', 10, 'Color', 'k');
plot(baseline.B_max, baseline.n_initial, 'r*', 'MarkerSize', 15, 'LineWidth', 3);
xlabel('Peak Magnetic Field B_{max} (T)');
ylabel('Initial Density n_{initial} (m^{-3})');
title('Q-factor Contour Map');
set(gca, 'YScale', 'log');
grid on;

% Add title (compatibility with older Octave versions)
if exist('sgtitle', 'builtin')
    sgtitle('FRC Parameter Space Exploration for Net Energy', 'FontSize', 14, 'FontWeight', 'bold');
else
    annotation('textbox', [0.35 0.96 0.3 0.03], 'String', 'FRC Parameter Space Exploration for Net Energy', ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', 'FontSize', 14, 'FontWeight', 'bold');
end

% =========================================================================
% OPTIMIZATION: Find minimum B_max for Q > 1
% =========================================================================
fprintf('\n========================================\n');
fprintf('  OPTIMIZATION RESULTS\n');
fprintf('========================================\n\n');

% Find B_max for Q = 1
idx_Q1 = find(Q_vs_B >= 1, 1, 'first');
if ~isempty(idx_Q1)
    B_min_Q1 = B_max_range(idx_Q1);
    fprintf('Minimum B_max for Q > 1:  %.2f T\n', B_min_Q1);
else
    fprintf('Q > 1 not achieved in B_max range tested.\n');
    fprintf('Try increasing B_max beyond %.1f T\n', max(B_max_range));
end

% Find optimal n_initial
[Q_max_n, idx_max_n] = max(Q_vs_n);
n_optimal = n_initial_range(idx_max_n);
fprintf('Optimal n_initial:        %.2e m^-3 (Q = %.3f)\n', n_optimal, Q_max_n);

% Find optimal R_s
[Q_max_R, idx_max_R] = max(Q_vs_R);
R_optimal = R_s_range(idx_max_R);
fprintf('Optimal R_s:              %.2f m (Q = %.3f)\n', R_optimal, Q_max_R);

% Find optimal E
[Q_max_E, idx_max_E] = max(Q_vs_E);
E_optimal = E_range(idx_max_E);
fprintf('Optimal Elongation E:     %.1f (Q = %.3f)\n', E_optimal, Q_max_E);

% Overall maximum Q
Q_max_overall = max(Q_grid(:));
[row, col] = find(Q_grid == Q_max_overall, 1);
B_max_optimal = B_grid(row, col);
n_initial_optimal = n_grid(row, col);
fprintf('\nMaximum Q achieved:       %.3f\n', Q_max_overall);
fprintf('  at B_max = %.2f T, n_initial = %.2e m^-3\n', B_max_optimal, n_initial_optimal);

fprintf('\n========================================\n');
fprintf('Exploration complete!\n');
fprintf('See figure for detailed results.\n');
fprintf('========================================\n\n');

% Keep figures open
fprintf('Figure window is now displayed.\n');
fprintf('It will stay open until you:\n');
fprintf('  - Close it manually (X button)\n');
fprintf('  - Type "close all" in Octave\n');
fprintf('  - Exit Octave\n');
fprintf('\nPress ENTER to return to Octave prompt...\n');
input('', 's');  % Wait for user to press Enter
fprintf('\nDone! Figure remains open.\n\n');

% Note: Helper function simulate_frc_simple is in separate file:
%       simulate_frc_simple.m
