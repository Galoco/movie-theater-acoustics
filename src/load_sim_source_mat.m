function sim = load_sim_source_mat(matFile)
%LOAD_SIM_SOURCE_MAT Carga una fuente simulada desde un .MAT de CATT
%   sim = load_sim_source_mat('A0.MAT')
%
% Devuelve un struct con campos:
%   sim.C80.h,  sim.C80.E,  sim.C80.hE  (10×Nrec)
%   sim.D50.h,  sim.D50.E,  sim.D50.hE
%   sim.Ts.h,   sim.Ts.E,   sim.Ts.hE
%   sim.RT.h,   sim.RT.E,   sim.RT.hE   (si existen)
%
% Si algún campo no existe en el .MAT, se devuelve como [].

    S = load(matFile);

    params = {'C80','D50','Ts','RTp'};
    types  = {'h','E'};

    sim = struct();
    for ip = 1:numel(params)
        pname = params{ip};
        sim.(pname) = struct();
        for it = 1:numel(types)
            tname = types{it};
            fieldName = sprintf('%s_%s', pname, tname);  % ej: 'C80_h'
            if isfield(S, fieldName)
                M = S.(fieldName);
                % Aseguramos que sea 10×Nrec (bandas×receptores)
                if size(M,1) < size(M,2)
                    M = M.'; % si viene Nrec×bandas, lo transponemos
                end
                sim.(pname).(tname) = M;
            else
                sim.(pname).(tname) = [];
            end
        end
    end
end
