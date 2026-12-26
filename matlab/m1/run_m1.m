% RUN_M1 First five frequencies for three loadings of the wing
p = wing_params();

% Case 1: bare wing
[K, M] = assemble_wing(p);
f1 = solve_modes(K, M, 4:size(K,1));

% Case 2: add the engine
p.eng.mass = p.eng.full ;
[K, M] = assemble_wing(p);
f2 = solve_modes(K, M, 4:size(K,1)) ;

% Case 3: add full fuel as well
p.fuel.mass = p.fuel.full ;
[K, M] = assemble_wing(p);
f3 = solve_modes(K, M, 4:size(K,1)) ;

table((1:5)', f1(1:5), f2(1:5), f3(1:5), ...
    'VariableNames', {'Mode','Bare','Engine','EngineFuel'})