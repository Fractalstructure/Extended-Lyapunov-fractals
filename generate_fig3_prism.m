function generate_fig3_prism
    % Reference: "Beyond the Logistic Map"
    % Figure 3: Prism
    % Sequence Strategy: Temporal Dynamics (Sinusoidal Switching)
    % r_n = a + (b - a) * [0.5 + 0.5 * sin(omega * n * dt)]

    WIDTH = 2048;
    HEIGHT = 2048;
    
    Y_MIN = -10; Y_MAX = 10;
    X_MIN = -10; X_MAX = 10;
    
    WARMUP_STEPS = 100;
    CALC_STEPS = 120;
    
    x_space = linspace(X_MIN, X_MAX, WIDTH);
    y_space = linspace(Y_MIN, Y_MAX, HEIGHT);
    [X_GRID, Y_GRID] = meshgrid(x_space, y_space);
    
    lyapunov_map = zeros(HEIGHT, WIDTH);
    h_wait = waitbar(0, 'Rendering Fig 3: Prism...');
    
    tic;
    
    for n = 1:HEIGHT
        for m = 1:WIDTH
            c = X_GRID(n,m) + 1i * Y_GRID(n,m);
            x = 0.5;
            r = 0;
            
            % Phase 1: Warm-up with Sinusoidal Mixing
            for t = 1:WARMUP_STEPS
                % "Liquid" transition logic
                sine_mod = 0.5 + 0.5 * sin(2 * pi * (t * 0.01));
                r = real(c) + (imag(c) - real(c)) * sine_mod;
                
                x = cos(r * (1/cos(x)));
            end
            
            % Phase 2: Calculation
            lambda_sum = 0;
            for t = 1:CALC_STEPS
                sine_mod = 0.5 + 0.5 * sin(2 * pi * (t * 0.01));
                r = real(c) + (imag(c) - real(c)) * sine_mod;
                
                sec_x = 1/cos(x);
                x_next = cos(r * sec_x);
                
                % Derivative of Cosine Map
                deriv = -(r * sin(x) * sin(r * sec_x)) / (cos(x)^2);
                
                lambda_sum = lambda_sum + log2(abs(deriv));
                x = x_next;
            end
            
            lambda_avg = lambda_sum / CALC_STEPS; 
            
            % --- Visualization ---
            % Magic Number for Normalization: 2.5
            lyapunov_map(n,m) = ((2.5 - abs(lambda_avg)) / 2.5) * 256;
        end
        waitbar(n/HEIGHT, h_wait);
    end
    toc;
    close(h_wait);
    
    try
        cmap = 1 - slanCM(87);
    catch
        cmap = 1 - hot(256);
    end
    
    figure;
    imagesc(lyapunov_map);
    colormap(cmap);
    axis off;
    imwrite(uint8(lyapunov_map), cmap, 'Fig3_Prism.png');
end