function a = aero_params(p)
%AERO_PARAMS Flight condition and simple aerodynamics for the 2.5 g pull-up.
% ESTIMATE values are assumptions made for this project, not Airbus data.
a.g   = 9.81;       % gravity [m/s^2]
a.n   = 2.5;        % load factor [-]                    CS 25.337 minimum
a.V   = 170;        % equivalent airspeed [m/s]          ESTIMATE
a.q   = 0.5*1.225*a.V^2;                   % dynamic pressure [Pa]

AR    = p.span^2 / p.S;                    % aspect ratio [-]
a.cla = 2*pi*AR / (2 + sqrt(4 + AR^2*(1 + tand(p.sweep)^2)));
                    % lift curve slope [1/rad], swept wing, no compressibility
a.x_ac = 0.25;      % lift acts here / chord [-]         thin aerofoil theory
a.x_ea = 0.40;      % elastic axis / chord [-]           ESTIMATE
a.cm0  = -0.10;     % pitching moment coefficient [-]    ESTIMATE

a.CL  = a.n*p.mtow*a.g / (a.q*p.S);        % lift coefficient needed [-]
end
