%% Limpieza
clear all; close all; clc;
%% DATA SIMULADA
repoRoot = fileparts(fileparts(mfilename('fullpath')));   % carpeta del repo
basePath = fullfile(repoRoot, 'data', 'catt_simulations');

simulA0 = load_sim_source_mat(fullfile(basePath, 'A0.MAT'));
% 10×9 (bandas × receptores)

simulA1 = load_sim_source_mat(fullfile(basePath, 'A1.MAT'));

prefixA2 = fullfile(basePath, 'A2');   
simulA2 = load_sim_source_csv_A2(prefixA2);

%% DATA EXPERIMENTAL
basePathExp = fullfile(repoRoot, 'data', 'impulse_responses');

mkFiles = @(ids) cellfun(@(id) findWavInFolder(basePathExp, id), ...
                         ids, 'UniformOutput', false);

idsA2 = { ...
    'ZOOM0085', ... % R1  mic pos 1
    'ZOOM0080', ... % R2  
    'ZOOM0088', ... % R3  
    'ZOOM0094', ... % R4  
    'ZOOM0102', ... % R5  
    'ZOOM0091', ... % R6 
    'ZOOM0111', ... % R7  
    'ZOOM0107', ... % R8  
    'ZOOM0114'};    % R9  

idsA0 = { ...
    'ZOOM0084', ... % R1
    'ZOOM0081', ... % R2
    'ZOOM0087', ... % R3
    'ZOOM0093', ... % R4
    'ZOOM0101', ... % R5
    'ZOOM0090', ... % R6
    'ZOOM0110', ... % R7
    'ZOOM0106', ... % R8
    'ZOOM0113'};    % R9

idsA1 = { ...
    'ZOOM0083', ... % R1
    'ZOOM0082', ... % R2
    'ZOOM0086', ... % R3
    'ZOOM0092', ... % R4
    'ZOOM0100', ... % R5
    'ZOOM0089', ... % R6
    'ZOOM0108', ... % R7
    'ZOOM0105', ... % R8
    'ZOOM0112'};    % R9

% Listas de archivos .wav 
filesA2 = mkFiles(idsA2);
filesA0 = mkFiles(idsA0);
filesA1 = mkFiles(idsA1);

backgroundFile = findWavInFolder(basePathExp, 'ZOOM0103');   % por si querés usarlo

% Carga de datos experimentales
sens = 1;  

expA2 = load_exp_source_wav(filesA2, sens);
expA0 = load_exp_source_wav(filesA0, sens);
expA1 = load_exp_source_wav(filesA1, sens);


%% GUIA 
% graficos de d50: graficos de d50, c80, c50, impulso L y R, reverb y Ts para todas las fuentes.
% mi idea es la siguiente. tengo 9 fuentes y 3 receptores y datos experimentale sy simulados.
% A0 1vs4vs9, luego 2vs3, 9vs8 para ver si la sala es 'simetrica'.
% promedio ponderado de todas las posiciones y mostrar el grafico de ese parametro 'global' con su varianza en cada octava
% (importante mostrar la varianza y talvez agregar en que receptor se encuentra el max y el min). 
% promedio ponderado por frecuencia para toda la sala de todos los parametros, el AEI, AQR(cambiante para diferentes ambientes).
% Y luego para A1 y A2 solo haria promedio ponderado por posicion con varianza, promedio ponderado por frecuencia y el AEI.


%% GRAFICO A0 – RT, receptores 1 / 4 / 9, sim vs exp 

% fc = expA0.fc_oct(:);        % [125 250 ... 16000], 8×1
% x  = 1:numel(fc);            % eje x ficticio, equiespaciado
% 
% if isfield(simulA0, 'RT')
%     RT_sim = simulA0.RT.h;      % 10×9
% elseif isfield(simulA0, 'RTp')
%     RT_sim = simulA0.RTp.h;     % 10×9
% else
%     error('simulA0 no tiene campo RT ni RTp.');
% end
% 
% RT_sim_1 = RT_sim(1:8, 1);
% RT_sim_4 = RT_sim(1:8, 4);
% RT_sim_9 = RT_sim(1:8, 9);
% 
% RT_exp_1 = expA0.RT.h(1:8, 1);
% RT_exp_4 = expA0.RT.h(1:8, 4);
% RT_exp_9 = expA0.RT.h(1:8, 9);
% 
% figure;
% hold on; grid on;
% 
% % Simuladas
% plot(x, RT_sim_1, '-o', 'Color', [0.0 0.25 0.85], 'LineWidth', 1.5);
% plot(x, RT_sim_4, '-s', 'Color', [0.2 0.45 1.00], 'LineWidth', 1.5);
% plot(x, RT_sim_9, '-^', 'Color', [0.0 0.60 0.90], 'LineWidth', 1.5);
% 
% % Experimentales 
% plot(x, RT_exp_1, '--o', 'Color', [0.85 0.10 0.10], 'LineWidth', 1.5);
% plot(x, RT_exp_4, '--s', 'Color', [1.00 0.30 0.30], 'LineWidth', 1.5);
% plot(x, RT_exp_9, '--^', 'Color', [0.90 0.40 0.55], 'LineWidth', 1.5);
% 
% xticks(x);
% xticklabels(string(fc));
% xlim([x(1) x(end)]);
% 
% xlabel('Frequency band [Hz]');
% ylabel('Reverberation time T_R [s]');
% title('A0 – RT for receivers 1, 4, 9 (simulated vs experimental)');
% 
% legend({ ...
%     'Sim A0 – R1', ...
%     'Sim A0 – R4', ...
%     'Sim A0 – R9', ...
%     'Exp A0 – R1', ...
%     'Exp A0 – R4', ...
%     'Exp A0 – R9'}, ...
%     'Location', 'best');
% 
% %% RMS
% 
% nBands = 8;
% RMS_RT_A0   = rms_error_param(simulA0, expA0, 'RT',  nBands);
% RMS_D50_A0  = rms_error_param(simulA0, expA0, 'D50', nBands);
% RMS_C80_A0  = rms_error_param(simulA0, expA0, 'C80', nBands);
% RMS_Ts_A0   = rms_error_param(simulA0, expA0, 'Ts',  nBands);
% RMS_RT_A1   = rms_error_param(simulA1, expA1, 'RT',  nBands);
% RMS_RT_A2   = rms_error_param(simulA2, expA2, 'RT',  nBands);
% RMS_RT_A0_1_4_9 = plot_param_receivers(simulA0, expA0, 'RT', 'A0', [1 4 9]);
% 
% 
% [simM_RT, expM_RT, fc_RT] = get_param_sim_exp(simulA0, expA0, 'RT');
% dif_R9 = simM_RT(1:8,9) - expM_RT(1:8,9)

%%  PARTE DE ANÁLISIS Y GRÁFICOS ===================

% Usaremos siempre las 8 bandas de octava (sin lin ni A-w)
nBands = 8;
recs   = (1:9).';          % receptores 1..9
paramList = {'RT','D50','C80','Ts'};

%% 1) TABLAS DE ERRORES RMS – A0, A1, A2 (todos los parámetros)

% ---------- A0 ----------
RMS_RT_A0  = rms_error_param(simulA0, expA0, 'RT',  nBands).';
RMS_D50_A0 = rms_error_param(simulA0, expA0, 'D50', nBands).';
RMS_C80_A0 = rms_error_param(simulA0, expA0, 'C80', nBands).';
RMS_Ts_A0  = rms_error_param(simulA0, expA0, 'Ts',  nBands).';
T_RMS_A0 = table(recs, RMS_RT_A0, RMS_D50_A0, RMS_C80_A0, RMS_Ts_A0, ...
    'VariableNames', {'Receiver','RMS_RT','RMS_D50','RMS_C80','RMS_Ts'});
disp('=== RMS errors – A0 (all parameters) ===');
disp(T_RMS_A0);

% ---------- A1 ----------
RMS_RT_A1  = rms_error_param(simulA1, expA1, 'RT',  nBands).';
RMS_D50_A1 = rms_error_param(simulA1, expA1, 'D50', nBands).';
RMS_C80_A1 = rms_error_param(simulA1, expA1, 'C80', nBands).';
RMS_Ts_A1  = rms_error_param(simulA1, expA1, 'Ts',  nBands).';
T_RMS_A1 = table(recs, RMS_RT_A1, RMS_D50_A1, RMS_C80_A1, RMS_Ts_A1, ...
    'VariableNames', {'Receiver','RMS_RT','RMS_D50','RMS_C80','RMS_Ts'});
disp('=== RMS errors – A1 (all parameters) ===');
disp(T_RMS_A1);

% ---------- A2 ----------
RMS_RT_A2  = rms_error_param(simulA2, expA2, 'RT',  nBands).';
RMS_D50_A2 = rms_error_param(simulA2, expA2, 'D50', nBands).';
RMS_C80_A2 = rms_error_param(simulA2, expA2, 'C80', nBands).';
RMS_Ts_A2  = rms_error_param(simulA2, expA2, 'Ts',  nBands).';
T_RMS_A2 = table(recs, RMS_RT_A2, RMS_D50_A2, RMS_C80_A2, RMS_Ts_A2, ...
    'VariableNames', {'Receiver','RMS_RT','RMS_D50','RMS_C80','RMS_Ts'});
disp('=== RMS errors – A2 (all parameters) ===');
disp(T_RMS_A2);

%% 2) A0 – GRÁFICOS R1 / R4 / R9 PARA TODOS LOS PARÁMETROS (sim vs exp)

for ip = 1:numel(paramList)
    paramName = paramList{ip};
    plot_param_receivers(simulA0, expA0, paramName, 'A0', [1 4 9]);
end

%% 3) A0 – GRÁFICOS DE SIMETRÍA (2 vs 3) Y (9 vs 8) PARA TODOS LOS PARÁMETROS

for ip = 1:numel(paramList)
    paramName = paramList{ip};
    plot_param_receivers(simulA0, expA0, paramName, 'A0', [2 3]);
    plot_param_receivers(simulA0, expA0, paramName, 'A0', [9 8]);
end

%% 4) A0 – PARÁMETROS PONDERADOS POR POSICIÓN (MEDIA ± VARIABILIDAD POR BANDA)

% - gráfico media_sim vs media_exp con barras de error (std) por banda
% - tabla 

stats_A0_RT  = plot_param_band_stats(simulA0, expA0, 'RT',  'A0');
stats_A0_D50 = plot_param_band_stats(simulA0, expA0, 'D50', 'A0');
stats_A0_C80 = plot_param_band_stats(simulA0, expA0, 'C80', 'A0');
stats_A0_Ts  = plot_param_band_stats(simulA0, expA0, 'Ts',  'A0');

%% 5) A1 – PARÁMETROS PONDERADOS POR POSICIÓN (solo este tipo de gráfico/tablas)

stats_A1_RT  = plot_param_band_stats(simulA1, expA1, 'RT',  'A1');
stats_A1_D50 = plot_param_band_stats(simulA1, expA1, 'D50', 'A1');
stats_A1_C80 = plot_param_band_stats(simulA1, expA1, 'C80', 'A1');
stats_A1_Ts  = plot_param_band_stats(simulA1, expA1, 'Ts',  'A1');

%% 6) A2 – PARÁMETROS PONDERADOS POR POSICIÓN (igual que A1)

stats_A2_RT  = plot_param_band_stats(simulA2, expA2, 'RT',  'A2');
stats_A2_D50 = plot_param_band_stats(simulA2, expA2, 'D50', 'A2');
stats_A2_C80 = plot_param_band_stats(simulA2, expA2, 'C80', 'A2');
stats_A2_Ts  = plot_param_band_stats(simulA2, expA2, 'Ts',  'A2');

%%  HEATMAPS – EXPERIMENTAL DATA (A0) ==================

roomCoords = [ ...
    4.5  3.6;  % R1
    6.5  3.6;  % R2
    2.7  3.6;  % R3
    4.2  10.0;  % R4
    7.2  10.0;  % R5
    1.7  10.0;  % R6
    4.6  16.2;  % R7
    7.5  16.2;  % R8
    1.8  16.2]; % R9


fc = expA0.fc_oct(:);   


targetFreqs = [500 1000 2000 4000];

for k = 1:numel(targetFreqs)
    targetFreq = targetFreqs(k);
    
   
    [~, idxBand] = min(abs(fc - targetFreq));
    
    fprintf('\nUsing %.0f Hz band (index %d) for heatmaps.\n', ...
            fc(idxBand), idxBand);
   
    RT_band   = expA0.RT.h(idxBand, :).';   % T_R
    C80_band  = expA0.C80.h(idxBand, :).';  % C80
    D50_band  = expA0.D50.h(idxBand, :).';  % D50
    
    labelRT  = sprintf('A0 exp – RT at %.0f Hz',  fc(idxBand));
    labelC80 = sprintf('A0 exp – C_{80} at %.0f Hz', fc(idxBand));
    labelD50 = sprintf('A0 exp – D_{50} at %.0f Hz', fc(idxBand));
    
    plot_acoustic_heatmap(RT_band,  roomCoords, 'RT',  labelRT);
    
    plot_acoustic_heatmap(C80_band, roomCoords, 'C80', labelC80);
    
    plot_acoustic_heatmap(D50_band, roomCoords, 'D50', labelD50);
end


%% 7) Índices AEI, STI ponderado y AQR sintético (Sim vs Exp)

sources    = {'A0','A1','A2'};
simStructs = {simulA0, simulA1, simulA2};
expStructs = {expA0,   expA1,   expA2};

nS = numel(sources);

% -----------------------------
% 1) Ponderaciones de tu tabla
% -----------------------------
% Orden de parámetros: [RT60, C80, D50]
% Usos: 1=Vivo Instrumental, 2=Coro, 3=Ambos, 4=Cine
W = [ ...
    0.50  0.35  0.15;  % Uso en Vivo (Instrumental)
    0.40  0.45  0.15;  % Coro en Vivo
    0.45  0.40  0.15;  % Ambos (Instrumental + Coro)
    0.30  0.50  0.20]; % Cine

useLabels = {'LiveInstr','Choir','Both','Cinema'};

% -----------------------------
% 2) Medias globales RT, C80, D50
%    en las bandas predominantes
% -----------------------------
% Para RT60: 125–2000 Hz
% Para C80 y D50: 500–4000 Hz

RT_mean_sim  = zeros(nS,1);
RT_mean_exp  = zeros(nS,1);
C80_mean_sim = zeros(nS,1);
C80_mean_exp = zeros(nS,1);
D50_mean_sim = zeros(nS,1);
D50_mean_exp = zeros(nS,1);

for s = 1:nS
    simS = simStructs{s};
    expS = expStructs{s};

    % --- RT60 ---
    [simRT, expRT, fc_RT] = get_param_sim_exp(simS, expS, 'RT');
    mask_RT = (fc_RT >= 125 & fc_RT <= 2000);
    vals_sim = simRT(mask_RT, :); vals_sim = vals_sim(:);
    vals_exp = expRT(mask_RT, :); vals_exp = vals_exp(:);
    RT_mean_sim(s) = mean(vals_sim(~isnan(vals_sim)));
    RT_mean_exp(s) = mean(vals_exp(~isnan(vals_exp)));

    % --- C80 ---
    [simC80, expC80, fc_C80] = get_param_sim_exp(simS, expS, 'C80');
    mask_C = (fc_C80 >= 500 & fc_C80 <= 4000);
    vals_sim = simC80(mask_C, :); vals_sim = vals_sim(:);
    vals_exp = expC80(mask_C, :); vals_exp = vals_exp(:);
    C80_mean_sim(s) = mean(vals_sim(~isnan(vals_sim)));
    C80_mean_exp(s) = mean(vals_exp(~isnan(vals_exp)));

    % --- D50 ---
    [simD50, expD50, fc_D50] = get_param_sim_exp(simS, expS, 'D50');
    mask_D = (fc_D50 >= 500 & fc_D50 <= 4000);
    vals_sim = simD50(mask_D, :); vals_sim = vals_sim(:);
    vals_exp = expD50(mask_D, :); vals_exp = vals_exp(:);
    D50_mean_sim(s) = mean(vals_sim(~isnan(vals_sim)));
    D50_mean_exp(s) = mean(vals_exp(~isnan(vals_exp)));
end

% ------------------------------------
% 3) Normalización de parámetros
%    (0–1) respecto a todas las fuentes
% ------------------------------------
% Usamos un escalado lineal sobre todos los valores
% (3 fuentes × [sim,exp] = 6 valores por parámetro)

% RT
all_RT = [RT_mean_sim; RT_mean_exp];
RT_min = min(all_RT);
RT_max = max(all_RT);
RT_norm_sim = (RT_mean_sim - RT_min) ./ max(RT_max-RT_min, eps);
RT_norm_exp = (RT_mean_exp - RT_min) ./ max(RT_max-RT_min, eps);

% C80
all_C80 = [C80_mean_sim; C80_mean_exp];
C80_min = min(all_C80);
C80_max = max(all_C80);
C80_norm_sim = (C80_mean_sim - C80_min) ./ max(C80_max-C80_min, eps);
C80_norm_exp = (C80_mean_exp - C80_min) ./ max(C80_max-C80_min, eps);

% D50
all_D50 = [D50_mean_sim; D50_mean_exp];
D50_min = min(all_D50);
D50_max = max(all_D50);
D50_norm_sim = (D50_mean_sim - D50_min) ./ max(D50_max-D50_min, eps);
D50_norm_exp = (D50_mean_exp - D50_min) ./ max(D50_max-D50_min, eps);

% Empaquetar en una matriz [fuente x parámetro x tipo]
% tipo: 1 = sim, 2 = exp
paramNorm_sim = [RT_norm_sim, C80_norm_sim, D50_norm_sim];  % nS x 3
paramNorm_exp = [RT_norm_exp, C80_norm_exp, D50_norm_exp];  % nS x 3

% -----------------------------
% 4) Cálculo AEI, STI ponderado, AQR
% -----------------------------
nU = numel(useLabels);

AEI_sim  = zeros(nS, nU);
AEI_exp  = zeros(nS, nU);
STIw_sim = zeros(nS, 1);   % STI ponderado (tomamos uso "Cine")
STIw_exp = zeros(nS, 1);
AQR_sim  = zeros(nS, 1);   % AQR sintético = media de los 4 usos
AQR_exp  = zeros(nS, 1);

for s = 1:nS
    vSim = paramNorm_sim(s,:);  % [RT C80 D50] normalizados
    vExp = paramNorm_exp(s,:);

    % Índices AEI por uso (misma fórmula, cambia W por uso)
    for u = 1:nU
        AEI_sim(s,u) = sum(W(u,:) .* vSim);
        AEI_exp(s,u) = sum(W(u,:) .* vExp);
    end

    % STI ponderado: nos quedamos con el índice de Cine (u = 4)
    STIw_sim(s) = AEI_sim(s,4);
    STIw_exp(s) = AEI_exp(s,4);

    % AQR sintético: promedio de todos los usos
    AQR_sim(s) = mean(AEI_sim(s,:));
    AQR_exp(s) = mean(AEI_exp(s,:));
end

% -----------------------------
% 5) Tabla resumen Sim vs Exp
% -----------------------------
% Vamos a construir una tabla con filas:
%  Source, Dataset, AEI_Live, AEI_Choir, AEI_Both, STIw_Cine, AQR

Source_col  = {};
Dataset_col = {};
AEI_Live    = [];
AEI_Choir   = [];
AEI_Both    = [];
STIw_Cine   = [];
AQR_col     = [];

for s = 1:nS
    % Simulado
    Source_col{end+1,1}  = sources{s};
    Dataset_col{end+1,1} = 'Sim';
    AEI_Live(end+1,1)    = AEI_sim(s,1);
    AEI_Choir(end+1,1)   = AEI_sim(s,2);
    AEI_Both(end+1,1)    = AEI_sim(s,3);
    STIw_Cine(end+1,1)   = STIw_sim(s);
    AQR_col(end+1,1)     = AQR_sim(s);

    % Experimental
    Source_col{end+1,1}  = sources{s};
    Dataset_col{end+1,1} = 'Exp';
    AEI_Live(end+1,1)    = AEI_exp(s,1);
    AEI_Choir(end+1,1)   = AEI_exp(s,2);
    AEI_Both(end+1,1)    = AEI_exp(s,3);
    STIw_Cine(end+1,1)   = STIw_exp(s);
    AQR_col(end+1,1)     = AQR_exp(s);
end

T_indices = table( ...
    Source_col, Dataset_col, ...
    AEI_Live, AEI_Choir, AEI_Both, STIw_Cine, AQR_col, ...
    'VariableNames', { ...
        'Source', 'Dataset', ...
        'AEI_Live', 'AEI_Choir', 'AEI_Both', ...
        'STI_weighted_Cinema', 'AQR_synthetic'});

disp('=== Acoustic Efficiency / STI ponderado / AQR sintético (Sim vs Exp) ===');
disp(T_indices);

%% 8) COMPARACIÓN DE MATERIALES – A0 vs A0_PLASTER vs A0_PLASTER_REFLECTOUR

% Cargar variantes de material de A0
simulA0_PL  = load_sim_source_mat(fullfile(basePath, 'A0_PLASTER.MAT'));
simulA0_PLR = load_sim_source_mat(fullfile(basePath, 'A0_PLASTER_REFLECTOUR.MAT'));

% Frecuencias de octava (mismas bandas que expA0)
fc_oct = expA0.fc_oct(:);    % [125 250 500 1000 2000 4000 8000 16000]
x      = 1:numel(fc_oct);    % eje ficticio equiespaciado para los gráficos

% Helper para sacar RT, Ts, C80, D50 de cualquier struct sim

RT_A0    = simulA0.RTp.h;
RT_A0_PL = simulA0_PL.RTp.h;
RT_A0_PLR= simulA0_PLR.RTp.h;

Ts_A0    = simulA0.Ts.h;
Ts_A0_PL = simulA0_PL.Ts.h;
Ts_A0_PLR= simulA0_PLR.Ts.h;

C80_A0    = simulA0.C80.h;
C80_A0_PL = simulA0_PL.C80.h;
C80_A0_PLR= simulA0_PLR.C80.h;

D50_A0    = simulA0.D50.h;
D50_A0_PL = simulA0_PL.D50.h;
D50_A0_PLR= simulA0_PLR.D50.h;

% Promedio global sobre los 9 receptores (bandas 1:8)
RT_A0_mean    = mean(RT_A0(1:8,   :), 2, 'omitnan');
RT_A0_PL_mean = mean(RT_A0_PL(1:8,:), 2, 'omitnan');
RT_A0_PLR_mean= mean(RT_A0_PLR(1:8,:),2, 'omitnan');

Ts_A0_mean    = mean(Ts_A0(1:8,   :), 2, 'omitnan');
Ts_A0_PL_mean = mean(Ts_A0_PL(1:8,:), 2, 'omitnan');
Ts_A0_PLR_mean= mean(Ts_A0_PLR(1:8,:),2, 'omitnan');

C80_A0_mean    = mean(C80_A0(1:8,   :), 2, 'omitnan');
C80_A0_PL_mean = mean(C80_A0_PL(1:8,:), 2, 'omitnan');
C80_A0_PLR_mean= mean(C80_A0_PLR(1:8,:),2, 'omitnan');

D50_A0_mean    = mean(D50_A0(1:8,   :), 2, 'omitnan');
D50_A0_PL_mean = mean(D50_A0_PL(1:8,:), 2, 'omitnan');
D50_A0_PLR_mean= mean(D50_A0_PLR(1:8,:),2, 'omitnan');

%% 8.1 Curvas comparativas (promedio sala) para RT, Ts, C80 y D50

% --- RT60 ---
figure; hold on; grid on;
plot(x, RT_A0_mean,    '-o', 'Color',[0.0 0.25 0.85],'LineWidth',1.5);
plot(x, RT_A0_PL_mean, '-s', 'Color',[0.1 0.55 1.00],'LineWidth',1.5);
plot(x, RT_A0_PLR_mean,'-^', 'Color',[0.0 0.70 0.80],'LineWidth',1.5);
xticks(x); xticklabels(string(fc_oct)); xlim([x(1) x(end)]);
xlabel('Frequency band [Hz]');
ylabel('T_R [s]');
title('RT_{60} – A0 vs A0\_PLASTER vs A0\_PLASTER\_REFLECTOUR (simulated)');
legend({'A0 – original','A0 – plaster','A0 – plaster + reflectour'}, ...
       'Location','best');

% --- Ts ---
figure; hold on; grid on;
plot(x, Ts_A0_mean,    '-o', 'Color',[0.0 0.25 0.85],'LineWidth',1.5);
plot(x, Ts_A0_PL_mean, '-s', 'Color',[0.1 0.55 1.00],'LineWidth',1.5);
plot(x, Ts_A0_PLR_mean,'-^', 'Color',[0.0 0.70 0.80],'LineWidth',1.5);
xticks(x); xticklabels(string(fc_oct)); xlim([x(1) x(end)]);
xlabel('Frequency band [Hz]');
ylabel('t_s [s]');
title('t_s – A0 vs A0\_PLASTER vs A0\_PLASTER\_REFLECTOUR (simulated)');
legend({'A0 – original','A0 – plaster','A0 – plaster + reflectour'}, ...
       'Location','best');

% --- C80 ---
figure; hold on; grid on;
plot(x, C80_A0_mean,    '-o', 'Color',[0.0 0.25 0.85],'LineWidth',1.5);
plot(x, C80_A0_PL_mean, '-s', 'Color',[0.1 0.55 1.00],'LineWidth',1.5);
plot(x, C80_A0_PLR_mean,'-^', 'Color',[0.0 0.70 0.80],'LineWidth',1.5);
xticks(x); xticklabels(string(fc_oct)); xlim([x(1) x(end)]);
xlabel('Frequency band [Hz]');
ylabel('C_{80} [dB]');
title('C_{80} – A0 vs A0\_PLASTER vs A0\_PLASTER\_REFLECTOUR (simulated)');
legend({'A0 – original','A0 – plaster','A0 – plaster + reflectour'}, ...
       'Location','best');

% --- D50 ---
figure; hold on; grid on;
plot(x, D50_A0_mean,    '-o', 'Color',[0.0 0.25 0.85],'LineWidth',1.5);
plot(x, D50_A0_PL_mean, '-s', 'Color',[0.1 0.55 1.00],'LineWidth',1.5);
plot(x, D50_A0_PLR_mean,'-^', 'Color',[0.0 0.70 0.80],'LineWidth',1.5);
xticks(x); xticklabels(string(fc_oct)); xlim([x(1) x(end)]);
xlabel('Frequency band [Hz]');
ylabel('D_{50} [%]');
title('D_{50} – A0 vs A0\_PLASTER vs A0\_PLASTER\_REFLECTOUR (simulated)');
legend({'A0 – original','A0 – plaster','A0 – plaster + reflectour'}, ...
       'Location','best');

%% 8.2 AEI, STI ponderado y AQR sintético SOLO para simulados (3 variantes A0)

sources_mat    = {'A0_original','A0_plaster','A0_plaster_reflectour'};
simStructs_mat = {simulA0,      simulA0_PL,  simulA0_PLR};
nSm = numel(sources_mat);

% Ponderaciones (misma tabla que antes)
W = [ ...
    0.50  0.35  0.15;  % Uso en Vivo (Instrumental)
    0.40  0.45  0.15;  % Coro en Vivo
    0.45  0.40  0.15;  % Ambos (Instrumental + Coro)
    0.30  0.50  0.20]; % Cine

useLabels = {'LiveInstr','Choir','Both','Cinema'};

RT_mean_sim_m  = zeros(nSm,1);
C80_mean_sim_m = zeros(nSm,1);
D50_mean_sim_m = zeros(nSm,1);

for s = 1:nSm
    S = simStructs_mat{s};

    % === RT60 (RT o RTp) ===
    if isfield(S, 'RT')
        RTm = S.RT.h;
    elseif isfield(S, 'RTp')
        RTm = S.RTp.h;
    else
        error('La estructura no contiene RT ni RTp para el escenario %s.', sources_mat{s});
    end

    % bandas predominantes 125–2000 Hz
    mask_RT = (fc_oct >= 125 & fc_oct <= 2000);
    vals_RT = RTm(mask_RT, :); 
    vals_RT = vals_RT(:);
    RT_mean_sim_m(s) = mean(vals_RT(~isnan(vals_RT)));

    % === C80 (500–4000 Hz) ===
    C80m = S.C80.h;
    mask_C = (fc_oct >= 500 & fc_oct <= 4000);
    vals_C80 = C80m(mask_C, :);
    vals_C80 = vals_C80(:);
    C80_mean_sim_m(s) = mean(vals_C80(~isnan(vals_C80)));

    % === D50 (500–4000 Hz) ===
    D50m = S.D50.h;
    mask_D = (fc_oct >= 500 & fc_oct <= 4000);
    vals_D50 = D50m(mask_D, :);
    vals_D50 = vals_D50(:);
    D50_mean_sim_m(s) = mean(vals_D50(~isnan(vals_D50)));
end

% Normalización 0–1 en las tres variantes simuladas
all_RT_m  = RT_mean_sim_m;
all_C80_m = C80_mean_sim_m;
all_D50_m = D50_mean_sim_m;

RT_min_m  = min(all_RT_m);   RT_max_m  = max(all_RT_m);
C80_min_m = min(all_C80_m);  C80_max_m = max(all_C80_m);
D50_min_m = min(all_D50_m);  D50_max_m = max(all_D50_m);

RT_norm_m  = (RT_mean_sim_m  - RT_min_m)  ./ max(RT_max_m -RT_min_m,  eps);
C80_norm_m = (C80_mean_sim_m - C80_min_m) ./ max(C80_max_m-C80_min_m, eps);
D50_norm_m = (D50_mean_sim_m - D50_min_m) ./ max(D50_max_m-D50_min_m, eps);

paramNorm_m = [RT_norm_m, C80_norm_m, D50_norm_m];  % nSm x 3

nU = numel(useLabels);
AEI_m  = zeros(nSm, nU);
STIw_m = zeros(nSm, 1);
AQR_m  = zeros(nSm, 1);

for s = 1:nSm
    v = paramNorm_m(s,:);  % [RT C80 D50] normalizados
    for u = 1:nU
        AEI_m(s,u) = sum(W(u,:) .* v);
    end
    % STI ponderado = uso Cine
    STIw_m(s) = AEI_m(s,4);
    % AQR sintético = media de los 4 usos
    AQR_m(s)  = mean(AEI_m(s,:));
end

% Tabla de resumen para materiales
AEI_Live_m  = AEI_m(:,1);
AEI_Choir_m = AEI_m(:,2);
AEI_Both_m  = AEI_m(:,3);
STIw_Cine_m = STIw_m;
AQR_col_m   = AQR_m;

T_indices_mat = table( ...
    sources_mat.', ...
    AEI_Live_m, AEI_Choir_m, AEI_Both_m, STIw_Cine_m, AQR_col_m, ...
    'VariableNames', { ...
        'Scenario', ...
        'AEI_Live', 'AEI_Choir', 'AEI_Both', ...
        'STI_weighted_Cinema', 'AQR_synthetic'});

disp('=== Acoustic indices for material variants (A0 base vs plaster vs plaster+reflectour) ===');
disp(T_indices_mat);
