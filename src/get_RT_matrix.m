function RT = get_RT_matrix(S)
    if isfield(S, 'RT')
        RT = S.RT.h;
    elseif isfield(S, 'RTp')
        RT = S.RTp.h;
    else
        error('Estructura no contiene RT ni RTp.');
    end
end