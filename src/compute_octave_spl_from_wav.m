function Lp_oct = compute_octave_spl_from_wav(fileList, sens, fc_oct)
%COMPUTE_OCTAVE_SPL_FROM_WAV
%   Compute octave-band SPL for each receiver from impulse responses.
%
%   fileList : cell array of full paths to .wav files {1 x nRec}
%   sens     : sensitivity (Pa per unit). If your signal is already in Pa, use sens = 1.
%   fc_oct   : vector of octave-band centre frequencies (nBands x 1)
%
%   Lp_oct   : matrix [nBands x nRec] with SPL in dB for each band and receiver.

    nRec   = numel(fileList);
    nBands = numel(fc_oct);
    
    Lp_oct = nan(nBands, nRec);
    pref   = 2e-5;   % reference pressure in Pa
    
    for r = 1:nRec
        filename = fileList{r};
        if isempty(filename)
            continue;
        end
        
        [temp, fs] = audioread(filename);
        p_raw = temp(:,1);          % first channel
        p     = p_raw ./ sens;      % in Pa
        
        for b = 1:nBands
            fc = fc_oct(b);
            % 3rd-order octave filter
            [a, bcoef] = octdsgn(fc, fs, 3);
            p_f = filter(a, bcoef, p);
            
            % Equivalent level over the whole signal
            Lp_oct(b, r) = 10 * log10( mean(p_f.^2) / pref^2 );
        end
    end
end
