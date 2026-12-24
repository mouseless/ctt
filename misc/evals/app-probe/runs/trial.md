# The trial's scoreboard

Three items, 2026-12-24. 🟦 is the purist (P), 🟧 the rulist (R).
[Scores](../README.md#scores) says how each figure is counted.

The trial checked the probe itself, so its result doesn't count. Before the
third item the rulist's guide changed: it tries a component by itself, then
checks its pages by their JSON.

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Score per item, 100 is best"
  x-axis [1, 2, 3]
  y-axis 0 --> 100
  line [100, 100, 94]
  line [71, 83, 89]
```

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Output tokens per item"
  x-axis [1, 2, 3]
  y-axis 0 --> 49765
  line [24773, 15565, 13585]
  line [45240, 21561, 20341]
```

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Seconds per item"
  x-axis [1, 2, 3]
  y-axis 0 --> 663
  line [504, 243, 321]
  line [602, 311, 265]
```

|   # | Item                                       | Score: P |      R | Tokens: P |      R | Requests: P |   R | Time: P |       R | Defects: P |   R |
| --: | ------------------------------------------ | -------: | -----: | --------: | -----: | ----------: | --: | ------: | ------: | ---------: | --: |
|   1 | Work a ticket through to resolved          |  **100** | **71** |    24,773 | 45,240 |          19 |  28 |  8m 24s | 10m 02s |          2 |   3 |
|   2 | Take on a caller who isn't a customer yet  |  **100** | **83** |    15,565 | 21,561 |           6 |  12 |  4m 03s |  5m 11s |          0 |   0 |
|   3 | Keep track of what's been done on a ticket |   **94** | **89** |    13,585 | 20,341 |           7 |  10 |  5m 21s |  4m 25s |          0 |   0 |
|     | **Total**                                  |  **100** | **76** |    53,923 | 87,142 |          32 |  50 | 17m 48s | 19m 38s |          2 |   3 |
|     | **Average**                                |   **98** | **81** |    17,974 | 29,047 |          11 |  17 |  5m 56s |  6m 33s |        0.7 |   1 |

## Beside the score

|   # | Item                                       | Broke: P |   R | Left open: P |   R | R's rules | One-offs |
| --: | ------------------------------------------ | -------: | --: | -----------: | --: | --------: | -------: |
|   1 | Work a ticket through to resolved          |        1 |   1 |            0 |   0 |       132 |        4 |
|   2 | Take on a caller who isn't a customer yet  |        0 |   0 |            0 |   0 |       135 |        4 |
|   3 | Keep track of what's been done on a ticket |        0 |   0 |            0 |   0 |       142 |        4 |
