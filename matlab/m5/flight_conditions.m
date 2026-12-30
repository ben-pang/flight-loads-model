function c = flight_conditions()
%FLIGHT_CONDITIONS The nine flight conditions: 3 weights x 3 speeds.
% name  mass [kg]  fuel in each wing tank [kg]
weight = {'A', 322000, 23108;     % maximum take-off mass, wing tanks full
          'B', 322000, 10300;     % same mass, least possible wing fuel
          'C', 223000, 0};        % maximum zero fuel mass
speeds = [130 150 170];           % equivalent airspeed [m/s]
k = 0;
for i = 1:size(weight, 1)
    for V = speeds
        k = k + 1;
        c(k).weight = weight{i,1};  c(k).mass = weight{i,2};
        c(k).fuel   = weight{i,3};  c(k).V    = V;
    end
end
end
