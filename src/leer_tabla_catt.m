function [X_h, X_E, X_hE, receptor, bandas] = leer_tabla_catt(filename)
%LEER_TABLA_CATT Lee una tabla de CATT en formato:
%
%   Param,125,250,500,1000,2000,4000,8000,16000,lin,A-w
%   (línea vacía)
%   1,(h),...
%   1,(E),...
%   1,(h-E),...
%   2,(h),...
%   ...
%
% Uso:
%   [D50_h, D50_E, D50_hE, rec, bandas] = leer_tabla_catt('A2D50.csv');

    %% Leer archivo completo como texto
    raw = fileread(filename);

    %% Convertir a celdas por líneas
    lines = strsplit(raw, {'\n','\r'}, 'CollapseDelimiters',true);

    %% Parsear línea por línea
    receptor = [];
    tipo     = {};
    valores  = [];

    for i = 1:length(lines)
        L = strtrim(lines{i});
        if isempty(L)
            continue;
        end

        % Separar por comas (y/o tabs/espacios si hubiera)
        parts = regexp(L, '[,\t ]+', 'split');

        % Chequear si la fila tiene al menos 12 columnas:
        % 1 rec, 1 tipo, 10 bandas
        if numel(parts) < 12
            continue;   % saltar encabezados o filas que no son datos
        end

        % Extraer datos
        rec  = str2double(parts{1});
        typ  = parts{2};

        % 10 bandas
        nums = str2double(parts(3:12));

        if ~isnan(rec)
            receptor(end+1,1) = rec;          %#ok<AGROW>
            tipo{end+1,1}     = typ;          %#ok<AGROW>
            valores(end+1,:)  = nums;         %#ok<AGROW>
        end
    end

    %% Separar (h), (E) y (h-E)

    % Convertir 'tipo' a string y quitar espacios en blanco
    tipo_str = strtrim(string(tipo));

    % Índices lógicos para cada tipo
    idx_h   = tipo_str == "(h)";
    idx_E   = tipo_str == "(E)";
    idx_hE  = tipo_str == "(h-E)";

    % Extraer matrices
    X_h_raw  = valores(idx_h , :);
    X_E_raw  = valores(idx_E , :);
    X_hE_raw = valores(idx_hE, :);
    
    %% ⚠ TRANSPOSE para coincidir con el formato de tus .mat (10×Nrec)
    X_h  = X_h_raw.';    % ahora 10×Nrec
    X_E  = X_E_raw.';    % ahora 10×Nrec
    X_hE = X_hE_raw.';   % ahora 10×Nrec

    %% Etiquetas de las bandas (fijas para todas estas tablas CATT)
    bandas = {'125','250','500','1k','2k','4k','8k','16k','lin','A-w'};
end
