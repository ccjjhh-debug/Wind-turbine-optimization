function objective = fatigue_objective(coefficients, Pref, windSpeed)
%FATIGUE_OBJECTIVE Joint main-shaft and tower fatigue objective.
%   This is a parameterized, readable form of fun3.mlx. It preserves the
%   original load proxies, exponent, curve constant, tower scale factor,
%   and 1e24 weighting applied to main-shaft fatigue.

    arguments
        coefficients (:,1) double {mustBeFinite, mustBeReal}
        Pref (:,:) double {mustBeFinite, mustBeReal}
        windSpeed (:,:) double {mustBeFinite, mustBeReal}
    end

    if ~isequal(size(Pref), size(windSpeed))
        error('fatigue_objective:ShapeMismatch', ...
            'Pref and windSpeed must have the same shape.');
    end
    if any(windSpeed == 0, 'all')
        error('fatigue_objective:ZeroWindSpeed', ...
            'windSpeed must be non-zero.');
    end

    numTimes = size(Pref, 1);
    if numel(coefficients) < numTimes - 3
        error('fatigue_objective:CoefficientCount', ...
            'At least numTimes-3 coefficients are required.');
    end

    mainShaftProxy = 0.8 .* Pref ./ windSpeed;
    towerProxy = Pref ./ windSpeed;

    mainShaftDamage = smoothed_damage(mainShaftProxy, coefficients, 1.0);
    towerDamage = smoothed_damage(towerProxy, coefficients, 2.0);
    objective = sum(towerDamage(end, :)) ...
        + 1e24 .* sum(mainShaftDamage(end, :));
end

function cumulativeDamage = smoothed_damage(loadSeries, coefficients, scale)
    snExponent = 10;
    snCurveConstant = 9.77e70;
    [numTimes, numTurbines] = size(loadSeries);
    meanLoad = mean(loadSeries, 1);
    maxLoad = max(loadSeries, [], 1);
    goodmanDenominator = 1 - meanLoad ./ maxLoad;
    damage = zeros(1, numTurbines);
    cumulativeDamage = zeros(numTimes, numTurbines);

    for timeIndex = 1:(numTimes - 3)
        range1 = abs(loadSeries(timeIndex, :) - loadSeries(timeIndex + 1, :));
        range2 = abs(loadSeries(timeIndex + 1, :) - loadSeries(timeIndex + 2, :));
        range3 = abs(loadSeries(timeIndex + 2, :) - loadSeries(timeIndex + 3, :));
        isCycle = range1 <= range2 & range2 <= range3;
        correctedRange = range1(isCycle) ./ goodmanDenominator(isCycle);
        damage(isCycle) = damage(isCycle) ...
            + scale .* correctedRange .^ snExponent ./ snCurveConstant;
        cumulativeDamage(timeIndex, :) = damage;

        alpha = coefficients(timeIndex);
        loadSeries(timeIndex + 1, :) = alpha .* loadSeries(timeIndex + 1, :) ...
            + (1 - alpha) .* loadSeries(timeIndex, :);
    end

    cumulativeDamage((numTimes - 2):numTimes, :) = repmat(damage, 3, 1);
end
