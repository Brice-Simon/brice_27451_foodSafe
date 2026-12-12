# Phase IV — CSV Profiling Summary

Based on the profiling transcript supplied on 12 December 2026. Original files were read without modification.

| Measure | Inspections | Violations |
|---|---:|---:|
| Rows | 67,573 | 313,675 |
| Columns | 20 | 25 |
| File size | 15.96 MB | 103.51 MB |
| Unique key candidate | serial_number (67,573) | row_id (313,675) |
| Duplicate key candidates | 0 | 0 |
| Facility IDs | 13,545 | 13,195 |
| Owner IDs | 11,786 | 11,502 |
| Employee IDs | 143 | 140 |
| Service codes | 2 | 2 |
| Blank grade values | 4 | 57 |

Additional observations: violation codes 79; max violation description 87 chars; max status 20; max points string 2; max row_id 13. The pair `(serial_number, violation_code)` had zero duplicates in the profile output.

## Implementation consequences
- Use serial_number as the inspection PK and row_id as the occurrence PK.
- Do not use record_id as a key; Phase II profiling identifies it as non-unique.
- Keep all identifiers and ZIP as text.
- Convert activity_date to DATE and score/points to NUMBER on normalized load.
- Convert blank grade/program_name to NULL.
- Document facility spelling resolution; do not silently overwrite raw sources.
- Do not insert owner_name into the normalized OWNER table; use a generated anonymised owner_label.
- The 103.51 MB violations CSV exceeds GitHub's ordinary 100 MiB single-file limit. Use instructor-approved LFS or external-source handling if repository upload is required.
