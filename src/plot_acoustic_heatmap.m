function plot_acoustic_heatmap(acousticData, roomCoords, paramName, sourceName)
%PLOT_ACOUSTIC_HEATMAP Generate a 2D/3D heatmap for acoustic parameters.
%
%   acousticData : vector of parameter values at each receiver (Nx1)
%   roomCoords   : [x,y] or [x,y,z] matrix of receiver coordinates (Nx2 or Nx3)
%   paramName    : parameter name ('RT', 'D50', 'C80', 'TS', or other)
%   sourceName   : label for the source / case, shown in the title

    % Parameter-dependent label and colormap
    switch upper(paramName)
        case 'RT'
            paramLabel = 'Reverberation time T_R [s]';
            cmap = parula; % or jet, hot, etc.
        case 'D50'
            paramLabel = 'Definition D_{50} [%]';
            cmap = jet;
        case 'C80'
            paramLabel = 'Clarity C_{80} [dB]';
            cmap = jet;
        case 'TS'
            paramLabel = 'Centre time t_s [s]';
            cmap = hot;
        otherwise
            paramLabel = paramName;
            cmap = jet;
    end

    figure;
    set(gcf, 'Position', [100 100 800 600]);
    
    % 2D or 3D?
    if size(roomCoords, 2) == 2
        % === 2D MAP ===
        x = roomCoords(:, 1);
        y = roomCoords(:, 2);
        
        % Interpolation grid
        xi = linspace(min(x), max(x), 50);
        yi = linspace(min(y), max(y), 50);
        [XI, YI] = meshgrid(xi, yi);
        
        % Interpolate scattered data
        ZI = griddata(x, y, acousticData, XI, YI, 'natural');
        
        % Heatmap
        contourf(XI, YI, ZI, 20, 'LineStyle', 'none');
        hold on;
        
        % Measurement points
        scatter(x, y, 40, acousticData, 'filled', 'MarkerEdgeColor', 'k');
        
        colormap(cmap);
        hcb = colorbar;
        ylabel(hcb, paramLabel);
        
        xlabel('X [m]');
        ylabel('Y [m]');
        axis equal;
        grid on;
        
    else
        % === 3D MAP ===
        x = roomCoords(:, 1);
        y = roomCoords(:, 2);
        z = roomCoords(:, 3);
        
        % 3D interpolation grid
        xi = linspace(min(x), max(x), 25);
        yi = linspace(min(y), max(y), 25);
        zi = linspace(min(z), max(z), 15);
        [XI, YI, ZI] = meshgrid(xi, yi, zi);
        
        % Interpolate in 3D
        VI = griddata(x, y, z, acousticData, XI, YI, ZI, 'natural');
        
        % Slices
        slice(XI, YI, ZI, VI, ...
              [min(xi), max(xi)], ...
              [min(yi), max(yi)], ...
              [min(zi)]);
        
        shading interp;
        hold on;
        
        % Measurement points
        scatter3(x, y, z, 60, acousticData, 'filled', ...
                 'MarkerEdgeColor', 'k', 'LineWidth', 1);
        
        colormap(cmap);
        hcb = colorbar;
        ylabel(hcb, paramLabel);
        
        xlabel('X [m]');
        ylabel('Y [m]');
        zlabel('Z [m]');
        axis equal;
        grid on;
    end
    
    title(sprintf('Acoustic map – %s\n%s', sourceName, paramLabel));
    set(gca, 'FontSize', 11);
    
    fprintf('Heatmap generated for %s (%s)\n', paramName, sourceName);
    fprintf('Value range: %.3f to %.3f\n', ...
            min(acousticData), max(acousticData));
end
