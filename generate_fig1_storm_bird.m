function generate_fig1_storm_bird
    % Reference: "Beyond the Logistic Map: Visualizing Adaptive Chaos and Algorithmic Sublimity"
    % Figure 1: Storm Bird
    % Core Algorithm: Cosine Map Variant
    % Sequence Logic: Standard ABAB periodic switching

    % --- Configuration ---
    WIDTH = 2048;
    HEIGHT = 2048;
    MAX_ITERATION = 256; % For color mapping depth
    
    % Parameter Space (Reference: Section 2.1)
    Y_MIN = -10; Y_MAX = 10;
    X_MIN = -10; X_MAX = 10;
    
    % Simulation Settings
    WARMUP_STEPS = 120;
    CALC_STEPS = 120;
    
    % --- Initialization ---
    x_space = linspace(X_MIN, X_MAX, WIDTH);
    y_space = linspace(Y_MIN, Y_MAX, HEIGHT);
    [X_GRID, Y_GRID] = meshgrid(x_space, y_space);
    
    lyapunov_map = zeros(HEIGHT, WIDTH);
    h_wait = waitbar(0, 'Rendering Fig 1: Storm Bird...');
    
    tic;
    
    % --- Main Loop ---
    for n = 1:HEIGHT
        for m = 1:WIDTH
            % Map pixel to parameter pair (a, b) represented as complex c
            c = X_GRID(n,m) + 1i * Y_GRID(n,m);
            
            % Initial State
            x = 0.5;
            r = 0;
            
            % Phase 1: System Warm-up (Discard Transients)
            % Sequence: ABAB (Discrete switching between Real and Imag parts)
            count = 1;
            for t = 1:WARMUP_STEPS
                if count == 3; count = 1; end
                if count == 1; r = real(c); end
                if count == 2; r = imag(c); end
                count = count + 1;
                
                % Mapping Function: x_{n+1} = cos(r * sec(x_n))
                % Note: 1/cos(x) is sec(x)
                x = cos(r * (1/cos(x)));
            end
            
            % Phase 2: Lyapunov Exponent Calculation
            lambda_sum = 0;
            count = 1; % Reset sequence counter if needed, or continue
            for t = 1:CALC_STEPS
                if count == 3; count = 1; end
                if count == 1; r = real(c); end
                if count == 2; r = imag(c); end
                count = count + 1;
                
                % Update State
                x = cos(r * (1/cos(x)));
                % Calculate Derivative for Stability Metric
                % f(x) = cos(r * sec(x))
                % f'(x) = -sin(r * sec(x)) * (r * sec(x) * tan(x))
                deriv = -(r * sin(x) * sin(r * (1/cos(x)))) / (cos(x)^2);
                
                lambda_sum = lambda_sum + log2(abs(deriv));
            end
            
            % Normalize Lyapunov value
            lambda_avg = lambda_sum / CALC_STEPS;
            
            % --- Visualization: Linear Color Mapping ---
            % Using specific magic number "4.0018" as normalization factor
            lyapunov_map(n,m) = ((4.0018 - abs(lambda_avg)) / 4.0018) * 256;
        end
        waitbar(n/HEIGHT, h_wait);
    end
    toc;
    close(h_wait);
    
    % --- Rendering ---
    % Note: Requires external slanCM package. 
    % Fallback: colormap(jet) if slanCM is missing.
    try
        cmap = 1 - slanCM('ice'); 
    catch
        cmap = 1 - hot(MAX_ITERATION);
    end
    
    figure;
    imagesc(lyapunov_map);
    colormap(cmap);
    axis off;
    
    imwrite(uint8(lyapunov_map), cmap, 'Fig1_StormBird.png');
end