img_focus = imread('images/subject.jpg');
img_bg = imread('images/background.jpg');

composite_centered = smart_blend(img_focus, img_bg);
composite_shifted = smart_blend(img_focus, img_bg, 150, 250);

figure;
subplot(1, 3, 1); imshow(img_focus); title('Original Subject');
subplot(1, 3, 2); imshow(composite_centered); title('Alpha Blended Composite');
subplot(1, 3, 3); imshow(composite_shifted); title('Relocated Composite');
