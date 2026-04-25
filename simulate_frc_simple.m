function result = simulate_frc_simple(params)
    % SIMULATE_FRC_SIMPLE - Simplified FRC fusion calculation for parameter sweeps
    %
    % Inputs:
    %   params - structure with fields:
    %     .R_s - separatrix radius (m)
    %     .E - elongation
    %     .n_initial - initial density (m^-3)
    %     .T_i_initial - initial ion temperature (keV)
    %     .B_initial - initial magnetic field (T)
    %     .B_max - peak magnetic field (T)
    %     .W_input - input energy (J)
    %     .eta_recovery - recovery efficiency
    %     .t_fusion - fusion burn time (s)
    %     .V_plasma_initial - initial plasma volume (m^3)
    %
    % Outputs:
    %   result - structure with fields:
    %     .Q - scientific Q-factor
    %     .Q_eng - engineering Q-factor
    %     .n_peak - peak density (m^-3)
    %     .T_peak - peak temperature (keV)
    %     .P_fus_avg - average fusion power density (W/m^3)
    %     .E_fus - total fusion energy (J)
    %     .S_E_ratio - stability parameter S*/E
    %     .tau_conf - confinement time (s)

    % Constants
    e = 1.602e-19;
    m_p = 1.673e-27;
    m_D = 2.014 * m_p;
    mu_0 = 4*pi*1e-7;
    epsilon_0 = 8.854e-12;
    c = 2.998e8;
    keV_to_J = 1.602e-16;
    Q_DHe3 = 18.3e6 * 1.602e-19;

    % Compression ratio
    CR = params.B_max / params.B_initial;

    % Compressed parameters (adiabatic scaling)
    n_peak = params.n_initial * CR^2;
    T_peak = params.T_i_initial * CR^2;
    R_s_compressed = params.R_s / sqrt(CR);
    V_compressed = params.V_plasma_initial / CR;

    % D-He3 fusion reactivity (Bosch-Hale parametric fit)
    if T_peak >= 1
        B_G = 31.4;  % Gamow factor (keV^1/3)
        C1 = 5.51e-20;  % Fitting constant (m^3/s)
        sigma_v = C1 * T_peak^(-2/3) * exp(-B_G / T_peak^(1/3));
    else
        sigma_v = 0;
    end

    % Fusion energy (assuming 50-50 D-He3 mix)
    E_fus = (n_peak/2) * (n_peak/2) * sigma_v * Q_DHe3 * V_compressed * params.t_fusion;

    % Q-factors
    Q = E_fus / params.W_input;
    Q_eng = params.eta_recovery * Q;

    % Average fusion power density
    if V_compressed > 0 && params.t_fusion > 0
        P_fus_avg = E_fus / (params.t_fusion * V_compressed);
    else
        P_fus_avg = 0;
    end

    % Kinetic parameters for stability assessment
    d_i = c / sqrt((n_peak * e^2) / (epsilon_0 * m_D));  % Ion skin depth
    S_star = R_s_compressed / d_i;  % Kinetic parameter
    E_elong = params.E;  % Elongation
    S_E_ratio = S_star / E_elong;  % Stability metric

    % Confinement time estimate (empirical FRC scaling)
    v_th_i = sqrt(2 * T_peak * keV_to_J / m_D);  % Ion thermal velocity
    tau_conf = 0.3 * R_s_compressed^1.5 / v_th_i;

    % Package results into structure
    result = struct();
    result.Q = Q;
    result.Q_eng = Q_eng;
    result.n_peak = n_peak;
    result.T_peak = T_peak;
    result.P_fus_avg = P_fus_avg;
    result.E_fus = E_fus;
    result.S_E_ratio = S_E_ratio;
    result.tau_conf = tau_conf;
end
