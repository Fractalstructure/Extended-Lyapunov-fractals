function generate_fig4_horizon
    % Reference: "Beyond the Logistic Map"
    % Figure 4: Horizon
    % Sequence Strategy: Algorithmic Collage (Conditional Branching)
    % Uses Modulo arithmetic to force logic ruptures

    WIDTH = 2048;
    HEIGHT = 2048;
    
    Y_MIN = -10; Y_MAX = 10;
    X_MIN = -10; X_MAX = 10;
    
    WARMUP_STEPS = 120;
    CALC_STEPS = 120;
    
    x_space = linspace(X_MIN, X_MAX, WIDTH);
    y_space = linspace(Y_MIN, Y_MAX, HEIGHT);
    [X_GRID, Y_GRID] = meshgrid(x_space, y_space);
    
    lyapunov_map = zeros(HEIGHT, WIDTH);
    h_wait = waitbar(0, 'Rendering Fig 4: Horizon...');
    
    tic;
    
    for n = 1:HEIGHT
        for m = 1:WIDTH
            c = X_GRID(n,m) + 1i * Y_GRID(n,m);
            x = 0.5;
            r = 0;
            
            % Phase 1: Warm-up with Modulo Logic
            for t = 1:WARMUP_STEPS
                rem_val = mod(t, 3);
                if rem_val == 0
                    r = real(c) * log(1 + t);
                elseif rem_val == 1
                    r = imag(c) * sqrt(t);
                else
                    r = (real(c) + imag(c)) / 2;
                end
                
                x = cos(r * (1/cos(x)));
            end
            
            % Phase 2: Calculation
            lambda_sum = 0;
            for t = 1:CALC_STEPS
                % Logic Rupture sequence
                rem_val = mod(t, 3);
                if rem_val == 0
                    r = real(c) * log(1 + t);
                elseif rem_val == 1
                    r = imag(c) * sqrt(t);
                else
                    r = (real(c) + imag(c)) / 2;
                end
                
                sec_x = 1/cos(x);
                x_next = cos(r * sec_x);
                
                deriv = -(r * sin(x) * sin(r * sec_x)) / (cos(x)^2);
                
                lambda_sum = lambda_sum + log2(abs(deriv));
                x = x_next;
            end
            
            lambda_avg = lambda_sum / CALC_STEPS;
            
            % --- Visualization ---
            % Magic Number for Normalization: 3.4
            lyapunov_map(n,m) = ((3.4 - abs(lambda_avg)) / 3.4) * 256;
        end
        waitbar(n/HEIGHT, h_wait);
    end
    toc;
    close(h_wait);
    
    try
        cmap = 1 - slanCM(70);
    catch
        cmap = 1 - gray(256);
    end
    
    figure;
    imagesc(lyapunov_map);
    colormap(cmap);
    axis off;
    imwrite(uint8(lyapunov_map), cmap, 'Fig4_Horizon.png');
end