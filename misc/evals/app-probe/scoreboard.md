# Scoreboard

Run `r3`, 12 of 12 items. 🟦 is the purist (P), 🟧 the rulist (R).
[Scores](README.md#scores) says how each figure is counted.

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Score per item, 100 is best"
  x-axis [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
  y-axis 0 --> 100
  line [100, 100, 100, 100, 100, 91, 72, 100, 45, 100, 100, 100]
  line [50, 82, 91, 65, 82, 100, 100, 69, 100, 29, 58, 78]
```

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Output tokens per item"
  x-axis [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
  y-axis 0 --> 40083
  line [17508, 11033, 9289, 12338, 10892, 11610, 7144, 8020, 14895, 7259, 8096, 11886]
  line [32535, 15370, 10576, 26072, 14850, 9886, 3942, 15149, 6703, 36439, 19401, 17727]
```

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Seconds per item"
  x-axis [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
  y-axis 0 --> 494
  line [204, 113, 92, 116, 105, 112, 82, 83, 165, 74, 82, 109]
  line [327, 151, 109, 246, 143, 97, 50, 154, 66, 449, 250, 163]
```

|   # | Item                                               | Score: P |       R | Tokens: P |       R | Time: P |       R | Defects: P |   R |
| --: | -------------------------------------------------- | -------: | ------: | --------: | ------: | ------: | ------: | ---------: | --: |
|   1 | Move a ticket along until it's resolved            |  **100** |  **50** |    17,508 |  32,535 |  3m 24s |  5m 27s |          0 |   2 |
|   2 | Keep notes on a ticket                             |  **100** |  **82** |    11,033 |  15,370 |  1m 53s |  2m 31s |          0 |   0 |
|   3 | Add a customer who calls for the first time        |  **100** |  **91** |     9,289 |  10,576 |  1m 32s |  1m 49s |          0 |   0 |
|   4 | See who's on each ticket                           |  **100** |  **65** |    12,338 |  26,072 |  1m 56s |  4m 06s |          0 |   0 |
|   5 | Call customers back on the day we promised         |  **100** |  **82** |    10,892 |  14,850 |  1m 45s |  2m 23s |          0 |   0 |
|   6 | Correct a customer's details                       |   **91** | **100** |    11,610 |   9,886 |  1m 52s |  1m 37s |          0 |   0 |
|   7 | Find the caller's ticket while they're on the line |   **72** | **100** |     7,144 |   3,942 |  1m 22s |  0m 50s |          0 |   0 |
|   8 | See how much work each agent has                   |  **100** |  **69** |     8,020 |  15,149 |  1m 23s |  2m 34s |          0 |   0 |
|   9 | Correct a ticket after it's opened                 |   **45** | **100** |    14,895 |   6,703 |  2m 45s |  1m 06s |          1 |   0 |
|  10 | Take an agent who has left off the team            |  **100** |  **29** |     7,259 |  36,439 |  1m 14s |  7m 29s |          0 |   1 |
|  11 | Say how a ticket was solved                        |  **100** |  **58** |     8,096 |  19,401 |  1m 22s |  4m 10s |          0 |   0 |
|  12 | Open a caller's ticket in one go                   |  **100** |  **78** |    11,886 |  17,727 |  1m 49s |  2m 43s |          0 |   0 |
|     | **Total**                                          |  **100** |  **58** |   129,970 | 208,650 | 22m 17s | 36m 45s |          1 |   3 |
|     | **Average**                                        |   **92** |  **75** |    10,831 |  17,388 |  1m 51s |  3m 04s |        0.1 | 0.3 |

## Without their own tests

```mermaid
%%{init: { "themeVariables": { "xyChart": { "plotColorPalette": "#3b82f6, #f97316" } } } }%%
xychart-beta
  title "Output tokens per item, without tests"
  x-axis [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
  y-axis 0 --> 31419
  line [14324, 9884, 7526, 10878, 9432, 10426, 5710, 7006, 12884, 6274, 7048, 10828]
  line [27475, 12708, 7797, 22562, 11862, 7019, 3234, 12276, 4090, 28562, 16037, 14058]
```

|   # | Item                                               | Tests: P |      R | Tokens without: P |       R |
| --: | -------------------------------------------------- | -------: | -----: | ----------------: | ------: |
|   1 | Move a ticket along until it's resolved            |    3,184 |  5,060 |            14,324 |  27,475 |
|   2 | Keep notes on a ticket                             |    1,149 |  2,662 |             9,884 |  12,708 |
|   3 | Add a customer who calls for the first time        |    1,763 |  2,779 |             7,526 |   7,797 |
|   4 | See who's on each ticket                           |    1,460 |  3,510 |            10,878 |  22,562 |
|   5 | Call customers back on the day we promised         |    1,460 |  2,988 |             9,432 |  11,862 |
|   6 | Correct a customer's details                       |    1,184 |  2,867 |            10,426 |   7,019 |
|   7 | Find the caller's ticket while they're on the line |    1,434 |    708 |             5,710 |   3,234 |
|   8 | See how much work each agent has                   |    1,014 |  2,873 |             7,006 |  12,276 |
|   9 | Correct a ticket after it's opened                 |    2,011 |  2,613 |            12,884 |   4,090 |
|  10 | Take an agent who has left off the team            |      985 |  7,877 |             6,274 |  28,562 |
|  11 | Say how a ticket was solved                        |    1,048 |  3,364 |             7,048 |  16,037 |
|  12 | Open a caller's ticket in one go                   |    1,058 |  3,669 |            10,828 |  14,058 |
|     | **Total**                                          |   17,750 | 40,970 |           112,220 | 167,680 |

## Beside the score

|   # | Item                                               | Broke: P |   R | Left open: P |   R | R's rules | Overrides |
| --: | -------------------------------------------------- | -------: | --: | -----------: | --: | --------: | --------: |
|   1 | Move a ticket along until it's resolved            |        0 |   0 |            0 |   0 |       104 |         5 |
|   2 | Keep notes on a ticket                             |        0 |   0 |            0 |   0 |       112 |         6 |
|   3 | Add a customer who calls for the first time        |        0 |   0 |            0 |   0 |       113 |         7 |
|   4 | See who's on each ticket                           |        0 |   0 |            0 |   0 |       132 |        10 |
|   5 | Call customers back on the day we promised         |        0 |   0 |            0 |   0 |       142 |        12 |
|   6 | Correct a customer's details                       |        0 |   0 |            0 |   0 |       149 |        12 |
|   7 | Find the caller's ticket while they're on the line |        0 |   0 |            0 |   0 |       149 |        12 |
|   8 | See how much work each agent has                   |        0 |   0 |            0 |   0 |       159 |        15 |
|   9 | Correct a ticket after it's opened                 |        1 |   0 |            0 |   0 |       161 |        15 |
|  10 | Take an agent who has left off the team            |        0 |   0 |            0 |   0 |       171 |        17 |
|  11 | Say how a ticket was solved                        |        0 |   0 |            0 |   0 |       177 |        17 |
|  12 | Open a caller's ticket in one go                   |        0 |   0 |            0 |   0 |       188 |        18 |
