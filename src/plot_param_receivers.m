function RMS_sel = plot_param_receivers(simSource, expSource, paramName, sourceName, recList)
%PLOT_PARAM_RECEIVERS Grafica sim vs exp para varios receptores.
%
%   RMS_sel = plot_param_receivers(simulA0, expA0, 'RT', 'A0', [1 4 9]);
%
%   - x: bandas de octava, equiespaciadas
%   - azul: sim / rojo: exp
%   - devuelve RMS por receptor (solo de los recList)

    [simM, expM, fc, ~] = get_param_sim_exp(simSource, expSource, paramName);
    nBands = 8;
    x = 1:nBands;

    % Colores y marcadores
    colorsSim = [0.0 0.25 0.85;
                 0.2 0.45 1.00;
                 0.0 0.60 0.90;
                 0.3 0.80 1.00];
    colorsExp = [0.85 0.10 0.10;
                 1.00 0.30 0.30;
                 0.90 0.40 0.55;
                 0.80 0.20 0.40];
    markers   = {'-o','-s','-^','-d'};

    % Texto del eje Y según parámetro
    switch upper(paramName)
        case 'RT'
            ylab = 'Reverberation time T_R [s]';
            error_unit = 's';
        case 'D50'
            ylab = 'Definition D_{50} [%]';
            error_unit = '%';
        case 'C80'
            ylab = 'Clarity C_{80} [dB]';
            error_unit = 'dB';
        case 'TS'
            ylab = 'Center time t_s [s]';
            error_unit = 's';
        otherwise
            ylab = paramName;
            error_unit = '';
    end

    figure;
    hold on; grid on;

    leg = {};
    for k = 1:numel(recList)
        r = recList(k);
        cS = colorsSim(k,:);
        cE = colorsExp(k,:);
        mk = markers{k};

        % Sim y Exp para este receptor (8 bandas)
        ySim = simM(1:nBands, r);
        yExp = expM(1:nBands, r);

        % Curvas
        plot(x, ySim, mk, 'Color', cS, 'LineWidth', 1.5);
        plot(x, yExp, ['--' mk(2)], 'Color', cE, 'LineWidth', 1.5);

        leg{end+1} = sprintf('Sim %s – R%d', sourceName, r); %#ok<AGROW>
        leg{end+1} = sprintf('Exp %s – R%d', sourceName, r); %#ok<AGROW>
    end

    % Eje x: bandas equiespaciadas con etiquetas de frecuencia
    xticks(x);
    xticklabels(string(fc));
    xlim([x(1) x(end)]);

    xlabel('Frequency band [Hz]');
    ylabel(ylab);
    title(sprintf('%s – %s for receivers %s (simulated vs experimental)', ...
        sourceName, paramName, mat2str(recList)));

    legend(leg, 'Location', 'best');

    % RMS por receptor
    RMS_all = rms_error_param(simSource, expSource, paramName, nBands);
    RMS_sel = RMS_all(recList);

    % TABLA en lugar de gráfico de barras
    fprintf('\n=== TABLA DE ERRORES RMS ===\n');
    fprintf('%s - %s\n', sourceName, paramName);
    fprintf('Receptores: %s\n\n', mat2str(recList));
    
    % Encabezado de la tabla
    fprintf('Receptor\tRMS Error (%s)\n', error_unit);
    fprintf('--------\t----------------\n');
    
    % Datos de la tabla
    for i = 1:length(recList)
        fprintf('R%d\t\t%.4f %s\n', recList(i), RMS_sel(i), error_unit);
    end
    
    % Estadísticas resumen
    fprintf('\n--- RESUMEN ESTADÍSTICO ---\n');
    fprintf('Promedio: %.4f %s\n', mean(RMS_sel), error_unit);
    fprintf('Mínimo:  %.4f %s (R%d)\n', min(RMS_sel), error_unit, recList(RMS_sel == min(RMS_sel)));
    fprintf('Máximo:  %.4f %s (R%d)\n', max(RMS_sel), error_unit, recList(RMS_sel == max(RMS_sel)));
    fprintf('Desv. Est.: %.4f %s\n', std(RMS_sel), error_unit);
    
end