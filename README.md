# FFT-Based Object Segmentation & Alpha Blending (MATLAB)

A frequency-domain image processing toolkit in **MATLAB** for foreground object segmentation, background replacement via alpha blending, spatial relocation, and automatic multi-object extraction—without relying on RGB color-difference heuristics or deep learning. Developed for the *Signals & Systems* course at the **University of Tehran**.

## Methodology

1. **Grayscale Quantization:** Reduces intensity levels (64 or 32 levels) to suppress subtle background gradients before spectral analysis.
2. **2D FFT High-Pass Filtering:** Applies a circular ideal high-pass mask ($D(u,v) > D_0$) in the shifted 2D DFT domain (`fft2`/`fftshift`) to isolate sharp in-focus object edges from blurred backgrounds.
3. **Morphological Cleanup & Mask Filling:** Removes border artifacts and small blobs (`bwareaopen`), bridges broken contours (`bwmorph`/`imclose`), and fills interior regions via bidirectional boundary flood-fill or adaptive morphological closing (`imdilate` → `imfill` → `imerode`).
4. **Gaussian Edge Feathering & Alpha Blending:** Applies a 2D Gaussian filter (`imgaussfilt`) to build a soft matte $\alpha \in [0,1]$ and composites the subject onto any background with optional `(row_offset, col_offset)` translation:

$$P_{\text{final}} = \alpha \cdot P_{\text{subject}} + (1 - \alpha) \cdot P_{\text{background}}$$

5. **Multi-Object Extraction:** Labels connected components (`bwlabel`), filters noise via relative area thresholding, and crops/exports each subject using `regionprops`.
   ## Visual Results

### 1. Single-Object Segmentation Pipeline (2D FFT + Custom Fill + Gaussian Feathering)

**Step 1 — Quantization & Spectral Edge Extraction:**
![Quantized Image and Edges](results/q2g.png)

**Step 2 — Bidirectional Fill & Solid Mask Generation:**
![Mask Filling Pipeline](results/q2h.png)

**Step 3 — Gaussian Edge Feathering:**
![Gaussian Smoothed Mask](results/q2i.png)

**Step 4 — Final Extracted Subject:**
![Final Extracted Eagle](results/q2j.jpg)

---

### 2. Automatic Multi-Object Extraction

| Subject 1 | Subject 2 | Subject 3 |
| :---: | :---: | :---: |
| ![Subject 1](results/q2n1.png) | ![Subject 2](results/q2n2.png) | ![Subject 3](results/q2n3.jpg) |

## Usage

### Single-Object Segmentation & Relocation
```matlab
addpath('src');
img_focus = imread('images/subject.jpg');
img_bg = imread('images/background.jpg');
out = smart_blend(img_focus, img_bg, 150, 250);
imshow(out);
```

### Multi-Object Extraction
```matlab
addpath('src');
img_multi = imread('images/multi_objects.jpg');
extract_multiple_objects(img_multi, 'results');
```

## Project Structure

```text
├── src/
│   ├── smart_blend.m
│   ├── extract_multiple_objects.m
│   ├── demo_single_object.m
│   └── demo_multi_object.m
├── .gitignore
└── README.md
```
