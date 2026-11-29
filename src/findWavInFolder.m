function filePath = findWavInFolder(basePath, zoomId)
% Busca el primer .WAV dentro de la carpeta basePath/zoomId

    folderPath = fullfile(basePath, zoomId);
    if exist(folderPath, 'dir') ~= 7
        error('Carpeta no encontrada: %s', folderPath);
    end

    d = dir(fullfile(folderPath, '*.WAV'));
    if isempty(d)
        error('No se encontró ningún .WAV en %s', folderPath);
    end

    % Si hay varios, usamos el primero. Si querés, acá podrías filtrar por nombre.
    filePath = fullfile(folderPath, d(1).name);
end
