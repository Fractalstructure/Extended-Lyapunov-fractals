function generate_fig2_event_horizon
    % Reference: "Beyond the Logistic Map"
    % Figure 2: Event Horizon
    % Core Algorithm: Generalized Beverton-Holt Model
    % Mapping: x_{n+1} = (r * x_n) / (1 + x_n^p)

    % --- Configuration ---
    WIDTH = 2048;
    HEIGHT = 2048;
    
    % Parameter Space
    Y_MIN = -10; Y_MAX = 10;
    X_MIN = -10; X_MAX = 10;
    
    WARMUP_STEPS = 120;
    CALC_STEPS = 120;
    P_EXPONENT = 5; % The exponent 'p' in the Beverton-Holt model
    
    % --- Initialization ---
    x_space = linspace(X_MIN, X_MAX, WIDTH);
    y_space = linspace(Y_MIN, Y_MAX, HEIGHT);
    [X_GRID, Y_GRID] = meshgrid(x_space, y_space);
    
    lyapunov_map = zeros(HEIGHT, WIDTH);
    h_wait = waitbar(0, 'Rendering Fig 2: Event Horizon...');
    
    tic;
    
    for n = 1:HEIGHT
        for m = 1:WIDTH
            c = X_GRID(n,m) + 1i * Y_GRID(n,m);
            x = 0.5;
            r = 0;
            
            % Phase 1: Warm-up
            count = 1;
            for t = 1:WARMUP_STEPS
                if count == 3; count = 1; end
                if count == 1; r = real(c); end
                if count == 2; r = imag(c); end
                count = count + 1;
                
                % Beverton-Holt Mapping
                denom = 1 + (x^P_EXPONENT);
                x = (r * x) / denom;
            end
            
            % Phase 2: Calculation
            lambda_sum = 0;
            % Reset count logic implicitly by continuing or resetting
            for t = 1:CALC_STEPS
                if count == 3; count = 1; end
                if count == 1; r = real(c); end
                if count == 2; r = imag(c); end
                count = count + 1;
                
                % Calculate Derivative
                % f'(x) uses quotient rule.
                % Code implementation: k = (r*(1+x^p) - r*p*x^p) / (1+x^p)^2
                x_p = x^P_EXPONENT;
                denom = 1 + x_p;
                
                % Update state
                x_next = (r * x) / denom;
                
                % Derivative calculation
                deriv = (r * denom - r * P_EXPONENT * x_p) / (denom^2);
                
                lambda_sum = lambda_sum + log2(abs(deriv));
                x = x_next;
            end
            
            lambda_avg = lambda_sum / CALC_STEPS;
            
            % --- Visualization ---
            % Magic Number for Normalization: 1
            lyapunov_map(n,m) = (abs(lambda_avg) / 1.0) * 256;
        end
        waitbar(n/HEIGHT, h_wait);
    end
    toc;
    close(h_wait);
    
    try
        cmap = slanCM(58);
    catch
        cmap = hot(256);
    end
    
    figure;
    imagesc(lyapunov_map);
    colormap(cmap);
    axis off;
    imwrite(uint8(lyapunov_map), cmap, 'Fig2_EventHorizon.png');
end