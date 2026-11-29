function [simM, expM, fc, bandas] = get_param_sim_exp(simSource, expSource, paramName)
%GET_PARAM_SIM_EXP Devuelve matrices sim/exp para un parámetro dado.
%
%   [simM, expM, fc, bandas] = get_param_sim_exp(simulA0, expA0, 'RT');

    % Matriz simulada
    if strcmpi(paramName, 'RT')
        if isfield(simSource, 'RT')
            simM = simSource.RT.h;
        elseif isfield(simSource, 'RTp')
            simM = simSource.RTp.h;
        else
            error('Fuente simulada no tiene RT ni RTp.');
        end
    else
        simM = simSource.(paramName).h;
    end

    % Matriz experimental
    expM = expSource.(paramName).h;

    % Frecuencias centrales de octava y etiquetas de banda
    fc     = expSource.fc_oct(:);   % 8×1
    bandas = expSource.bandas;      % {'125',...,'16000','lin','A-w'}
end
