function RMS = rms_error_param(simSource, expSource, paramName, nBands)
%RMS_ERROR_PARAM Calcula el error RMS entre sim y exp para un parámetro.
%
%   RMS = rms_error_param(simulA0, expA0, 'RT', 8);
%
%   - Ignora NaN en el cálculo de la media.
%   - RMS es 1×Nrec.

    if nargin < 4
        nBands = 8;
    end

    [simM, expM] = get_param_sim_exp(simSource, expSource, paramName);

    nRec = size(simM, 2);
    RMS  = NaN(1, nRec);

    for r = 1:nRec
        dif = simM(1:nBands, r) - expM(1:nBands, r);
        valid = ~isnan(dif);

        if any(valid)
            RMS(r) = sqrt( mean( dif(valid).^2 ) );
        else
            RMS(r) = NaN;
        end
    end
end
