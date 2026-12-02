# Neuronal Morphology Analysis: Mask Generation and Sholl Analysis

Fiji/ImageJ macros for preparing neuronal binary masks and performing batch Sholl analysis on microscopy images.

## Overview

This repository contains two independent macros that can be used sequentially as a two-stage workflow:

1. **Mask generation:** preprocess maximum-projection TIFF images and create manually curated binary neuronal masks.
2. **Sholl analysis:** batch-process the masks with the Legacy Sholl Analysis plugin and export individual profiles plus an accumulated results table.

The workflow was developed for neuronal morphology analysis in fluorescence microscopy images. Mask preparation includes manual user interaction; Sholl analysis is automated across the selected input folder.

## Repository contents

| File | Description |
|---|---|
| `01_generate_neuronal_masks.ijm` | Image preprocessing and manual mask generation |
| `02_batch_sholl_analysis.ijm` | Batch Sholl analysis and CSV export |
| `README.md` | Project documentation |
| `examples/` | Example microscopy images, masks, and Sholl outputs from three experimental conditions |

## Example dataset organization

The example data are organized by experimental condition. Each condition contains the original microscopy acquisitions (where provided), maximum-projection TIFF images, binary masks, and Sholl analysis outputs.

```text
examples/
├── CTRL/
│   ├── original_images/
│   ├── max_projection/
│   ├── mask/
│   └── results/
├── GBH_0.1/
│   ├── original_images/
│   ├── max_projection/
│   ├── mask/
│   └── results/
└── GLY_0.1/
    ├── original_images/
    ├── max_projection/
    ├── mask/
    └── results/
```

Folder descriptions:

- **original_images/**: original microscopy acquisitions (`.czi`), included as supplementary source examples where available. These files are not read directly by the mask-generation macro.
- **max_projection/**: maximum-projection TIFF images used as input for the mask-generation macro.
- **mask/**: binary neuronal masks generated during the first stage.
- **results/**: individual Sholl profile CSV files and the accumulated Sholl Results CSV for that condition.

The example folders contain representative data for CTRL, GBH 0.1, and GLY 0.1 conditions. The macros themselves are independent of these folder names; the user selects the input and output folders when running them.

## Requirements

- [Fiji](https://fiji.sc/) (ImageJ distribution).
- **Legacy Sholl Analysis** plugin, available in Fiji.
- Maximum-projection TIFF images for the mask-generation macro.
- Binary TIFF masks for the Sholl-analysis macro.

## 1. Neuronal mask generation

**Macro:** `01_generate_neuronal_masks.ijm`

### Input

A folder containing TIFF images corresponding to maximum-intensity projections of neuronal images.

> The macro iterates through the items returned by Fiji's folder listing and does not filter file extensions. Use an input folder containing only the intended image files.

### Processing steps

For each image, the macro:

1. Opens the original image and duplicates it.
2. Converts the duplicate to 8-bit.
3. Enhances contrast (0.40% saturated pixels; normalization enabled).
4. Subtracts background using a rolling-ball radius of 50 pixels.
5. Applies smoothing.
6. Initializes thresholding with **Default dark**, then pauses for manual threshold adjustment.
7. Converts the thresholded image to a binary mask.
8. Pauses for manual drawing of neuronal processes using a white pencil with a width of 3 pixels.
9. Runs **Analyze Particles** with a size range of 10–Infinity and displays the resulting masks.
10. Pauses for manual removal of unwanted particles and for drawing a straight-line ROI from the soma center to the longest process.

### Output

A cleaned TIFF mask is saved for each input image using this naming pattern:

`OriginalImageName-Mask limpia.tif`

### User interaction

This macro is **semi-automated**, not fully automated. Threshold adjustment, process drawing, debris removal, and ROI definition require user input at the prompts.

**Important:** the macro uses `Close All` after saving each mask. This closes all open image windows in Fiji, including images that may have been open before running the macro. Close or save other work before executing it.

## 2. Batch Sholl analysis

**Macro:** `02_batch_sholl_analysis.ijm`

### Input

A folder containing the binary neuronal TIFF masks produced by the first macro. The macro accepts filenames ending in `.tif` or `.tiff` (case-insensitive).

The masks must retain the ROI information required by the established image-preparation workflow.

### Analysis settings

The macro invokes **Legacy: Sholl Analysis (From Image)...** with the following settings:

| Parameter | Value |
|---|---:|
| Starting radius | 10 |
| Ending radius | 550 |
| Radius step | 10 |
| Number of samples | 1 |
| Integration | Mean |
| Enclosing | 1 |
| Primary branches | 10 |
| Normalizer | Area |
| Polynomial fitting | Best fitting degree |

The macro does not request creation or saving of a Sholl overlay.

### Outputs

The macro creates two CSV output types in the selected results folder.

**A. Individual Sholl profiles**

One profile CSV is saved for each processed image:

`ImageName-Sholl-Profiles.csv`

**B. Accumulated Sholl results**

A single CSV is saved at the end of the batch:

`Sholl-Results.csv`

This table accumulates the rows generated by the Sholl plugin across the images processed in that run. Each row corresponds to an analyzed neuron. When processing folders organized by experimental condition, run the macro separately for each condition to obtain a separate accumulated results file for each one.

At the end of processing, the macro closes image windows opened during the batch and closes each individual profile table after export. The accumulated **Sholl Results** table is saved once and remains open.

## Suggested workflow

1. Prepare a folder containing the maximum-projection TIFF images.
2. Run `01_generate_neuronal_masks.ijm` and complete the manual steps for each image.
3. Check the generated binary masks and preserve them in a separate folder.
4. Run `02_batch_sholl_analysis.ijm` on the mask folder.
5. Keep the individual profile CSVs and the accumulated Sholl Results CSV as analysis outputs.

## Reproducibility notes

- The macro parameters are recorded above to make the analysis settings transparent.
- Manual steps are part of the mask-generation workflow and may influence the resulting masks.
- Keep a record of the Fiji version, plugin version, image scale, and any changes to analysis settings when applying the workflow to a new dataset.
- These macros automate image processing and plugin execution; they do not replace visual quality control of the masks or statistical analysis of the exported data.

## Software and language

- **Software:** Fiji / ImageJ
- **Macro language:** ImageJ Macro Language (`.ijm`)
- **Analysis plugin:** Legacy Sholl Analysis
