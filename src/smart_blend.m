function final_img = smart_blend(img_focus, img_bg, row_offset, col_offset)
    if nargin < 3
        row_offset = 0;
    end
    if nargin < 4
        col_offset = 0;
    end

    [M, N, C] = size(img_focus);
    img_bg_resized = imresize(img_bg, [M, N]);

    img_gray = rgb2gray(img_focus);
    img_double = im2double(img_gray);

    levels = 64;
    img_quantized = round(img_double * (levels - 1)) / (levels - 1);

    F = fft2(img_quantized);
    F_shift = fftshift(F);

    [X, Y] = meshgrid(1:N, 1:M);
    D = sqrt((X - N/2).^2 + (Y - M/2).^2);
    cutoff = 70;
    H_high = double(D > cutoff);

    G_shift = F_shift .* H_high;
    filtered_img = real(ifft2(ifftshift(G_shift)));

    th = 0.022;
    binary_img = (filtered_img >= th);

    binary_img(1:5, :) = 0;
    binary_img(end-4:end, :) = 0;
    binary_img(:, 1:5) = 0;
    binary_img(:, end-15:end) = 0;

    binary_clean = bwareaopen(binary_img, 500);
    binary_clean = bwmorph(binary_clean, 'bridge');
    se = strel('disk', 1);
    binary_clean = imclose(binary_clean, se);

    se_safe = strel('disk', 2);
    safe_edges = imdilate(binary_clean, se_safe);

    bg_mask = zeros(M, N);
    bg_mask(1, :) = 1;
    bg_mask(M, :) = 1;
    bg_mask(:, 1) = 1;
    bg_mask(:, N) = 1;

    changed = true;
    while changed
        changed = false;
        for i = 2:M-1
            for j = 2:N-1
                if bg_mask(i, j) == 0 && safe_edges(i, j) == 0
                    if bg_mask(i-1, j) == 1 || bg_mask(i+1, j) == 1 || bg_mask(i, j-1) == 1 || bg_mask(i, j+1) == 1
                        bg_mask(i, j) = 1;
                        changed = true;
                    end
                end
            end
        end
        for i = M-1:-1:2
            for j = N-1:-1:2
                if bg_mask(i, j) == 0 && safe_edges(i, j) == 0
                    if bg_mask(i-1, j) == 1 || bg_mask(i+1, j) == 1 || bg_mask(i, j-1) == 1 || bg_mask(i, j+1) == 1
                        bg_mask(i, j) = 1;
                        changed = true;
                    end
                end
            end
        end
    end

    filled_fat = ~bg_mask;
    final_filled = imerode(filled_fat, se_safe);
    smoothed_mask = imgaussfilt(double(final_filled), 1.5);

    final_img = im2double(img_bg_resized);
    fg_double_color = im2double(img_focus);

    for i = 1:M
        for j = 1:N
            tr = i + row_offset;
            tc = j + col_offset;
            if tr >= 1 && tr <= M && tc >= 1 && tc <= N
                alpha = smoothed_mask(i, j);
                if alpha > 0
                    for c = 1:C
                        final_img(tr, tc, c) = alpha * fg_double_color(i, j, c) + (1 - alpha) * final_img(tr, tc, c);
                    end
                end
            end
        end
    end
end
