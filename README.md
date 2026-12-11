# rk.stringr: String Manipulation Tools for RKWard

![Version](https://img.shields.io/badge/Version-0.2.0-blue.svg)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
![RKWard](https://img.shields.io/badge/Platform-RKWard-green)
[![R Linter](https://github.com/AlfCano/rk.stringr/actions/workflows/lintr.yml/badge.svg)](https://github.com/AlfCano/rk.stringr/actions/workflows/lintr.yml)
![AI Gemini](https://img.shields.io/badge/AI-Gemini-4285F4?logo=googlegemini&logoColor=white)

This repository contains the source code for `rk.stringr`, an RKWard plugin package that provides a user-friendly graphical interface for the powerful `stringr` package. This plugin brings modern, consistent, and intuitive string manipulation directly into your RKWard workflow.

It is designed for common data cleaning and preparation tasks, allowing you to perform a wide range of text transformations without writing code. A key design feature is that all operations are vectorized and **preserve the length of the input data**, making them safe and predictable to use when transforming single vectors or entire batches of columns in a data frame.

---

## What's New in Version 0.2.0

*   **Batch Operations on Data Frames:** All 5 components now support processing multiple columns simultaneously (`multi = TRUE`). Optionally specify a **New column suffix** (e.g., `_clean`, `_num`) to append transformed columns, or leave it blank to overwrite columns in place. Matrix outputs (`str_locate`, `str_match`, `str_split_fixed`) and list outputs (`str_split`, `str_extract_all`) are cleanly formatted into data frame columns.
*   **Smart Auto-Focus:** Selecting an optional `Data Frame` automatically filters the left variable selector to show only columns from that dataset. Leaving the Data Frame field blank preserves full compatibility with standalone vectors.
*   **Standardized 3-Tab UI:** Reorganized all 5 dialogs into clean **Data**, **Options**, and **Output** tabs with persistent data previews.
*   **Negative Indexing (`str_sub`):** Enabled negative start/end positions in *Extract from Strings* (e.g., `-1` for the last character).
*   **Regex Escaping & Fast Previews:** Improved escaping for backslashes and quotes in regular expressions (`cleanStr`), and limited data frame previews to the first 50 rows for instant responsiveness.

---

## 🌍 Internationalization

As of version 0.2.0, this plugin is fully localized. The interface automatically adapts to the language settings of your RKWard installation.

**Supported Languages:**
*   🇺🇸 **English** (Default)
*   🇪🇸 **Spanish** (`es`)
*   🇫🇷 **French** (`fr`)
*   🇩🇪 **German** (`de`)
*   🇧🇷 **Portuguese** (Brazil) (`pt_BR`)

---

## Features

The plugin is organized into 5 modules accessible from the RKWard menu, each supporting both standalone vectors and batch data frame columns:

### Detect & Locate Matches
Use regular expressions to find patterns within your text.
- Check if strings contain a pattern (`str_detect`).
- Verify if strings start or end with specific text (`str_starts`, `str_ends`).
- Count the number of times a pattern occurs (`str_count`).
- Find the exact start and end positions of matches (`str_locate`, `str_locate_all`).

### Mutate Strings
Easily change the case of your text for standardization.
- Convert to `lower`, `UPPER`, `Title`, or `Sentence` case.

### Extract from Strings
Pull out specific pieces of your strings.
- Extract substrings by positive or negative character position (`str_sub`).
- Extract text that matches a pattern, including all matches or specific capture groups (`str_extract`, `str_extract_all`, `str_match`).

### Split Strings
Break strings into multiple pieces based on a delimiter.
- Split strings into substrings (`str_split`).
- Split strings into a fixed number of columns (`str_split_fixed`).

### Manage String Length
Standardize the length and padding of your strings.
- Get the number of characters in each string (`str_length`).
- Remove leading/trailing and excess internal whitespace (`str_trim`, `str_squish`).
- Pad strings with characters to a uniform length (`str_pad`).
- Truncate strings that are too long (`str_trunc`).

---

## 📊 Practical Example: Batch Extracting Numbers from Messy Text

A very common data-cleaning scenario is extracting numeric digits embedded inside messy codes, invoice IDs, or mixed text columns. Let's create a quick sample table in the **R Console**:

```R
df_codes <- data.frame(
  sku_id  = c("ab34c5xyz", "id459", "FAC2026"),
  ref_tag = c("item-12-A", "box-08-Z", "lot-990-B"),
  stringsAsFactors = FALSE
)
```

### Method A: Extract Numbers Mixed with Text (`str_extract`)
1. Go to **Data > String Manipulation (stringr) > Extract from Strings**.
2. In the **Data** tab:
   * Select `df_codes` in **Data Frame (Optional, for Batch & Auto-Focus)** (notice the left panel auto-focuses on `sku_id` and `ref_tag`).
   * Add both `sku_id` and `ref_tag` to **String variable(s) or vector** to transform them in batch.
3. In the **Options** tab, choose **Extract first matching group (`str_extract`)** and enter one of these patterns:
   * **First single digit:** `[0-9]` *(e.g., `"ab34c5xyz"` → `"3"`)*
   * **First full number:** `[0-9]+` *(e.g., `"ab34c5xyz"` → `"34"`)*
   * **Last single digit at the end:** `[0-9]$` *(e.g., `"id459"` → `"9"`)*
   * **Last single digit anywhere (even with letters after it):** `[0-9](?=[^0-9]*$)` *(e.g., `"ab34c5xyz"` → `"5"`)*
   * **Last full number anywhere (even with letters after it):** `[0-9]+(?=[^0-9]*$)` *(e.g., `"ab34c5xyz"` → `"5"` / `"lot-990-B"` → `"990"`)*
   * **Last $N$ digits at the end (e.g., last 3):** `[0-9]{3}$` *(e.g., `"FAC2026"` → `"026"`)*
   * *(Tip: To extract **all** separate numbers in a string, switch the function to `str_extract_all` with pattern `[0-9]+`).*
4. In the **Output** tab:
   * Set **New column suffix** to `_num` (this keeps the original columns and creates `sku_id_num` and `ref_tag_num`).
   * Click **Preview** to inspect the result, then click **Submit**.

### Method B: Extract by Fixed Position (`str_sub` with Negative Indices)
When codes have fixed positions at the beginning or end of the string (such as `"FAC2026"`):
1. Select **Extract by position (`str_sub`)** in the **Options** tab.
2. Negative numbers count backwards from the end of the string:
   * **First character:** `Start = 1`, `End = 1`
   * **Last character:** `Start = -1`, `End = -1`
   * **Last 3 characters:** `Start = -3`, `End = -1` *(e.g., `"FAC2026"` → `"026"`)*

*(Note: `stringr` always returns text strings—such as `"026"`—preserving leading zeros for IDs. If you need to run mathematical calculations afterward, convert the resulting column with `as.numeric()` in R).*

---

## Installation

### From R-Universe (Recommended)
```R
install.packages('rk.stringr', repos = c('https://alfcano.r-universe.dev', 'https://cloud.r-project.org'))
```

### With `remotes` (GitHub)
You can install this plugin directly from the repository using the `remotes` package in R:

```R
local({
## Preparar
require(remotes)
## Computar
  install_github(
    repo="AlfCano/rk.stringr"
  )
## Imprimir el resultado
rk.header ("Resultados de Instalar desde git")
})
```

### Manual Installation
1.  Download this repository as a `.zip` file.
2.  In RKWard, go to **Settings -> R Packages -> Install package(s) from local zip file(s)** and select the downloaded file.
3.  Restart RKWard.

---

## Usage

Once installed, the plugin components can be found in the RKWard menu under:

**Data > String Manipulation (stringr)**

From there, you can select the desired operation (e.g., "Mutate Strings", "Split Strings", etc.) to open its 3-tab dialog window (**Data**, **Options**, **Output**).

---

## Dependencies

-   **RKWard:** Version 0.7.0 or greater.
-   **R:** Version 3.5.0 or greater.
-   **R Package:** `stringr` (version 1.4.0 or greater), which will be installed from CRAN if not already present.

---

## Author & License

*   **Author:** Alfonso Cano (<alfonso.cano@correo.buap.mx>)
*   **Assisted by:** Gemini, a large language model from Google.
*   **License:** GPL (>= 3)
