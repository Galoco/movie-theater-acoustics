function sim = load_sim_source_csv_A2(prefix)
%LOAD_SIM_SOURCE_CSV_A2 Carga las tablas de la fuente A2 a partir de CSV
%   sim = load_sim_source_csv_A2('A2')
%
% Asume archivos:
%   A2D50.csv, A2C80.csv, A2Ts.csv, A2RT.csv
%
% Devuelve un struct con:
%   sim.C80.h, sim.C80.E, sim.C80.hE
%   sim.D50.h, ...
%   sim.Ts.h,  ...
%   sim.RT.h,  ...
% más:
%   sim.rec   : IDs de receptores
%   sim.bandas: etiquetas de banda

    params = {'D50','C80','Ts','RT'};
    sim = struct();

    for ip = 1:numel(params)
        pname = params{ip};
        file = sprintf('%s%s.csv', prefix, pname);  % ej: 'A2D50.csv'

        if exist(file,'file') ~= 2
            warning('Archivo %s no encontrado, se omite.', file);
            sim.(pname) = struct('h',[],'E',[],'hE',[]);
            continue;
        end

        [X_h, X_E, X_hE, rec, bandas] = leer_tabla_catt(file);

        % Guardar
        sim.(pname).h  = X_h;
        sim.(pname).E  = X_E;
        sim.(pname).hE = X_hE;

        sim.rec    = rec;
        sim.bandas = bandas;
    end
end
