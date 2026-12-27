function g = gust_params()
%GUST_PARAMS Inputs for the 1-cos gust, CS 25.341, at sea level.
g.Uref = 17.07;                 % reference gust velocity [m/s]   CS 25.341
R1  = 236/322;                  % max landing / max take-off mass  PUBLIC
R2  = 223/322;                  % max zero fuel / max take-off mass PUBLIC
Zmo = 41450*0.3048;             % max operating altitude [m]       PUBLIC
Fgz = 1 - Zmo/76200;
Fgm = sqrt(R2 * tan(pi*R1/4));
g.Fg = 0.5*(Fgz + Fgm);         % flight profile alleviation factor [-]
end
