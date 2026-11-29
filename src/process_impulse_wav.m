function [TR_octave, D50_octave, C80_octave, ts_octave, fc_oct] = process_impulse_wav(filename, sens)
%PROCESS_IMPULSE_WAV Calcula TR, D50, C80 y ts en bandas de octava
%   a partir de un archivo de respuesta impulsional (claquoir).
%
%   [TR_octave, D50_octave, C80_octave, ts_octave, fc_oct] = ...
%       process_impulse_wav('ZOOM0006_Tr1.WAV', 1);
%
%   Entradas:
%       filename : string con el nombre o path del .wav
%       sens     : sensibilidad del micrófono (Pa/unidad). Si no se conoce,
%                  podés usar sens = 1 (solo afecta el nivel absoluto).
%
%   Salidas:
%       TR_octave   : 1×Nfc, tiempo de reverberación por banda de octava [s]
%       D50_octave  : 1×Nfc, definición D50 [%]
%       C80_octave  : 1×Nfc, claridad C80 [dB]
%       ts_octave   : 1×Nfc, tiempo central ts [s]
%       fc_oct      : 1×Nfc, frecuencias centrales de octava [Hz]

    if nargin < 2
        sens = 1; % por defecto, sin calibración
    end

    %% Lectura del archivo de audio
    [temp, fs] = audioread(filename);   % señal y frecuencia de muestreo
    p_brut = temp(:,1);                 % usamos canal 1

    %% Parámetros básicos
    dt        = 1/fs;
    nb_points = length(p_brut);
    t         = (0:(nb_points-1))*dt;

    % Escalado por sensibilidad
    p = p_brut ./ sens;   % presión en Pa (si sens es correcto)

    pref = 2e-5;          % presión de referencia

    %% Definición de bandas
    fc_oct = [125,250,500,1000,2000,4000,8000,16000];  % bandas de octava

    %% Filtrado en bandas de octava
    p_filtre_octave = zeros(length(fc_oct), nb_points);
    for i = 1:length(fc_oct)
        [a, b] = octdsgn(fc_oct(i), fs, 3);    % filtro de octava de orden 3
        p_filtre_octave(i,:) = filter(a, b, p);
    end

    %% Cálculo del TR por banda de octava
    TR_octave = zeros(1, length(fc_oct));

    % número de puntos para el promedio móvil (vector dependiente de fc)
    nbm_vect = round(linspace(3001, 501, length(fc_oct)));

    for ioct = 1:length(fc_oct)

        p2_octave = p_filtre_octave(ioct,:).^2;
        nbm       = nbm_vect(ioct);

        % Ventaneo tipo Schroeder por bloques
        t_int = t((nbm+1)/2 : nbm : nb_points);
        p2_int = zeros(1, length(t_int));

        for tloop = 1:length(t_int)-1
            idx1 = 1 + nbm*(tloop-1);
            idx2 = nbm + nbm*(tloop-1);
            p2_int(tloop) = trapz(t(idx1:idx2), p2_octave(idx1:idx2)) / (nbm*dt);
        end

        dB_int = 10*log10(p2_int/pref^2);
        dB_max = max(dB_int);
        dB_fond = 10*log10(mean(p2_int(1:10))/pref^2);

        ideb = find(dB_int > dB_max - 5, 1, 'last');
        ifin = ideb + find(dB_int(ideb:end) < dB_fond + 10, 1, 'first') - 1;

        if isempty(ideb) || isempty(ifin) || ifin <= ideb
            TR_octave(ioct) = NaN;
            continue;
        end

        % Ajuste lineal en dB
        res_fit = polyfit(t_int(ideb:ifin), dB_int(ideb:ifin), 1);

        % TR a -60 dB
        TR_est = -60 / res_fit(1);

        % Filtro de valores absurdos
        if (TR_est < 0) || (TR_est > 10)
            TR_octave(ioct) = NaN;
        else
            TR_octave(ioct) = TR_est;
        end
    end

    %% Cálculo de D50, C80 y ts en bandas de octava
    D50_octave = zeros(1, length(fc_oct));
    C80_octave = zeros(1, length(fc_oct));
    ts_octave  = zeros(1, length(fc_oct));

    % punto de inicio (10% del máximo)
    it0    = find(p > 0.1*max(abs(p)), 1, 'first');
    it50ms = it0 + round(0.050/dt);
    it80ms = it0 + round(0.080/dt);

    for ioct = 1:length(fc_oct)

        p_band = p_filtre_octave(ioct,:);

        E_0_50  = trapz(t(it0:it50ms),  p_band(it0:it50ms).^2);
        E_0_inf = trapz(t(it0:end),     p_band(it0:end).^2);
        E_0_80  = trapz(t(it0:it80ms),  p_band(it0:it80ms).^2);
        E_80_inf= trapz(t(it80ms:end),  p_band(it80ms:end).^2);

        % D50 [%]
        D50_octave(ioct) = E_0_50 / E_0_inf * 100;

        % C80 [dB]
        C80_octave(ioct) = 10*log10(E_0_80 / E_80_inf);

        % ts [s]
        ts_octave(ioct) = trapz(t(it0:end), p_band(it0:end).^2 .* (t(it0:end)-t(it0))) / E_0_inf;
    end
end
