function extract_multiple_objects(img_focus, output_dir)
    if nargin < 2
        output_dir = 'results';
    end
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
    end

    [M, N, C] = size(img_focus);

    img_gray = rgb2gray(img_focus);
    img_double = im2double(img_gray);
    levels = 32;
    img_quantized = round(img_double * (levels - 1)) / (levels - 1);

    F = fft2(img_quantized);
    F_shift = fftshift(F);

    [X, Y] = meshgrid(1:N, 1:M);
    D = sqrt((X - N/2).^2 + (Y - M/2).^2);
    cutoff = 80;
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

    fuse_radius = max(8, round(min(M, N) * 0.025));
    se_fuse = strel('disk', fuse_radius);

    thick_edges = imdilate(binary_clean, se_fuse);
    filled_objects = imfill(thick_edges, 'holes');
    solid_mask = imerode(filled_objects, se_fuse);

    min_obj_area = round(M * N * 0.01);
    clean_mask = bwareaopen(solid_mask, min_obj_area);

    [labeled_mask, num_objects] = bwlabel(clean_mask);

    if num_objects == 0
        disp('No foreground objects detected.');
        return;
    end

    props = regionprops(labeled_mask, 'BoundingBox', 'Area');
    max_area = max([props.Area]);

    fg_double = im2double(img_focus);
    valid_count = 0;

    for k = 1:num_objects
        if props(k).Area >= 0.05 * max_area
            valid_count = valid_count + 1;

            single_mask = (labeled_mask == k);
            smoothed_mask = imgaussfilt(double(single_mask), 1.5);

            extracted_full = zeros(M, N, C, 'double');
            for c = 1:C
                extracted_full(:, :, c) = fg_double(:, :, c) .* smoothed_mask;
            end

            bbox = ceil(props(k).BoundingBox);
            r1 = max(1, bbox(2));
            r2 = min(M, bbox(2) + bbox(4) - 1);
            c1 = max(1, bbox(1));
            c2 = min(N, bbox(1) + bbox(3) - 1);

            cropped_subject = extracted_full(r1:r2, c1:c2, :);

            output_name = fullfile(output_dir, sprintf('extracted_subject_%d.png', valid_count));
            imwrite(cropped_subject, output_name);

            figure;
            imshow(cropped_subject);
            title(['Extracted Subject ', num2str(valid_count)]);
        end
    end

    fprintf('Extraction complete: %d object(s) saved to %s.\n', valid_count, output_dir);
end
