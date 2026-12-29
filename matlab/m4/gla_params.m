function d = gla_params()
%GLA_PARAMS Aileron, actuator and sensor for gust load alleviation.
% All values are ESTIMATES made for this project, not A350 data.
d.eta = [0.70 0.95];    % aileron from / to, fraction of the wing length [-]
E  = 0.25;              % aileron chord / wing chord [-]
% Thin aerofoil theory for a hinged flap
th = acos(2*E - 1);
d.tau = 1 - (th - sin(th))/pi;          % lift effectiveness, 0.61 [-]
d.cm  = -0.5*sin(th)*(1 - cos(th));     % moment about 1/4 chord [1/rad]
d.lag  = 0.05;          % actuator lag [s]
d.lim  = deg2rad(20);   % largest aileron angle [rad]
d.rate = deg2rad(40);   % fastest aileron movement [rad/s]
d.lead = 25;            % sensor ahead of the wing root [m]
end
