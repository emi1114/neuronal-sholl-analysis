# Neuronal Morphology Analysis: Fiji/ImageJ and Python

A reproducible workflow for neuronal image preprocessing, binary mask generation, Sholl analysis, and quantitative data visualization.

This repository combines two complementary tools:

1. **Fiji/ImageJ macros** for preparing neuronal masks and performing batch Sholl analysis.
2. **A Python Jupyter Notebook** for reading individual Sholl profiles, calculating morphological metrics, visualizing the data, and exporting tables.

The example dataset is organized into three conditions: **CTRL**, **GBH 0.1**, and **GLY 0.1**.

## Repository contents

| File or folder | Description |
|---|---|
| `01_generate_neuronal_masks.ijm` | Semi-automated image preprocessing and neuronal mask generation |
| `02_batch_sholl_analysis.ijm` | Batch Sholl analysis of binary masks using Fiji's Legacy Sholl Analysis |
| `sholl_analysis_notebook.ipynb` | Python workflow for metrics, figures, statistics, and GraphPad-compatible tables |
| `requirements.txt` | Python package dependencies |
| `.gitignore` | Excludes generated analysis outputs and Python cache files |
| `examples/` | Example microscopy images, masks, and Sholl CSV files for three conditions |

## Example dataset organization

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

- **original_images/**: original microscopy acquisitions (`.czi`), included as supplementary examples where available. They are not read directly by the mask-generation macro.
- **max_projection/**: maximum-projection TIFF images used as input for mask generation.
- **mask/**: binary neuronal masks generated in Fiji.
- **results/**: individual `Sholl-Profiles.csv` files and the accumulated `Sholl-Results.csv` from the corresponding condition.

The example files are provided to demonstrate the workflow and the expected input/output formats. The macros themselves do not depend on the example condition names; input and output folders are selected when each macro is run.

# Part I. Fiji/ImageJ workflow

## Requirements

- [Fiji](https://fiji.sc/) (ImageJ distribution).
- **Legacy Sholl Analysis** plugin.

## 1. Neuronal mask generation

**Macro:** `01_generate_neuronal_masks.ijm`

### Input

A folder containing maximum-intensity projection images in TIFF format.

Use an input folder containing only the intended images: the macro iterates through the folder listing and does not filter file extensions.

### Processing steps

For each image, the macro:

1. Opens the image and creates a duplicate.
2. Converts the duplicate to 8-bit.
3. Enhances contrast (0.40% saturated pixels; normalization enabled).
4. Subtracts background using a rolling-ball radius of 50 pixels.
5. Applies smoothing.
6. Initializes thresholding with **Default dark**, then pauses for manual threshold adjustment.
7. Converts the thresholded image to a binary mask.
8. Pauses for manual drawing of neuronal processes using a white pencil with a width of 3 pixels.
9. Runs **Analyze Particles** with a size range of 10–Infinity and displays the resulting masks.
10. Pauses for manual removal of unwanted particles and definition of a straight-line ROI from the soma center to the longest process.

### Output

One cleaned TIFF mask per input image, using this naming pattern:

`OriginalImageName-Mask limpia.tif`

### User interaction and precautions

This macro is **semi-automated**. Threshold adjustment, process drawing, debris removal, and ROI definition require user input.

**Important:** the macro uses `Close All` after saving each mask. This closes all open image windows in Fiji, including images that may have been open before running the macro. Save or close other work before execution.

## 2. Batch Sholl analysis

**Macro:** `02_batch_sholl_analysis.ijm`

### Input

A folder containing the binary neuronal TIFF masks produced during the first stage. The macro accepts `.tif` and `.tiff` extensions (case-insensitive).

The masks must retain the ROI information required by the established image-preparation workflow.

### Analysis settings

The macro invokes **Legacy: Sholl Analysis (From Image)...** using:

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

The macro exports two CSV types to the selected results folder:

- **Individual profiles:** one `ImageName-Sholl-Profiles.csv` per analyzed image.
- **Accumulated results:** one `Sholl-Results.csv` table for the batch, with one row per analyzed neuron.

Run the macro separately for each experimental condition to obtain a separate accumulated results table for each condition. Individual profile tables and image windows opened during processing are closed automatically; the accumulated **Sholl Results** table remains open at the end.

# Part II. Python analysis and visualization

## Requirements

Python 3 and the packages listed in `requirements.txt`:

- NumPy
- pandas
- Matplotlib
- SciPy
- statsmodels

The notebook is designed to run in Jupyter Notebook or JupyterLab.

### Install dependencies

From the project environment, install the required packages with:

```bash
pip install -r requirements.txt
```

## 3. Run the Sholl analysis notebook

**Notebook:** `sholl_analysis_notebook.ipynb`

The notebook reads the individual `Sholl-Profiles.csv` files from:

- `examples/CTRL/results/`
- `examples/GBH_0.1/results/`
- `examples/GLY_0.1/results/`

It reads the `Radius` and `Inters.` columns from each individual profile. The accumulated `Sholl-Results.csv` table is not used to reconstruct the Sholl curves.

### Project path configuration

In the first setup cell, edit only `PROJECT_DIR` if the repository is stored in a different location on your computer. The input and output paths are built automatically from this folder.

For example:

```python
PROJECT_DIR = Path(r"D:\\path\\to\\neuronal-sholl-analysis")
```

The notebook creates an `analysis_output/` folder in the project directory when it runs. This generated folder is excluded from Git version control by `.gitignore`.

## 4. Metrics calculated

The notebook calculates nine metrics for each individual Sholl profile:

| Metric | Description |
|---|---|
| AUC | Area under the Sholl curve, calculated using trapezoidal integration |
| Total | Sum of intersections across radii |
| Proximal (0–50 µm) | Sum of intersections at radii ≤50 µm |
| Intermediate (50–100 µm) | Sum of intersections at radii >50 and ≤100 µm |
| Distal (>100 µm) | Sum of intersections at radii >100 µm |
| Maximum intersections | Maximum number of intersections in the profile |
| Critical radius | Radius at which the maximum number of intersections occurs |
| Sholl slope | Slope of the linear regression of radius against log(intersections + 1) |
| Sholl R² | Coefficient of determination for that regression |

## 5. Visualizations and exported tables

The notebook generates:

**Figures**
- `Sholl_mean_SEM.png`: mean Sholl profile ± SEM for each condition.
- `Sholl_individual_profiles.png`: individual Sholl profiles.
- `Sholl_heatmap_0_50.png` and `Sholl_heatmap_0_35.png`: heatmaps using two fixed color scales for visual comparison.
- `Sholl_violin_plots_all_metrics.png`: violin plots for the nine calculated metrics.

**Tables**
- `Sholl_summary_all_metrics.csv`: calculated metrics for each individual profile.
- `ANOVA_results.csv`: one-way ANOVA results for the metrics.
- `Tukey_results_all_metrics.csv`: consolidated Tukey HSD comparisons.
- `GraphPad_import/`: separate CSV files formatted for import into GraphPad Prism.

All Python-generated figures and tables are saved inside `analysis_output/`.

## Suggested workflow

1. Prepare maximum-projection TIFF images.
2. Run `01_generate_neuronal_masks.ijm` and complete the manual mask-preparation steps.
3. Review and save the resulting binary masks.
4. Run `02_batch_sholl_analysis.ijm` separately for each condition.
5. Open `sholl_analysis_notebook.ipynb` in Jupyter and set `PROJECT_DIR` in the first setup cell.
6. Execute the notebook cells in order to calculate metrics, generate figures, and export tables.

## Reproducibility notes

- The example dataset demonstrates the expected folder structure and file formats.
- Manual steps are part of mask generation and should be applied consistently.
- The Fiji macro parameters and Python metric definitions are documented above.
- Keep track of Fiji, plugin, and Python package versions when reproducing the workflow with other datasets.
- Generated outputs are reproducible from the input profiles and notebook; they are therefore excluded from the repository by `.gitignore`.

## Software and languages

- **Image processing:** Fiji / ImageJ
- **Macros:** ImageJ Macro Language (`.ijm`)
- **Data processing and visualization:** Python
- **Interactive analysis:** Jupyter Notebook
- **Sholl plugin:** Legacy Sholl Analysis
