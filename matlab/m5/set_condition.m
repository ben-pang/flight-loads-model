function [p, a] = set_condition(c)
%SET_CONDITION Wing and air for one flight condition. (Given.)
p = wing_params();
p.mtow = c.mass;                  % used everywhere as the aircraft's mass
p.fuel.mass = c.fuel;  p.eng.mass = p.eng.full;
a = aero_params(p);
a.V = c.V;  a.q = 0.5*1.225*c.V^2;
end
