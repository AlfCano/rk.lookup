# rk.lookup: Lookup and Vlookup for RKWard

![Version](https://img.shields.io/badge/Version-0.0.1-orange)
![License](https://img.shields.io/badge/License-GPLv3-blue.svg)
![AI Assistance](https://img.shields.io/badge/Created%20with-Gemini-4E86F8)

**rk.lookup** is an external plug-in for [RKWard](https://rkward.kde.org/) that provides a Graphical User Interface (GUI) for mapping values from a dictionary to a target dataset. It leverages the CRAN package `lookup` to offer both a flexible vector-based approach and a familiar Excel-style VLOOKUP interface, making data merging and reference coding significantly easier for users transitioning from spreadsheets.

## Features

### 1. Two Lookup Methods
*   **Vector Lookup (Base Style):** 
    *   explicitly define the Target vector (`x`), the Key vector (`match`), and the Return Value vector (`value`).
    *   Ideal when keys and values are in different dataframes or independent vectors.
*   **VLOOKUP (Excel Style):**
    *   Mimics the standard spreadsheet formula: `=VLOOKUP(lookup_value, table_array, col_index)`.
    *   Select a whole dataframe as the dictionary and specify the column index (or name) to return.

### 2. Smart "No Match" Handling
*   **Custom Return Values:** Instead of strictly returning `NA` for missing keys, you can define a custom fallback value (e.g., "Unknown", "0", "None").
*   **Type Safety:** The plugin handles the replacement logic safely to prevent common "coercion" errors found when mixing types in base R.

### 3. User Interface
*   **Live Preview:** Instantly view the first 50 rows of your target vector alongside the calculated lookup result to verify accuracy before saving.
*   **Integrated Menu:** Located conveniently under the **Data** menu.

## Dependencies

This plugin relies on the following R packages:
*   `lookup`
*   `rkwarddev` (for development/building)

## Installation

### Method 1: Installing from GitHub (Recommended)
You can install the latest version directly from GitHub using the `devtools` or `remotes` package in R:

```r
library(devtools) # or library(remotes)
install_github("AlfCano/rk.lookup")
```

### Method 2: Building from Source (Development)
If you are running the generation script provided in RKWard:

1.  Open the `rk.lookup` generation script in RKWard.
2.  Run the script.
3.  Execute the installation commands printed in the R Console:
    ```r
    rk.updatePluginMessages(path=".")
    devtools::install(".")
    ```
4.  Restart RKWard or go to **Settings > Configure RKWard > Plugins** and reload the configuration.

## Usage Guide

The plugin adds a new entry to the main menu under:
**Data > Lookup / Vlookup**

### Example 1: Excel-Style VLOOKUP
#### Scenario
You have a sales table (`my_sales`) with a `product_id`, and a reference dictionary dataframe (`product_dict`) containing `id` (col 1) and `product_name` (col 2).


```{R}
# 1. The Dictionary (Reference Table)
# ID: 1, 2, 3 correspond to Apple, Banana, Cherry
dict_df <- data.frame(
  id = c(1, 2, 3),
  name = c("Apple", "Banana", "Cherry"),
  stringsAsFactors = FALSE
)

# 2. The Target (Data to lookup)
# Contains IDs 1, 2, and 5 (5 does not exist in the dictionary)
my_data <- data.frame(
  order_id = c(101, 102, 103, 104),
  product_id = c(2, 1, 5, 2) # Banana, Apple, Unknown, Banana
)

# View them to confirm
rk.edit(dict_df)
rk.edit(my_data)

```

1.  Navigate to **Data > Lookup / Vlookup**.
2.  **Method:** Select **"Excel Style (lookup::vlookup)"**.
3.  **Lookup Value (Target):** Select `my_sales$product_id`.
4.  **Dictionary Dataframe:** Select `product_dict`.
5.  **Result Column:** Enter `2` (to return the product name).
6.  **Lookup Column:** Enter `1` (the ID column in the dictionary).
7.  **No Match Options:** 
    *   Enter `"Unknown"` in **Custom No-Match Value**.
    *   Ensure **Treat as Character** is checked.
8.  **Preview:** Check the preview window to ensure IDs are being replaced by names.
9.  **Save Result as:** Enter `prod_names`.
10. Click **Submit**.

### Example 2: Vector Lookup
#### Scenario
You have two separate vectors of equal length acting as a map, or columns in different, unrelated dataframes.

1.  Navigate to **Data > Lookup / Vlookup**.
2.  **Method:** Select **"Vector (lookup::lookup)"**.
3.  **Target Vector (x):** Select the column you want to label (e.g., `survey$code`).
4.  **Key Vector:** Select the vector containing the codes (e.g., `codes_vec`).
5.  **Value Vector:** Select the vector containing the labels (e.g., `labels_vec`).
6.  **Save Result as:** Enter `survey_labels`.
7.  Click **Submit**.

## Troubleshooting

*   **"NAs introduced by coercion":** This warning usually happens if you try to replace `NA` values in a numeric column with a character string (e.g., "None"). The plugin attempts to handle this, but be aware that the resulting vector will be converted to Character type.
*   **Variable Selection:** Remember to expand dataframes in the left-side list (click the arrow `>`) to select specific columns for the Vector method.
*   **Type Mismatch:** Ensure your Target vector and Key vector are of the same type (e.g., both Numeric or both Character). Looking up a number `1` in a list of characters `"1"` may fail depending on strictness.

## Author
**Alfonso Cano**  
Benemérita Universidad Autónoma de Puebla  
License: GPL (>= 3)

---
*This plugin was developed with the assistance of **Gemini**, a large language model by Google.*

