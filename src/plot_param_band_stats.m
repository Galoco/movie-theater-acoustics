function stats = plot_param_band_stats(simSource, expSource, paramName, sourceName)
%PLOT_PARAM_BAND_STATS Media ± error por banda (sobre receptores).
%
%   stats = plot_param_band_stats(simulA0, expA0, 'RT', 'A0');
%
%   stats contiene medias, varianzas y receptores de max/min para
%   sim y exp, por banda.

    [simM, expM, fc, ~] = get_param_sim_exp(simSource, expSource, paramName);
    nBands = 8;
    nRec   = size(simM, 2);
    x      = 1:nBands;

    simM = simM(1:nBands, :);
    expM = expM(1:nBands, :);

    % Estadísticos por banda
    stats.fc          = fc(:);
    stats.meanSim     = mean(simM, 2, 'omitnan');
    stats.varSim      = var( simM, 0, 2, 'omitnan');
    stats.stdSim      = sqrt(stats.varSim);
    stats.meanExp     = mean(expM, 2, 'omitnan');
    stats.varExp      = var( expM, 0, 2, 'omitnan');
    stats.stdExp      = sqrt(stats.varExp);

    stats.idxMaxSim   = zeros(nBands,1);
    stats.idxMinSim   = zeros(nBands,1);
    stats.idxMaxExp   = zeros(nBands,1);
    stats.idxMinExp   = zeros(nBands,1);

    for i = 1:nBands
        [~, stats.idxMaxSim(i)] = max(simM(i,:));
        [~, stats.idxMinSim(i)] = min(simM(i,:));
        [~, stats.idxMaxExp(i)] = max(expM(i,:));
        [~, stats.idxMinExp(i)] = min(expM(i,:));
    end

    % Texto del eje Y
    switch upper(paramName)
        case 'RT'
            ylab = 'Reverberation time T_R [s]';
        case 'D50'
            ylab = 'Definition D_{50} [%]';
        case 'C80'
            ylab = 'Clarity C_{80} [dB]';
        case 'TS'
            ylab = 'Center time t_s [s]';
        otherwise
            ylab = paramName;
    end

    % Gráfico
    figure;
    hold on; grid on;

    % Curvas de media
    plot(x, stats.meanSim, '-o', 'Color', [0.0 0.25 0.85], 'LineWidth', 1.5);
    plot(x, stats.meanExp, '-s', 'Color', [0.85 0.10 0.10], 'LineWidth', 1.5);

    % Barras de error negras (±std), pequeño desplazamiento para no solapar
    dx = 0.15;
    errorbar(x-dx, stats.meanSim, stats.stdSim, 'k', ...
        'LineStyle', 'none', 'CapSize', 8, 'LineWidth', 1);
    errorbar(x+dx, stats.meanExp, stats.stdExp, 'k', ...
        'LineStyle', 'none', 'CapSize', 8, 'LineWidth', 1);

    xticks(x);
    xticklabels(string(fc));
    xlim([x(1)-0.5 x(end)+0.5]);

    xlabel('Frequency band [Hz]');
    ylabel(ylab);
    title(sprintf('%s – %s (mean ± std over receivers)', sourceName, paramName));
    legend({'Sim mean','Exp mean'}, 'Location', 'best');

    % Tabla resumen en la consola
    T = table( ...
        stats.fc, ...
        stats.meanSim, stats.varSim, stats.idxMinSim, stats.idxMaxSim, ...
        stats.meanExp, stats.varExp, stats.idxMinExp, stats.idxMaxExp, ...
        'VariableNames', { ...
            'fc_Hz', ...
            'Mean_Sim', 'Var_Sim', 'MinRec_Sim', 'MaxRec_Sim', ...
            'Mean_Exp', 'Var_Exp', 'MinRec_Exp', 'MaxRec_Exp'});
    fprintf('\n=== %s – %s: band statistics ===\n', sourceName, paramName);
    disp(T);
end
