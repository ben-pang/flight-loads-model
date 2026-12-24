function p = wing_params()
%WING_PARAMS One half-wing, A350-1000 class. SI units.
% PUBLIC values come from the sources listed in docs/inputs.md.
% ESTIMATE values are assumptions made for this project, not Airbus data.

% Aircraft
p.mtow   = 322000;  % maximum take-off mass [kg]                    PUBLIC
p.span   = 64.75;   % wing span [m]                                 PUBLIC
p.S      = 464.3;   % wing area [m^2]                               PUBLIC (secondary)
p.sweep  = 31.9;    % sweep, applied to the elastic axis [deg]      PUBLIC (secondary)

% Geometry: straight taper with the same span and area
p.lambda = 0.2;     % tip chord / root chord [-]                    ESTIMATE
p.L      = p.span/2 / cosd(p.sweep);           % length along elastic axis [m]
p.c0     = 2*p.S / (p.span*(1 + p.lambda));    % chord at the centreline [m]

% Structure
p.tc     = 0.12;    % box depth / chord [-]                         ESTIMATE
p.strain = 3.0e-3;  % allowed strain at limit load [-]              ESTIMATE
p.EI0    = 1.2e10;  % root bending stiffness [N m^2]                ESTIMATE, from size_box
p.GJ0    = 6.0e9;   % root torsional stiffness [N m^2]              ESTIMATE, 0.5*EI0
p.m0     = 1120;    % root mass per length [kg/m]; 17.7 t per side  ESTIMATE
p.e_c    = 0.05;    % c.g. aft of elastic axis / chord [-]          ESTIMATE
p.r_c    = 0.25;    % radius of gyration about the c.g. / chord [-] ESTIMATE

% Fuel (0 = empty tank)
p.fuel.mass = 0;    % fuel in this wing tank [kg]; full = p.fuel.full
p.fuel.full = 23108; % usable wing tank fuel per side [kg]          PUBLIC
p.fuel.eta  = 0.7;  % tank runs from root to this span fraction [-] ESTIMATE

% Engine, nacelle and pylon (0 = not fitted)
p.eng.mass = 0;     % [kg]; fitted = p.eng.full
p.eng.full = 11000; % 7549 kg dry engine is public; the rest is an  ESTIMATE
p.eng.eta  = 0.325; % span fraction [-]                             ESTIMATE
p.eng.e    = -4.5;  % c.g. aft of elastic axis [m]; negative = fwd  ESTIMATE
p.eng.Icg  = 30000; % pitch inertia about its own c.g. [kg m^2]     ESTIMATE

p.N = 40;           % elements; keep a multiple of 40 so that the engine
                    % and tank end fall on nodes
end
