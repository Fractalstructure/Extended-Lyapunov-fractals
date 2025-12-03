function generate_fig5_singularity_memory
    % Reference: "Beyond the Logistic Map"
    % Figure 5: Singularity Memory
    % Sequence Strategy: State-Dependent Adaptive Sequence
    % r_n = a * sin(x_n) + b * x_n^2
    
    % NOTE on Pseudo-Lyapunov Exponent (See Appendix 2 of Paper):
    % Technically, since r depends on x, the chain rule requires dr/dx.
    % However, the paper explicitly treats r as a constant during derivative
    % calculation to create the "Pseudo-Lyapunov" aesthetic.
    
    WIDTH = 2048;
    HEIGHT = 1024; % Height differs in this figure
    
    Y_MIN = -10; Y_MAX = 10;
    X_MIN = -20; X_MAX = 20; % Expanded X range
    
    WARMUP_STEPS = 100;
    CALC_STEPS = 120;
    
    x_space = linspace(X_MIN, X_MAX, WIDTH);
    y_space = linspace(Y_MIN, Y_MAX, HEIGHT);
    [X_GRID, Y_GRID] = meshgrid(x_space, y_space);
    
    lyapunov_map = zeros(HEIGHT, WIDTH);
    h_wait = waitbar(0, 'Rendering Fig 5: Singularity Memory...');
    
    tic;
    
    for n = 1:HEIGHT
        for m = 1:WIDTH
            c = X_GRID(n,m) + 1i * Y_GRID(n,m);
            x = 0.5;
            r = 0;
            
            % Phase 1: Warm-up (Feedback Loop)
            for t = 1:WARMUP_STEPS
                % r becomes a function of current state x
                r = real(c) * sin(x) + imag(c) * (x^2);
                
                x = cos(r * (1/cos(x)));
            end
            
            % Phase 2: Calculation ("Pseudo-Lyapunov")
            lambda_sum = 0;
            for t = 1:CALC_STEPS
                % Update r based on state
                r = real(c) * sin(x) + imag(c) * (x^2);
                
                sec_x = 1/cos(x);
                x_next = cos(r * sec_x);
                
                % Derivative Calculation
                % We intentionally omit the dr/dx term 
                % artistic definition of Pseudo-Lyapunov Exponent.
                deriv = -(r * sin(x) * sin(r * sec_x)) / (cos(x)^2);
                
                lambda_sum = lambda_sum + log2(abs(deriv));
                x = x_next;
            end
            
            lambda_avg = lambda_sum / CALC_STEPS;
            
            % --- Visualization ---
            % Magic Number for Normalization: 2.76
            lyapunov_map(n,m) = ((2.76 - abs(lambda_avg)) / 2.76) * 256;
        end
        waitbar(n/HEIGHT, h_wait);
    end
    toc;
    close(h_wait);
    
    try
        cmap = 1 - slanCM(65);
    catch
        cmap = 1 - bone(256);
    end
    
    figure;
    imagesc(lyapunov_map);
    colormap(cmap);
    axis off;
    imwrite(uint8(lyapunov_map), cmap, 'Fig5_SingularityMemory.png');
end