function cumulativeDamage = fatigue_evaluation(loadSeries)
%FATIGUE_EVALUATION Readable extraction of the four-point damage loop.
%   cumulativeDamage = fatigue_evaluation(loadSeries) accepts a
%   time-by-turbine load matrix. The calculation keeps the exponent and
%   S-N curve constant used by the retained competition Live Script.
%
%   This file is a recruiter-readable reference. See
%   A24103610019/code_submit.mlx for the original submitted workflow.

    arguments
        loadSeries (:,:) double {mustBeFinite, mustBeReal}
    end

    [numTimes, numTurbines] = size(loadSeries);
    if numTimes < 4
        error('fatigue_evaluation:NotEnoughSamples', ...
            'At least four time samples are required.');
    end

    snExponent = 10;
    snCurveConstant = 9.77e70;
    meanLoad = mean(loadSeries, 1);
    maxLoad = max(loadSeries, [], 1);
    goodmanDenominator = 1 - meanLoad ./ maxLoad;
    if any(~isfinite(goodmanDenominator)) || any(goodmanDenominator == 0)
        error('fatigue_evaluation:InvalidMeanCorrection', ...
            'The mean-correction denominator must be finite and non-zero.');
    end

    damage = zeros(1, numTurbines);
    cumulativeDamage = zeros(numTimes, numTurbines);

    for timeIndex = 1:(numTimes - 3)
        range1 = abs(loadSeries(timeIndex, :) - loadSeries(timeIndex + 1, :));
        range2 = abs(loadSeries(timeIndex + 1, :) - loadSeries(timeIndex + 2, :));
        range3 = abs(loadSeries(timeIndex + 2, :) - loadSeries(timeIndex + 3, :));
        isCycle = range1 <= range2 & range2 <= range3;
        correctedRange = range1(isCycle) ./ goodmanDenominator(isCycle);
        damage(isCycle) = damage(isCycle) ...
            + correctedRange .^ snExponent ./ snCurveConstant;
        cumulativeDamage(timeIndex, :) = damage;
    end

    cumulativeDamage((numTimes - 2):numTimes, :) = repmat(damage, 3, 1);
end
