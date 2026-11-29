function exp = load_exp_source_wav(fileList, sens)
%LOAD_EXP_SOURCE_WAV Procesa N respuestas impulsionales .wav de una fuente
%   exp = load_exp_source_wav(fileList, sens)
%
%   Entradas:
%       fileList : cell array de N rutas de archivos .wav (uno por receptor)
%       sens     : sensibilidad del micrófono (Pa/unidad). Si no se conoce,
%                  usar sens = 1.
%
%   Salida:
%       exp : struct con campos
%           exp.D50.h  (10×Nrec)
%           exp.C80.h  (10×Nrec)
%           exp.Ts.h   (10×Nrec)
%           exp.RT.h   (10×Nrec)
%           exp.rec        = 1:Nrec
%           exp.fc_oct     = [125 ... 16000]
%           exp.bandas     = {'125','250',...,'16000','lin','A-w'}
%
%       Los campos .E y .hE se dejan vacíos para ser coherentes con los datos simulados.

    if nargin < 2
        sens = 1;
    end

    Nrec = numel(fileList);

    % Vamos a tener 8 bandas de octava + 2 extras (lin, A-w)
    nbands_oct   = 8;
    nbands_total = 10;

    % Inicializamos matrices 10×Nrec con NaN
    D50_h = NaN(nbands_total, Nrec);
    C80_h = NaN(nbands_total, Nrec);
    Ts_h  = NaN(nbands_total, Nrec);
    RT_h  = NaN(nbands_total, Nrec);

    fc_oct = [];  % la llenamos con el primer archivo

    for k = 1:Nrec
        filename = fileList{k};

        [TR_oct, D50_oct, C80_oct, ts_oct, fc_oct_k] = process_impulse_wav(filename, sens);

        if isempty(fc_oct)
            fc_oct = fc_oct_k;   % guardamos las frecuencias de octava
        end

        % Acomodamos como bandas×receptores (8×1 → filas 1:8, columna k)
        D50_h(1:nbands_oct, k) = D50_oct(:);
        C80_h(1:nbands_oct, k) = C80_oct(:);
        Ts_h(1:nbands_oct,  k) = ts_oct(:);
        RT_h(1:nbands_oct,  k) = TR_oct(:);
    end

    % Construimos etiquetas de bandas (8 de octava + lin + A-w)
    bandas = arrayfun(@(f) sprintf('%g', f), fc_oct, 'UniformOutput', false);
    bandas{end+1} = 'lin';
    bandas{end+1} = 'A-w';

    % Llenamos el struct de salida
    exp = struct();

    exp.D50 = struct('h', D50_h, 'E', [], 'hE', []);
    exp.C80 = struct('h', C80_h, 'E', [], 'hE', []);
    exp.Ts  = struct('h', Ts_h,  'E', [], 'hE', []);
    exp.RT  = struct('h', RT_h,  'E', [], 'hE', []);

    exp.rec    = 1:Nrec;
    exp.fc_oct = fc_oct;
    exp.bandas = bandas;
end
