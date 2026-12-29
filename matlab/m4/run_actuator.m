function [delta, t] = run_actuator(command, T)
%RUN_ACTUATOR Run actuator.slx for a sudden, constant command. (Given.)
% command  aileron angle asked for [deg]    T  how long to run [s]
% delta    aileron angle [deg]              t  time [s]
in = Simulink.SimulationInput('actuator');
in = in.setVariable('cmd', [0, deg2rad(command); T, deg2rad(command)]);
in = in.setVariable('d', gla_params());
in = in.setModelParameter('StopTime', num2str(T), 'MaxStep', '0.001');
out = sim(in);
t = out.delta.Time;
delta = rad2deg(squeeze(out.delta.Data));
end
