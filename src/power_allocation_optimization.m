function result = power_allocation_optimization(Pref, windSpeed)
%POWER_ALLOCATION_OPTIMIZATION Particle-swarm entry used in the project.
%   The public repository excludes the original large MAT data. Pass the
%   time-by-turbine Pref and windSpeed matrices loaded from an authorized
%   local copy of the competition data.

    arguments
        Pref (:,:) double {mustBeFinite, mustBeReal}
        windSpeed (:,:) double {mustBeFinite, mustBeReal}
    end

    if ~isequal(size(Pref), size(windSpeed))
        error('power_allocation_optimization:ShapeMismatch', ...
            'Pref and windSpeed must have the same shape.');
    end

    numVariables = size(Pref, 1);
    lowerBounds = -ones(numVariables, 1);
    upperBounds = ones(numVariables, 1);
    objective = @(x) fatigue_objective(x, Pref, windSpeed);
    options = optimoptions('particleswarm', ...
        'PlotFcn', 'pswplotbestf', ...
        'MaxStallIterations', 50);

    [coefficients, value, exitFlag, output] = particleswarm( ...
        objective, numVariables, lowerBounds, upperBounds, options);

    result = struct( ...
        'coefficients', coefficients, ...
        'objectiveValue', value, ...
        'exitFlag', exitFlag, ...
        'output', output);
end
