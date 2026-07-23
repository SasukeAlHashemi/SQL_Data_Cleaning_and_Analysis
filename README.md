## Data Cleaning and Analaysis of raw healthcare data using SQL

## Overview
This project cleans and analyzes a messy, synthetic healthcare dataset (~1,000 patient visit records) using MySQL. The raw data contained inconsistent formats, placeholder values, missing data, and duplicate records — this project documents the full cleaning process and derives basic patient risk insights from the cleaned data.

## Dataset
Source: https://github.com/eyowhite/Messy-dataset/blob/main/healthcare_messy_data.csv
~1,000 rows, 9 original columns: Patient Name, Age, Gender, Condition, Medication, Visit Date, Blood Pressure, Cholesterol, Email, Phone Number

## Data Quality Issues Found
- **Age**: mixed data types — numeric values, `'nan'` strings, and word-form entries (e.g., "forty")
- **Condition / Medication**: `'None'`/`'NONE'` used inconsistently — some genuinely meaningful, some representing missing data
- **Visit Date**: five different date formats mixed within a single column (e.g., `MM/DD/YYYY`, `YYYY.MM.DD`, `Month D, YYYY`)
- **Blood Pressure**: stored as a single text field (`systolic/diastolic`) instead of usable numeric values
- **Cholesterol**: contained `'NaN'` placeholder text instead of true NULLs
- **Email / Phone Number**: dominated by a small set of repeated generic placeholder values rather than real per-patient data
- **Duplicates**: exact full-row duplicates present; a naive Patient Name + Visit Date grouping produced false positives due to the dataset lacking a unique patient ID

## Cleaning Steps
1. Converted `'nan'`/`'NaN'`/`'None'` placeholder text to true `NULL` values, column by column
2. Standardized word-form Age entries and cast Age to `INT`
3. Parsed and standardized five different date formats into a single `DATE` type column using `STR_TO_DATE()` with pattern matching
4. Split `Blood Pressure` into separate `Systolic_BP` and `Diastolic_BP` integer columns
5. Investigated duplicate records: found that grouping by Patient Name + Visit Date alone produced false-positive duplicate groups (e.g., one group had 25 rows sharing a name/date but 25 distinct sets of clinical values). Adjusted approach to only remove true exact full-row duplicates using `ROW_NUMBER()` + `PARTITION BY` across all fields
6. Added a computed `Risk_Status` column flagging patients with high blood pressure and/or high cholesterol

## Known Limitations
- Email and Phone Number columns contain only a handful of repeated generic placeholder values, not real per-patient data — excluded from analysis
- Cholesterol values in this dataset only range from 160–220, never reaching the standard clinical "high" threshold of 240 — used the borderline-high threshold (≥200) instead for risk analysis
- Dataset has no unique patient/visit ID, limiting fully confident duplicate resolution in edge cases (e.g., 2 record pairs matched on every field except Gender)

## Sample Analysis
- Identified patients with high blood pressure (systolic ≥140 or diastolic ≥90): 233 records
- Identified patients meeting borderline-high cholesterol (≥200) and high BP simultaneously
- Flagged all patients with a computed risk category (Normal / High BP / High Cholesterol / Both)

## Tools
MySQL Workbench