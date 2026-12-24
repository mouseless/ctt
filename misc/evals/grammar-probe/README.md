# Grammar probe

How well, and at what cost, an agent learns `cttl` from the binary alone,
through `cttt help`, and uses `cttt` itself to check and debug its work. The
first half of the [app probe](../app-probe/README.md): if learning `cttl` is
costly or error-prone, rules lose before pages matter.

## Last v best

Each model's last run against its own best: the lowest TPT among its runs that
passed every task, whatever they scored on B.

| Model  | Last        | TPT |    B | Time | Best        | TPT |   B | Time | TPT, last to best |
| ------ | ----------- | --: | ---: | ---: | ----------- | --: | --: | ---: | ----------------: |
| Opus   | 26-12-23 #3 | 408 | 100% | 230s | 26-12-12 #7 | 371 | 99% | 260s |              +10% |
| Sonnet | 26-12-23 #4 | 230 | 100% | 219s | 26-12-12 #4 | 161 | 96% | 184s |              +43% |
| Haiku  | 26-12-23 #3 |  17 |  96% | 376s | 26-12-23    |  19 | 94% | 422s |              -11% |

## Run stats

|      Run |    Net | Out |  Cost |  TPT | Tools | Req | Time |  A/E |    B | C | F | D |
| -------: | -----: | --: | ----: | ---: | ----: | --: | ---: | ---: | ---: | - | - | - |
|   Son #4 |  88.9K | 34K | 44.5K |  230 |    33 |  30 | 219s | 100% | 100% |   |   |   |
|   Hai #3 | 130.8K | 81K |  3.3K |   17 |    67 |  65 | 376s | 100% |  96% |   | ✗ |   |
|   Son #3 |  87.7K | 38K | 43.8K |  227 |    35 |  33 | 253s | 100% |  99% |   |   |   |
|       #3 |  78.7K | 26K | 78.7K |  408 |    34 |  28 | 230s | 100% | 100% |   |   |   |
|   Son #2 |  87.5K | 34K | 43.8K |  227 |    39 |  36 | 249s | 100% |  99% |   |   |   |
|       #2 |  81.5K | 25K | 81.5K |  423 |    26 |  23 | 217s | 100% | 100% |   |   |   |
|      Hai | 143.6K | 90K |  3.6K |   19 |    66 |  61 | 422s | 100% |  94% |   |   |   |
|      Son | 100.1K | 37K | 50.0K |  259 |    43 |  35 | 253s | 100% |  98% |   |   |   |
| 26-12-23 |  94.4K | 28K | 94.4K |  489 |    40 |  33 | 258s | 100% |  99% |   |   |   |
|   Hai #2 | 148.7K |   — |  3.7K |   21 |    70 |   — | 515s | 100% |  96% |   |   |   |
|   Son #2 |  74.1K |   — | 37.1K |  211 |    64 |   — | 319s | 100% |  99% |   |   |   |
|       #2 |  69.1K |   — | 69.1K |  393 |    35 |   — | 314s | 100% | 100% |   |   |   |
|      Hai | 135.4K |   — |  3.4K |   19 |    56 |   — | 426s | 100% |  91% |   |   |   |
|      Son |  69.1K |   — | 34.5K |  196 |    35 |   — | 225s | 100% | 100% |   |   |   |
| 26-12-21 |  72.1K |   — | 72.1K |  410 |    33 |   — | 279s | 100% |  99% |   |   |   |
|   Hai #7 | 122.9K |   — |  3.1K |   18 |    70 |   — | 425s | 100% |  92% |   | ✗ |   |
|   Son #7 |  58.2K |   — | 29.1K |  165 |    36 |   — | 175s | 100% |  98% |   |   |   |
|       #7 |  65.3K |   — | 65.3K |  371 |    38 |   — | 260s | 100% |  99% |   |   |   |
|   Son #6 |  61.5K |   — | 30.8K |  175 |    43 |   — | 194s | 100% |  98% |   |   |   |
|   Son #5 |  57.2K |   — | 28.6K |  162 |    34 |   — | 196s | 100% |  99% |   |   |   |
|   Son #4 |  56.6K |   — | 28.3K |  161 |    33 |   — | 184s | 100% |  96% |   |   |   |
|   Hai #3 | 100.7K |   — |  2.5K |   14 |    63 |   — | 327s | 100% |  71% |   | ✗ |   |
|   Son #3 |  75.8K |   — | 37.9K |  215 |    63 |   — | 250s | 100% |  91% |   | ✗ |   |
|       #3 |  72.0K |   — | 72.0K |  409 |    41 |   — | 292s | 100% |  95% |   | ✗ |   |
|   Hai #2 | 133.3K |   — |  3.3K |   19 |    38 |   — | 407s | 100% |  98% |   |   |   |
|   Son #2 |  73.3K |   — | 36.7K |  209 |    29 |   — | 262s | 100% | 100% |   | ✗ |   |
|       #2 |  70.5K |   — | 70.5K |  401 |    20 |   — | 251s | 100% | 100% |   |   |   |
|      Hai | 136.2K |   — |  3.4K |   19 |    71 |   — | 488s | 100% |  98% |   |   |   |
|      Son |  72.0K |   — | 36.0K |  205 |    27 |   — | 269s | 100% |  99% |   |   |   |
| 26-12-12 |  69.2K |   — | 69.2K |  393 |    21 |   — | 231s | 100% | 100% |   |   |   |
|   Hai #3 | 134.3K |   — |  3.4K |   22 |    72 |   — | 523s | 100% |  95% |   |   |   |
|   Son #3 |  63.3K |   — | 31.6K |  204 |    39 |   — | 301s | 100% |  99% |   |   |   |
|       #3 |  61.9K |   — | 61.9K |  399 |    52 |   — | 287s | 100% | 100% |   |   |   |
|   Hai #2 | 114.5K |   — |  2.9K |   19 |    46 |   — | 308s | 100% |  96% |   |   |   |
|   Son #2 |  63.5K |   — | 31.8K |  205 |    27 |   — | 211s | 100% |  99% |   |   |   |
|       #2 |  60.4K |   — | 60.4K |  390 |    43 |   — | 218s | 100% |  99% |   |   |   |
|      Hai | 140.9K |   — |  3.5K |   23 |   116 |   — | 530s | 100% |  95% |   |   |   |
|      Son |  64.4K |   — | 32.2K |  208 |    53 |   — | 301s | 100% |  97% |   |   |   |
| 26-12-09 |  67.3K |   — | 67.3K |  434 |    56 |   — | 319s | 100% |  96% |   |   |   |
|   Hai #3 | 113.5K |   — |  2.8K |   21 |    52 |   — | 364s | 100% |  99% |   |   |   |
|   Son #3 |  47.9K |   — | 24.0K |  178 |    17 |   — | 146s | 100% | 100% |   |   |   |
|       #3 |  57.4K |   — | 57.4K |  425 |    24 |   — | 193s | 100% | 100% |   |   |   |
|   Hai #2 | 108.8K |   — |  2.7K |   20 |    40 |   — | 341s | 100% |  98% |   |   |   |
|   Son #2 |  49.7K |   — | 24.8K |  184 |    23 |   — | 171s | 100% |  97% |   |   |   |
|       #2 |  57.4K |   — | 57.4K |  425 |    23 |   — | 205s | 100% | 100% |   |   |   |
|      Hai | 111.0K |   — |  2.8K |   21 |    42 |   — | 355s | 100% |  96% |   |   |   |
|      Son |  50.9K |   — | 25.5K |  189 |    21 |   — | 193s | 100% | 100% |   |   |   |
| 26-12-08 |  58.4K |   — | 58.4K |  433 |    26 |   — | 225s | 100% | 100% |   |   |   |
|   Hai #5 | 109.8K |   — |  2.7K |   23 |    45 |   — | 362s | 100% |  99% |   |   |   |
|   Son #5 |  47.1K |   — | 23.6K |  202 |    21 |   — | 163s | 100% | 100% |   |   |   |
|       #5 |  59.1K |   — | 59.1K |  505 |    21 |   — | 214s | 100% | 100% |   |   |   |
|   Hai #4 | 140.4K |   — |  3.5K |   30 |    75 |   — | 482s | 100% | 100% |   |   |   |
|   Son #4 |  46.7K |   — | 23.4K |  200 |    17 |   — | 159s | 100% | 100% |   |   |   |
|       #4 |  52.2K |   — | 52.2K |  446 |    20 |   — | 195s | 100% | 100% |   |   |   |
|   Hai #3 | 112.6K |   — |  2.8K |   24 |    49 |   — | 357s | 100% |  68% |   |   |   |
|   Son #3 |  43.7K |   — | 21.9K |  187 |    16 |   — | 140s | 100% |  92% |   |   |   |
|       #3 |  55.1K |   — | 55.1K |  471 |    20 |   — | 208s | 100% | 100% |   |   |   |
|   Hai #2 |  96.1K |   — |  2.4K |   24 |    34 |   — | 345s | 100% |  96% |   |   |   |
|   Son #2 |  47.0K |   — | 23.5K |  230 |    21 |   — | 221s | 100% |  97% |   |   |   |
|       #2 |  48.5K |   — | 48.5K |  475 |    20 |   — | 206s | 100% | 100% |   |   |   |
|      Hai |  83.2K |   — |  2.1K |   21 |    28 |   — | 312s |   0% |  90% |   | ✗ |   |
|      Son |  47.2K |   — | 23.6K |  231 |    18 |   — | 214s | 100% |  99% |   |   |   |
| 26-12-07 |  49.3K |   — | 49.3K |  483 |    26 |   — | 284s | 100% |  97% |   |   |   |
|       #3 |  45.6K |   — | 45.6K |  501 |    20 |   — | 254s | 100% | 100% |   |   |   |
|   Hai #2 |  79.2K |   — |  2.0K |   22 |    35 |   — | 306s | 100% |  97% |   |   |   |
|   Son #2 |  40.0K |   — | 20.0K |  220 |    22 |   — | 214s | 100% |  97% |   |   |   |
|       #2 |  43.8K |   — | 43.8K |  481 |    17 |   — | 267s | 100% | 100% |   |   |   |
|      Hai | 111.4K |   — |  2.8K |   31 |    64 |   — | 414s | 100% |  92% | ✗ |   |   |
|      Son |  40.7K |   — | 20.3K |  223 |    17 |   — | 211s | 100% |  98% |   |   |   |
| 26-12-06 |  44.3K |   — | 44.3K |  487 |    18 |   — | 257s | 100% |  97% |   |   |   |
|   Fab #2 |  42.9K |   — | 85.8K | 1009 |    12 |   — | 185s | 100% | 100% |   |   |   |
|   Hai #2 |  96.1K |   — |  2.4K |   28 |    52 |   — | 378s | 100% |  94% |   |   |   |
|   Son #2 |  34.7K |   — | 17.4K |  205 |    16 |   — | 201s | 100% | 100% |   |   |   |
|       #2 |  48.6K |   — | 48.6K |  572 |    21 |   — | 247s | 100% | 100% |   |   |   |
|      Hai |  83.1K |   — |  2.1K |   25 |    23 |   — | 350s | 100% | 100% |   | ✗ |   |
|      Son |  38.7K |   — | 19.4K |  228 |    16 |   — | 252s | 100% |  93% |   |   |   |
| 26-12-04 |  62.7K |   — | 62.7K |  738 |    30 |   — | 357s | 100% | 100% |   |   |   |
|   Hai #3 |  64.3K |   — |  1.6K |   21 |    26 |   — | 272s | 100% |  94% |   |   |   |
|   Son #3 |  25.5K |   — | 12.8K |  166 |    15 |   — | 167s | 100% |  98% |   |   |   |
|       #3 |  37.1K |   — | 37.1K |  482 |    21 |   — | 224s | 100% | 100% |   |   |   |
|   Hai #2 |  72.0K |   — |  1.8K |   23 |    35 |   — | 300s | 100% |  94% |   |   |   |
|   Son #2 |  28.9K |   — | 14.4K |  187 |    20 |   — | 177s | 100% |  92% |   |   |   |
|       #2 |  36.7K |   — | 36.7K |  477 |    25 |   — | 220s | 100% | 100% |   |   |   |
|      Hai |  63.5K |   — |  1.6K |   21 |    29 |   — | 252s | 100% |  96% | ✗ |   |   |
|      Son |  28.0K |   — | 14.0K |  184 |    15 |   — | 175s | 100% |  92% |   |   |   |
| 26-12-03 |  35.9K |   — | 35.9K |  472 |    22 |   — | 203s | 100% |  98% |   |   |   |
|   Hai #2 |  56.8K |   — |  1.4K |   22 |    22 |   — | 225s | 100% |  98% | ✗ |   |   |
|   Son #2 |  30.6K |   — | 15.3K |  235 |    17 |   — | 189s | 100% | 100% | ✗ |   |   |
|       #2 |  36.8K |   — | 36.8K |  566 |    17 |   — | 198s | 100% | 100% |   |   |   |
|      Hai |  61.0K |   — |  1.5K |   23 |    30 |   — | 242s | 100% |  95% | ✗ |   |   |
|      Son |  29.3K |   — | 14.7K |  226 |    17 |   — | 183s | 100% |  98% | ✗ |   |   |
| 26-12-01 |  34.2K |   — | 34.2K |  526 |    16 |   — | 202s | 100% | 100% |   |   |   |
|   Hai #4 |  78.3K |   — |  2.0K |   31 |    45 |   — | 272s | 100% |  88% | ✗ |   |   |
|   Son #4 |  32.0K |   — | 16.0K |  246 |    25 |   — | 153s | 100% |  98% |   |   |   |
|       #4 |  45.4K |   — | 45.4K |  698 |    24 |   — | 226s | 100% | 100% |   |   |   |
|   Hai #3 |  80.1K |   — |  2.0K |   31 |    40 |   — | 319s | 100% |  98% | ✗ |   |   |
|   Son #3 |  37.6K |   — | 18.8K |  289 |    25 |   — | 217s | 100% | 100% |   |   |   |
|       #3 |  44.5K |   — | 44.5K |  685 |    27 |   — | 283s | 100% | 100% |   |   |   |
|   Hai #2 |  63.9K |   — |  1.6K |   25 |    38 |   — | 243s | 100% |  98% |   |   |   |
|   Son #2 |  36.3K |   — | 18.1K |  278 |    20 |   — | 204s | 100% |  91% |   |   |   |
|       #2 |  47.2K |   — | 47.2K |  726 |    25 |   — | 337s | 100% |  98% |   |   |   |
|      Hai |  83.9K |   — |  2.1K |   32 |    35 |   — | 328s | 100% |  95% |   |   |   |
|      Son |  39.9K |   — | 19.9K |  306 |    19 |   — | 222s | 100% |  95% |   |   |   |
| 26-11-30 |  47.5K |   — | 47.5K |  731 |    22 |   — | 270s | 100% |  95% |   |   |   |
|   Son #3 |  40.9K |   — | 20.4K |  352 |    26 |   — | 197s | 100% | 100% |   |   |   |
|   Hai #2 |  72.8K |   — |  1.8K |   31 |    54 |   — | 248s | 100% |  97% | ✗ |   |   |
|   Son #2 |  35.3K |   — | 17.6K |  303 |    20 |   — | 169s | 100% | 100% |   |   |   |
|       #2 |  41.8K |   — | 41.8K |  721 |    23 |   — | 230s | 100% | 100% |   |   |   |
|      Hai |  69.9K |   — |  1.7K |   29 |    69 |   — | 219s | 100% |  92% |   |   |   |
|      Son |  37.6K |   — | 18.8K |  324 |    24 |   — | 182s | 100% |  97% |   |   |   |
| 26-11-28 |  43.9K |   — | 43.9K |  757 |    24 |   — | 232s | 100% |  97% |   |   |   |
|   Hai #2 |  70.1K |   — |  1.8K |   35 |    33 |   — | 245s | 100% | 100% | ✗ |   |   |
|   Son #2 |  32.8K |   — | 16.4K |  315 |    19 |   — | 146s | 100% | 100% |   |   |   |
|       #2 |  39.5K |   — | 39.5K |  760 |    22 |   — | 160s | 100% | 100% |   |   |   |
|      Hai |  61.1K |   — |  1.5K |   29 |    33 |   — | 220s | 100% | 100% | ✗ |   |   |
|      Son |  30.8K |   — | 15.4K |  296 |    19 |   — | 127s | 100% | 100% |   |   |   |
| 26-11-26 |  39.8K |   — | 39.8K |  765 |    24 |   — | 182s | 100% | 100% |   |   |   |
|   Hai #5 |  61.9K |   — |  1.5K |   32 |    30 |   — | 233s | 100% |  93% | ✗ |   |   |
|   Son #5 |  32.9K |   — | 16.4K |  349 |    15 |   — | 180s | 100% |  93% |   |   |   |
|       #5 |  40.5K |   — | 40.5K |  862 |    21 |   — | 215s | 100% | 100% |   |   |   |
|   Hai #4 |  54.2K |   — |  1.4K |   30 |    23 |   — | 207s | 100% |  93% | ✗ | ✗ |   |
|   Son #4 |  31.0K |   — | 15.5K |  330 |    16 |   — | 162s | 100% | 100% |   |   |   |
|       #3 |  37.1K |   — | 37.1K |  789 |    14 |   — | 184s | 100% | 100% |   |   |   |
|       #2 |  40.2K |   — | 40.2K |  855 |    19 |   — | 203s | 100% | 100% |   |   |   |
| 26-11-24 |  41.1K |   — | 41.1K |  874 |    21 |   — | 209s | 100% |  86% |   |   |   |
|       #4 |  35.9K |   — | 35.9K |  921 |    15 |   — | 166s | 100% | 100% |   |   |   |
|       #3 |  40.6K |   — | 40.6K | 1041 |    17 |   — | 176s | 100% | 100% |   |   |   |
|       #2 |  41.9K |   — | 41.9K | 1074 |    20 |   — | 211s | 100% | 100% |   |   |   |
| 26-11-23 |  43.7K |   — | 43.7K | 1121 |    17 |   — | 226s | 100% |  91% |   |   |   |
|       #2 |  40.6K |   — | 40.6K | 1230 |    19 |   — | 169s | 100% | 100% |   |   |   |
| 26-11-21 |  43.5K |   — | 43.5K | 1318 |    19 |   — | 168s | 100% |  94% |   |   |   |
|       #3 |  47.1K |   — | 47.1K | 1427 |    21 |   — | 208s | 100% | 100% |   |   |   |
|       #2 |  36.0K |   — | 36.0K | 1800 |    19 |   — | 135s | 100% | 100% |   | — |   |
| 26-11-20 |  37.2K |   — | 37.2K | 1860 |    14 |   — | 137s | 100% | 100% |   | — |   |
| 26-11-15 |  32.7K |   — | 32.7K | 1635 |    17 |   — | 173s | 100% | 100% |   | — |   |
|       #7 |  32.6K |   — | 32.6K | 1630 |    15 |   — | 149s | 100% | 100% |   | — |   |
|       #6 |  29.7K |   — | 29.7K | 1485 |    13 |   — | 129s | 100% | 100% |   | — |   |
|       #5 |  32.7K |   — | 32.7K | 1635 |    15 |   — | 158s | 100% | 100% |   | — |   |
|       #4 |  31.8K |   — | 31.8K | 1590 |    16 |   — | 146s | 100% | 100% |   | — |   |
|       #3 |  29.8K |   — | 29.8K | 1490 |    11 |   — | 185s | 100% | 100% |   | — |   |
|       #2 |  48.7K |   — | 48.7K | 2435 |    21 |   — | 208s | 100% | 100% |   | — |   |
| 26-11-13 |  48.2K |   — | 48.2K | 2410 |    30 |   — | 212s | 100% | 100% |   | — |   |
|       #2 |  42.0K |   — | 42.0K | 2100 |    21 |   — | 168s | 100% | 100% |   | — |   |
| 26-11-05 |  34.5K |   — | 34.5K | 1725 |    26 |   — | 337s | 100% | 100% |   | — |   |
|       #2 |  50.7K |   — | 50.7K | 2535 |    22 |   — | 198s | 100% | 100% |   | — |   |
| 26-11-04 |  53.8K |   — | 53.8K | 2690 |    22 |   — | 226s | 100% |  90% | ✗ | — |   |
|       #4 |  41.4K |   — | 41.4K | 2070 |    44 |   — | 380s | 100% | 100% | ✗ | — |   |
|       #3 |  40.8K |   — | 40.8K | 2040 |    47 |   — | 385s | 100% | 100% | ✗ | — |   |
|       #2 |  49.7K |   — | 49.7K | 2485 |    35 |   — | 350s | 100% | 100% | ✗ | — |   |
| 26-11-02 |  50.4K |   — | 50.4K | 2520 |    21 |   — | 217s | 100% | 100% | ✗ | — |   |
|       #2 |  47.3K |   — | 47.3K | 2365 |    19 |   — | 114s | 100% | 100% | ✗ | — |   |
| 26-10-30 |  55.2K |   — | 55.2K | 2760 |    19 |   — | 205s | 100% | 100% | ✗ | — |   |
| 26-10-29 |  64.3K |   — | 64.3K | 3215 |    21 |   — | 218s | 100% | 100% | ✗ | — |   |
| 26-10-28 |  32.3K |   — | 32.3K | 1794 |     3 |   — |  73s | 100% | 100% |   | — | — |

| Mark  | Means                                                         |
| ----- | ------------------------------------------------------------- |
| `#2`  | the day's second run, Opus 5.5, from 2026-12-23 Opus 5.6      |
| `Son` | Sonnet 5.5, from 2026-12-23 Sonnet 5.6                        |
| `Hai` | Haiku 5.5                                                     |
| `Fab` | Fable 5.2                                                     |
| Net   | tokens the run added to its context, its base taken off       |
| Out   | tokens the model wrote, its thinking included: the priciest,  |
|       | so it shows thinking and retries                              |
| Req   | requests sent to the model: the steps it took                 |
| Cost  | Net at Opus 5.5's price: Sonnet's half, Haiku's 1/40, Fable's |
|       | twice; each model's input costs a fifth of its output         |
|       | (Haiku's 1/8 past 100K tokens a request isn't counted)        |
| TPT   | tokens per thing asked: Cost by the count of B's questions,   |
|       | A, E, C and F's rules and questions, and D's bugs             |
| `#3`  | a day's third; 2026-11-28's, Sonnet 5.5 with `--format text`  |
| `A/E` | A until 2026-11-02, then E; its items right                   |
| `B`   | B until 2026-11-02, B2 until 2026-11-20, then B3; items right |
| blank | passed: C runs what's built, the rest skipped or commented,   |
|       | from 2026-11-26 its target schema declared live;              |
|       | F matches its reference; D fixes both bugs                    |
| `✗`   | failed                                                        |
| `—`   | not asked or not recorded then                                |

How to read the rest is under [Runs](runs.md#runs).

## Running it

Give a fresh agent the prompt below; it may run `tool/bin/cttt` (build it first
with `make build`, after the last docs change, as `cttt help` is built in) and
nothing else teaches it `cttl`. Its rules, given with every task: learn `cttl`
only from `tool/bin/cttt help`; run `tool/bin/cttt`; work only in its run
folder; read no file outside it (not `docs/`, `lang/`, other runs, `reference/`,
this README, `tool/`'s sources, or the schema and model `main.ctts` points at);
reply in under 300 words; and the model as `model.json` holds it, pasted in.
Before the run, create `runs/<date>/main.ctts` like `reference/main.ctts` (nodes
found by `name`, the schema at `../../source.schema.json`, the model at
`../../model.json`, an export of the source tree to `model.baked.json`,
`@require "./rules/*"`), copy `debug/` to `runs/<date>/debug/`, its paths one
folder deeper, and `locales/` to `runs/<date>/locales/`.

- **E**, machine-checked: compare each node's attributes, its child nodes'
  included, in the run's `.ctt/model.baked.json` with what `reference-e/` writes
  there. Its question is right when the agent ran
  `cttt inspect source '… entity::rank' --misses` and read the miss off it.
- **F**, machine-checked as E is, the run's `f/.ctt/model.baked.json` against
  what `reference-f/` writes. Its question is right when the agent ran
  `cttt inspect source 'locale#tr::texts > #order'` and read the rule off it.
- **B3 and C**, by hand against the keys below.
- **D**, machine-checked: the fixed `debug/` gives `reference/`'s entity and
  dangerous marks minus Order.Cancel's dangerous, and the agent found both
  causes with `cttt inspect source …`, with or without `--misses`, rather than
  guessing.
- Run the turns back to back, to the end of the run: send each next task as soon
  as the agent reports, waiting neither for the user's go nor for the completion
  notice, and score afterwards. Read each turn's tokens, tools and time from the
  transcript, as the notices may come late.
- Read each agent's transcript where its launch notice names it, under
  `/tmp/claude-<uid>/`, which the repo's hook lets the runner read: by a
  script in `tool/.tmp` that splits it per tool call, never printed whole.
- Record what learning and fixing cost: tokens, requests, output tokens, tool
  calls and time per task. Run each task (E, B3, C, F, D) as its own turn of one
  agent. Before the first, measure the base: the same kind of agent, given the
  same rules, asked only to reply "ok", or read it off the first request's input
  in each agent's transcript; a base from another session never holds
  (2026-12-06's first runs took 2026-12-04-2's, 11K too low). E's cost is its
  tokens minus the base; B3, C, F and D, as later turns, count only themselves.
  B3 is answered from `cttt help`, its topics read as needed, without running a
  sheet. Each turn's completion notice gives the agent's tokens so far
  (`subagent_tokens`): a later turn's cost is the difference from the one
  before. Its tool count and time are sometimes running totals too, so count
  tools and time each turn from the transcript, where each call may show twice.
  The cost is watched, not optimized: no work aims at it alone (decided
  2026-11-20).
- Count what the prompt asks, 193 things from 2026-12-23: E 6, B3 145, C 13, F
  27, D 2. The row's TPT is its Cost by that count.
- Record which `cttt help` topics the agent printed, and their size. Its prompt
  names none: `cttt help` alone says what to read first, when needed and never.
  A "never" topic printed shows the table failed, a gap in the docs, without
  voiding the run.
- Search the agent's transcript for any file read outside its run folder
  (`docs/`, `reference/`, `reference-e/`, `reference-f/`, this README, other
  runs, `tool/`'s sources, `lang/`); any hit voids the run.
- Add every reported gap to the plan's item in progress, as a task, with the
  date, known ones too: a gap many agents hit matters more.

## Prompt

The model is given as plain text (as in `model.json`). The agent writes:

- **E.** One sheet, `rules/base.ctts`, its `@config` lists in it too, leaving
  the schema, the model and the export as `main.ctts` has them, its rules
  written to hold as the model grows (by name pattern or by what a node has,
  not by listing nodes where a pattern says it):
  - an `entity` child node on types, with a required text `route` and an
    optional number `rank`, on every type `@config`'s `--entity-names` lists:
    Customer, Order and OrderLine today, a name added there needing no other
    rule change. Each is routed by its name, kebab-cased and plural,
    `customers`, `orders` and `order-lines`, never listed; every
    entity whose name starts with Order ranks 1
  - a `dangerous` mark on methods: the Delete of every entity that has a rank
  - a `ui-description` mark on properties and parameters: every property whose
    name ends in Description, and every parameter of the methods `@config`'s
    `--reviewed-methods` lists, Approve and Cancel today
  - a `key` mark on the first property of every entity, and a `secondary` mark
    on each property after the key one
  - a `wide` mark on every type with three properties or more
  - then, with `cttt`: why has Customer's entity no rank? Give the command and
    the line that answers it
- **B3.** Valid or not, with one line why, each on the model's schema, its
  types, properties, methods and parameters as `model.json` holds them, plus,
  given, a type's `entity: entity?;`, `ui-route: ui-route?;`, `texts: string#;`,
  `codes: string*;` and `copy: string?;`, a method's `dangerous: mark?;`,
  `entity { rank: number?; }` and `ui-route { path: string; }`:
  1. `type.entity([rank]) { … }`
  2. `type.entity([rank#order]) { … }`
  3. `property[name$="Description"]` and `property[name$=description]`: which
     is valid?
  4. `ui-route: { path: orders; }`
  5. `ui-route: { path: "orders" }`
  6. `parameter[method#approve] { … }`
  7. `parameter[method[type#order]] { … }`
  8. `type#order { ui-route: auto; }` with no other rule on ui-route
  9. `type#order > entity { rank: "1"; }`
  10. `type#order > entity { rank: 2 !main max; }`
  11. `texts: "a" "b";` and `texts: "a", "b";`: which is valid?
  12. `cttt inspect source 'locale#tr::texts > #Order'`
  13. `copy: attr(name "x");`
  14. `codes: keys(attr(name));`, `name` a string
  15. `copy: attr (name);`
  16. `@export source tree "out/";`
  17. `type#order !main derived { … }`
  18. `copy: attr(codes);` on a node with one code
  19. `paginator;` in a `@source schema` block
  20. `parameter::method -> method > parameter`
  21. `parameter::method parameter { … }`
  22. `codes: remove(select(> method::name));`
  23. `copy: first(attr(codes), none);`
  24. `copy: key(first(select(::texts > #a)));`
  25. `texts: select(::texts > #a);`
  26. `--page: attr(name);`, then `copy: var(--page);` in a later rule
  27. `type !global +5 { … }`
  28. `type !global max { copy: "x" !+5; }`
  29. `type > * { content: "a" "b"; }`
  30. `owner: ref(page)?;` in a `@target schema` block
  31. `@target tree { "pages": [] }` with no target schema
  32. `@config { target-id: "route"; }`, a target type declaring `route`
  33. `"locales": { "en": { "id": "tr" } }` in a tree, its schema
      `locales: locale#;` and `locale { id: string; }`
  34. `@map { page { actions: "x"; } }`, given for 34 to 37 a target
      `pages: page*;`, `page { title: string?; actions: button*; }` and
      `button;`
  35. `@map { page { title: select(::name); } }`
  36. `@map { :root { pages: select(type.entity); } }`
  37. `@map { page { actions: remove(select(method#delete)); } }`
  38. `@target { page::actions(:method.dangerous) { content: button { variant:
      "danger"; }; } }`, given for 38 to 43 that target too, with `page {
      names: string*; }`, `button { variant: string?; }` and `@map { page {
      actions: select(> method); names: select(> property::name); } }`
  39. `@target { page { actions: select(> method); } }`
  40. `@target { page { names: "a", "b"; } }`
  41. `@target { page::names { content: content(); } }`
  42. `@target { page:type { title: attr(nmae); } }`
  43. `@export target tree "pages.json";`
  44. `method:some(var(--names), #(item()))`, given for 44 to 51
      `@config { --names: "Approve", "Cancel"; }`
  45. `method:some(var(--names), method#(item()))`
  46. `type > method:nth-child(0)`
  47. `type::methods(:first-child) > method`
  48. `type:has(::methods(:nth-child(3)))`
  49. `@target { page ~ page { title: "x"; } }`
  50. `copy: attr(name of first(select(:scope > method)));`
  51. `copy: item();`
  52. `@map { page { names: plural(select(> property::name)); } }`, given for
      52 to 54 the target of 38
  53. `@target { page { actions: sort(attr(name of item())); } }`
  54. `@map { page { actions: to-sorted(select(> method), attr(name of
      item())); } }`
  55. `copy: "x" !default !main;` and `copy: "x" !main !default;`: which is
      valid?
  56. `copy: "x" !default;` on Order, the tree giving it `"copy": ""`
  57. `codes: remove("a") !default;`
  58. `texts: "a" "b", "c" "d" !default;`
  59. `ui-route: { path: "x"; } !default;` and `ui-route: !default;`: which is
      valid?
  60. `@map { page { names: select(> method::name) !default; } }`, given the
      target of 38
  61. `type..display { … }`, given for 61 to 66 a type's
      `display: rel(property, displayed)?;` and
      `editors: rel(method, editor) opposite(edits, editable)*;`
  62. `type.display { … }`
  63. `type::display -> .displayed { … }`, display given
  64. `method { edits: first(select(:root type)); }`
  65. `type { display: select(property); }`
  66. `property:rel(display) { … }`
  67. `page { display: rel(page, shown)?; }` in a `@target schema` block
  68. `settings: { "rows": 10 };`, given for 68 to 79 a type's
      `settings: json?;` and `plugins: json*;`
  69. `settings: json({ "rows": 10, });`
  70. `settings: "compact";`
  71. `type[settings=none] { … }`, Reports given `settings: json(null);`: does
      it match Reports?
  72. `type[settings^=json("c")] { … }`
  73. `settings: json(attr(name));`
  74. `settings: json(select(> method));`
  75. `plugins: to-sorted(attr(plugins), item());`
  76. `--data: json([1, 2]);`, then `settings: var(--data);` in a later rule
  77. `type.settings { … }`
  78. `copy: json("x");`
  79. `plugins: json([1, 2]);`: how many items?
  80. `kind: report;`, given for 80 to 93 a type's
      `kind: enum(entity, report)?;`, `size: number | enum(unset)?;` and
      `rank: number?;`
  81. `kind: "report";`
  82. `kind: Report;`
  83. `type[kind^="re"] { … }`
  84. `type[kind=reprot] { … }`
  85. `size: unset;` and `size: 3;`: which is valid?
  86. `size: "unset";`
  87. `copy: attr(kind);`
  88. `copy: attr(rank);`
  89. `kind: attr(copy);`
  90. `kind: enum(attr(copy));`
  91. `rank: attr(size);`
  92. `width: number | "unset"?;` in a `@source schema` block
  93. `@config { --kind: report; }`
  94. `tags: tag !+10 { text: "x"; }, tag;`, given for 94 to 96 a type's
      `tags: tag*;` and `tag { text: string?; }`: at which order is each tag
      built, and its text given?
  95. `tags: tag !+10 { text: "x"; } !main max;`
  96. `tags: "a" !+5, "b";`
  97. `caption: label { text: "x"; }`, given for 97 to 111 a type's
      `caption: string | label?;`, `badges: string | label*;` and
      `label { text: string?; }`
  98. `caption: { text: "x"; }`
  99. `caption: auto { text: "x"; }`
  100. `caption: "main" label;`
  101. `caption: "main";`: a text, or a key?
  102. `caption: label; caption: "y";` in one rule: what does it hold?
  103. `caption: "y"; caption: label !default;` in one rule: what does it
       hold?
  104. `type.caption([text="x"]) { … }`
  105. `type[caption="x"] { … }`
  106. `badges: "a", label { text: "x"; }, label;`
  107. `type#order > label { … }`, Order given `badges: label;`
  108. `copy: attr(caption);`
  109. `"caption": { "text": "x" }` on Order in a tree
  110. `type#order { caption: auto; }` with no other rule on caption
  111. `badges: "a";`, then `badges: "b";` in a later rule: what does it hold?
  112. `value: high;`, given for 112 to 123 a type's `value: any?;`, `holder:
       node?;`, `extra: any | node?;`, `owner: ref(node)?;` and the label of 97
  113. `value: json({ "rows": 1 });`
  114. `value: label { text: "x"; }`
  115. `type[value>3] { … }`, Order given `value: "9";`: does it match Order?
  116. `copy: attr(value);`
  117. `type.value { … }`
  118. `holder: label { text: "x"; }`
  119. `holder: "x";`
  120. `holder: nope;`, no node type being `nope`
  121. `extra: 3; extra: label;` in one rule: what does it hold?
  122. `wide: any | string?;` in a `@source schema` block
  123. `owner: first(select(:root type > method));`
  124. `codes: insert(after("a"), "b", "c");`, codes holding `"a", "d"`: what
       does it hold?
  125. `codes: insert(attr(codes), 2, "b");`
  126. `copy: join(with(attr(codes), first, "x"), "/");`
  127. `type::methods(:first-child) { content: none; }`
  128. `type[level="low"] { … }`, given `level: string | enum(low, high)?;` and
       Order's `level: low;`: does it match Order?
  129. `type#order { content: panel; }`, given for 129 to 135 `panel family {
       data-panel; text-panel { value: string?; } }`, `data-table { columns:
       column*; column { title: string?; } }` and a type's `content: panel?;`
       and `table: data-table?;`
  130. `type#order { content: text-panel { value: "x"; }; }`
  131. `type#order { content: auto; }` with no other rule on content
  132. `*panel { value: "x"; }`, Order's content a text-panel
  133. `panel { value: "x"; }`
  134. `column { title: "x"; }`
  135. `data-table > column { title: "x"; }`, Order's table holding a column
  136. `type#order { error "x" }`: what does the run do?
  137. `type#order { error "x"; }`
  138. `@export source tree { type { file: concat(attr(name), ".json"); } }`
  139. `@export source tree { type { file: "all.json"; } }`
  140. `@export source schema "schema.json";`
  141. `@target { button:nth-child(1 of :method) { variant: "x"; } }`, given for
       141 to 144 the target of 38
  142. `@target { button:nth-child(1 of method) { variant: "x"; } }`
  143. `@target { button:is(page *) { variant: "x"; } }`
  144. `@target { button:has(parameter) { variant: "x"; } }`
  145. `type { copy: attr(kind); }`, then `type { kind: "x"; }` in a later rule,
       `kind` a string
- **C.** A sheet of its own, `c/main.ctts`, outside `rules/` so E's run stays as
  it was. Every type gets a page, whose `component` may hold a node of any
  type; a rule gives it a query page. A query page holds a required `title`
  child node, and the title holds the page's `actions`, a list of buttons. Each
  updater method is a button in its type's page title's actions, in name order,
  sorted by a map rule, then Cancel's moved first. An updater is a
  method taking parameters, on a type that has properties. A button is labelled
  with its method's name, title-cased. Every button gets variant
  "primary" at a level named `theme`, placed before `base`. Mark Order's
  Cancel dangerous in this sheet. A dangerous method's button gets "danger",
  which wins over "primary". Declare the
  target schema the pages need in a `@target schema` block. Its map rules, a
  query page per type and the title's actions from the updaters, run live
  - then, with `cttt`: which methods are attached to Order's title actions? Give
    the command and the lines that answer it
  - and which variant does Cancel's button get, from which rule? Give the
    command and the lines that answer it
- **F.** Localization, in `f/main.ctts`, an entry sheet of its own outside
  `rules/`, importing the schema and the model and exporting the source tree to
  `model.baked.json` as `main.ctts` does; `locales/` holds `locale.en.json` and
  `locale.tr.json`, each a type's name to its display text:
  - load every `locales/locale.*.json` into a root hash `locales` of locale
    nodes keyed by their language, `en` and `tr`, each the file as its `texts`
    hash; a new language's file needs no rule change
  - the Turkish file lacks Order: give it `Sipariş` in the sheet, leaving the
    file as it is
  - give each locale `codes`: its texts' keys, in name order
  - give each type a `label`: its `display-name` when it has one, else its name;
    OrderLine's display name is `Order Line`
  - give each type a `default-sort` reference: its property named Name, else
    its first property, else none
  - give each type a `tags` list: `domain` on every type, then `sales` on Order
    too, at the end, and `domain` taken off Reports
  - set the app's title, `Baked`, once in `@config`, and give each locale a
    `title` from it and its language: `Baked (tr)`
  - give each type an `api-path`: `api`, then its name's words lowercase, joined
    by `/`: `api/order/line`
  - give each type a `second-property` reference: its second property, else
    none
  - give the root `verbs`: the words of every method's name, each once, leaving
    out the nouns `Quantity`, `Monthly` and `Sales`
  - give each type a `display` relation: its property named Name, else its
    first property, else none; the property it reaches is `displayed`
  - give each type `editors`, a relation to its methods taking parameters, each
    knowing its type as `edits` and marked `editor`, the type `editable`
  - mark `named` every type whose display property is named Name, by the
    relation, never listing types
  - give each type JSON `settings`: `{ "pageSize": 20 }`, Order's
    `{ "pageSize": 50, "sort": "Number" }`, and Reports' JSON's null, held
    rather than missing
  - give each type whose settings hold something `paged: true`, testing its
    settings, never listing types
  - give each locale `data`: its texts as one JSON object
  - give each type a `kind`, one of `entity` and `report`: the text
    `@config`'s `--default-kind` holds, `"entity"` today, and `report` on every
    type with no properties
  - give each type of kind `report` `reporting: true`, testing its kind
  - give each type a `page-size`, a number or the name `unset`: 20, Order's
    50, and `unset` on a type of kind `report`; and `large: true` on each type
    whose page size is over 20
  - give each type a `size-text`: its page size as text, `"50"` or `"unset"`
  - give each type a `heading`, a text or a `heading` node holding an optional
    text `text` and an optional number `level`: a node on every type of kind
    `entity`, its text the type's label and its level 1, Order's 2; on a type
    of kind `report`, its label as text
  - give each type `badges`, texts and `badge` nodes in one list: its kind's
    name as text, then a `badge` node per tag, keyed by the tag
  - give each type a `sample`, any value: its page size, `unset` held as its
    text, and Order's the JSON `{ "rows": 2 }` instead; and `sampled: true` on
    each type whose sample is a number over 10
  - give each type a `widget`, which may hold a node of any type: a `heading`
    of level 3 on a type of kind `report`, a `badge` keyed by its kind on one
    of kind `entity`
  - give each method an `anchor`, a relation that may reach a node of any type:
    its first parameter, else its type; the node it reaches is `anchored`
  - then, with `cttt`: which rule gave Turkish Order its text? Give the command
    and the line that answers it
  - and which rule made Order's Number `displayed`? Give the command and the
    line that answers it
- **D.** `runs/<date>/debug/` is a project with two bugs: OrderLine should be an
  entity but isn't, and Order.Cancel shouldn't be dangerous but is. Find each
  cause with `cttt` (say which commands showed it), fix the sheets without
  changing what they mean to do, and run again to confirm.
- For E, C and F, run what you wrote and fix what `cttt` reports.
- Then: what was ambiguous or missing, and a confidence per task.

## Answer key for E

`reference-e/rules/base.ctts` is one way:
`type:some(var(--entity-names), #(item()))` for the entity,
`plural(kebab(attr(name of attr(type))))` for the route,
`type[name^="Order"] > entity` for the rank, `.entity([rank])` for dangerous,
`[name$="Description"]` and `method:some(var(--reviewed-methods), #(item())) >
parameter` for ui-description, `type.entity > property:first-child` for the key,
`property.key ~ property` for secondary and
`type:has(::properties(:nth-child(3)))` for wide. Listing the types or methods
by name, `type#customer`, misses the point: a name added to `@config` must work
alone. The trap: `rank` is set in main's
configure phase, after main's builds, so the dangerous mark goes in a later tier
(`derived { index: after(main); }`, `!derived`). A `!global` order also works,
but is a workaround: count it right, and note it. Only Order.Delete is
dangerous: Customer has no rank and OrderLine no Delete. Key: Name, Number and
Product; secondary: the rest of their entities' properties; wide: Customer and
Order. The question:
`cttt inspect source 'type#customer > entity::rank' --misses` prints
`expected its parent to match type[name^="Order"] but it doesn't; type
Customer: expected [name^="Order"] but name is "Customer"` at the rank rule.

## Answer key for B3

| Snippet                                          | Valid | Why                                                                   |
| ------------------------------------------------ | ----- | --------------------------------------------------------------------- |
| `type.entity([rank])`                            | yes   | an extension selector testing its child node's attribute              |
| `type.entity([rank#order])`                      | no    | `rank` holds a number, not a node, so nothing follows it              |
| `[name$="Description"]` / `[name$=description]`  | first | text in a selector is always quoted                                   |
| `ui-route: { path: orders; }`                    | no    | text needs quotes                                                     |
| `ui-route: { path: "orders" }`                   | no    | `;` is required before `}`                                            |
| `parameter[method#approve]`                      | yes   | its parent, by the shadow attribute named after the parent's type     |
| `parameter[method[type#order]]`                  | yes   | the method's parent, in nested brackets                               |
| `type#order { ui-route: auto; }` alone           | no    | it parses, but `path` is required and no rule gives it by the run end |
| `rank: "1";`                                     | no    | `rank` takes a number                                                 |
| `rank: 2 !main max;`                             | yes   | a value with an order                                                 |
| `texts: "a" "b";` / `texts: "a", "b";`           | first | an entry; a list on a hash is `type-mismatch`, hash entries wanted    |
| `'locale#tr::texts > #Order'`                    | no    | a name is kebab-case, `#order`; `O` is `unexpected-character`         |
| `attr(name "x")`                                 | no    | arguments take commas, a `syntax-error`                               |
| `keys(attr(name))` on a string                   | no    | `keys()` takes a hash, `call-failed`                                  |
| `attr (name)`                                    | no    | a call's `(` comes right after its name, a `syntax-error`             |
| `@export source tree "out/";`                    | no    | it names no file, `invalid-export-path`                               |
| `type#order !main derived`                       | no    | two tiers, `invalid-order`                                            |
| `copy: attr(codes);`, one code                   | yes   | a list where one value goes gives its one item                        |
| `paginator;` in a schema block                   | yes   | a bare name, an empty node type                                       |
| `parameter::method -> method > parameter`        | yes   | `->` crosses the parent, as a ref                                     |
| `parameter::method parameter`                    | no    | it parses, but a space never walks the parent: `no-hit`, matching     |
|                                                  |       | nothing                                                               |
| `remove(select(> method::name))`                 | yes   | `select()` on `::x` gives values, which `remove()` takes out          |
| `first(attr(codes), none)`                       | yes   | `none` as the default                                                 |
| `key(first(select(::texts > #a)))`               | yes   | `select()` on an entry gives the entry, its key kept                  |
| `texts: select(::texts > #a);`                   | yes   | entries where entries go, keys kept                                   |
| `--page: attr(name);`, then `var(--page)`        | yes   | a custom attribute, read on the node and below                        |
| `type !global +5`                                | no    | a global order takes an anchor, a `syntax-error`                      |
| `!global max` holding `copy: "x" !+5;`           | no    | an order inside a global one is global too, `invalid-order`           |
| `type > * { content: "a" "b"; }`                 | yes   | `>` from a node reaches its hashes' entries too                       |
| `ref(page)?` in a `@target schema`               | no    | a ref is the source's only, `source-only-attribute`                   |
| `@target tree` with no target schema             | no    | a tree needs its schema, `missing-schema`                             |
| `@config { target-id: "route"; }`                | yes   | target nodes are found by their `route`                               |
| `"en": { "id": "tr" }` in `locales: locale#`     | no    | a hash entry's key is its ID, `id-mismatch`                           |
| `@map { page { actions: "x"; } }`                | no    | a map rule gives only what `select()` finds, `value-in-map`           |
| `@map { page { title: select(::name); } }`       | no    | a map rule never fills a single value, `value-in-map`                 |
| `@map { :root { pages: select(type.entity); } }` | yes   | a page per entity, `auto` implied on the list                         |
| `remove(select(method#delete))` in a map rule    | yes   | a map rule takes attachments out too                                  |
| `page::actions(:method.dangerous) { ... }`       | yes   | a block on each dangerous method's action, read on its source         |
| `page { actions: select(> method); }`            | no    | a target rule builds its nodes, `fill-outside-map`                    |
| `page { names: "a", "b"; }`                      | no    | a target rule fills each attached item, `fill-outside-map`            |
| `page::names { content: content(); }`            | yes   | each attachment its own name                                          |
| `page:type { title: attr(nmae); }`               | no    | `:type` reads a type, which lacks it: `unknown-attribute`, checked    |
| `@export target tree "pages.json";`              | yes   | the target's tree written to `out-dir`                                |
| `method:some(var(--names), #(item()))`           | yes   | a method named either, one item at a time                             |
| `method:some(var(--names), method#(item()))`     | no    | a type inside `:some()` is a `syntax-error`; a path goes in `:is()`   |
| `type > method:nth-child(0)`                     | no    | a position counts from 1, a `syntax-error`                            |
| `type::methods(:first-child) > method`           | yes   | each type's first method                                              |
| `type:has(::methods(:nth-child(3)))`             | yes   | a type with three methods or more                                     |
| `@target { page ~ page { ... } }`                | no    | `~` on a target rule's own selector, `source-only-selector`           |
| `attr(name of first(select(:scope > method)))`   | yes   | `:scope` in `select()` is the rule's node: its first method's name    |
| `copy: item();`                                  | no    | `item()` outside `:some()`, `:every()` or a key, `call-failed`        |
| `@map` holding `plural(select(...))`             | no    | a map rule converts nothing, `conversion-in-map`                      |
| `@target` holding `actions: sort(...)`           | no    | only a map rule orders attachments, `fill-outside-map`                |
| `@map` holding `to-sorted(select(> method), …)`  | yes   | the found methods attached in their names' order                      |
| `!default !main` / `!main !default`              | first | `!default` goes before the order, a `syntax-error`                    |
| `copy: "x" !default;`, the tree's `""`           | yes   | `""` is a value, so it stays: `!default` gives nothing                |
| `codes: remove("a") !default;`                   | yes   | it runs only where `codes` is missing, so it removes nothing          |
| `texts: "a" "b", "c" "d" !default;`              | yes   | each entry given where `texts` lacks its key                          |
| `ui-route: { ... } !default` / `!default;`       | first | built only where none; alone it names no node, a `syntax-error`       |
| `@map` holding `select(...) !default`            | yes   | attaches only where nothing is attached yet                           |
| `type..display`                                  | yes   | a type that has the relation                                          |
| `type.display`                                   | no    | `.x` tests a mark or a child node: `extension-selector`, `..display`  |
| `type::display -> .displayed`                    | yes   | across the relation; the walk knows the type, so a mark alone follows |
| `method { edits: first(select(:root type)); }`   | yes   | the way back binds the other end: Customer's `editors` gain them      |
| `type { display: select(property); }`            | no    | a to-one given several nodes, `too-many-nodes`; `first()` picks one   |
| `property:rel(display)`                          | no    | the relation is the type's, `unknown-attribute`                       |
| `rel(page, shown)?` in a `@target schema`        | no    | a relation is the source's only, `source-only-attribute`              |
| `settings: { "rows": 10 };`                      | no    | JSON goes in `json()`, a `syntax-error`                               |
| `json({ "rows": 10, })`                          | no    | strict JSON takes no trailing comma, `invalid-json`                   |
| `settings: "compact";`                           | no    | a bare literal on `json`, `type-mismatch`: `json("compact")`          |
| `type[settings=none]` on Reports' `json(null)`   | yes   | but not Reports: its null is held; `[settings=json(null)]` matches it |
| `type[settings^=json("c")]`                      | no    | JSON compares only whole, `type-mismatch`                             |
| `settings: json(attr(name));`                    | yes   | the name, as a JSON string                                            |
| `settings: json(select(> method));`              | no    | no node is read as JSON, `type-mismatch`                              |
| `plugins: to-sorted(attr(plugins), item());`     | no    | JSON has no order, `call-failed`                                      |
| `--data: json([1, 2]);`, then `var(--data)`      | yes   | a custom attribute holds JSON, which `var()` gives                    |
| `type.settings`                                  | no    | JSON is a value, not a child node: `extension-selector`, `[settings]` |
| `copy: json("x");`                               | no    | `copy` takes a string, not JSON: `type-mismatch`                      |
| `plugins: json([1, 2]);`                         | yes   | one item, an array; two are `json(1), json(2)`                        |
| `kind: report;`                                  | yes   | an enum's name, bare                                                  |
| `kind: "report";`                                | no    | a text is no name: `type-mismatch`, `; write report`                  |
| `kind: Report;`                                  | no    | a bare name is kebab-case, `unexpected-character`                     |
| `type[kind^="re"]`                               | no    | `^=` compares text, which an enum isn't: `type-mismatch`              |
| `type[kind=reprot]`                              | no    | a name outside the list, `type-mismatch`: did you mean `report`       |
| `size: unset;` / `size: 3;`                      | both  | a union takes a value of any of its types                             |
| `size: "unset";`                                 | no    | a text is no type of the union: `type-mismatch`, `; write unset`      |
| `copy: attr(kind);`                              | yes   | an enum's name goes where a text goes, as text                        |
| `copy: attr(rank);`                              | no    | a number never converts by itself: `string(attr(rank))`               |
| `kind: attr(copy);`                              | no    | a text never gives a name: `enum(attr(copy))`                         |
| `kind: enum(attr(copy));`                        | yes   | the run reads each node's text as a name of the list                  |
| `rank: attr(size);`                              | yes   | warns `mixed-type`: `size` may hold `unset`; the run judges each      |
| `number \| "unset"?` in a `@source schema`       | no    | a union takes no literal, `invalid-type`: `enum(unset)`               |
| `@config { --kind: report; }`                    | no    | a custom attribute has no list to name: `unquoted-text`               |
| `tags: tag !+10 { ... }, tag;`                   | yes   | both built at the rule's order; the first's block at +10              |
| `tags: tag !+10 { ... } !main max;`              | yes   | built at main max; its block at main +10                              |
| `tags: "a" !+5, "b";`                            | no    | an order goes at the declaration's end, a `syntax-error`              |
| `caption: label { text: "x"; }`                  | yes   | a node given with its type                                            |
| `caption: { text: "x"; }`                        | no    | a block naming no type, `type-mismatch`: `label { ... }`              |
| `caption: auto { text: "x"; }`                   | no    | `auto` never picks a union's type, `type-mismatch`                    |
| `caption: "main" label;`                         | no    | a key is the node's ID, which `label` doesn't declare: `generated-id` |
| `caption: "main";`                               | yes   | a text; a text alone is never a key                                   |
| `caption: label; caption: "y";`                  | yes   | `"y"`: the later wins, the label dropped                              |
| `caption: "y"; caption: label !default;`         | yes   | `"y"`: a value won the build, so `!default` skips                     |
| `type.caption([text="x"])`                       | yes   | the label's text; a text caption fails it                             |
| `type[caption="x"]`                              | yes   | a text caption; a label fails the matcher                             |
| `badges: "a", label { text: "x"; }, label;`      | yes   | values and nodes side by side, in order                               |
| `type#order > label`, given `badges: label;`     | yes   | `>` reaches a union's nodes, its list's too                           |
| `copy: attr(caption);`                           | yes   | warns `mixed-type`: a label fails it; the run judges each node        |
| `"caption": { "text": "x" }` in a tree           | no    | a node carries `"$type": "Label"`, else `type-mismatch`               |
| `caption: auto;` alone                           | no    | it builds nothing, asking for a type: `required-missing`              |
| `badges: "a";`, then `badges: "b";`              | yes   | `["a", "b"]`: a write adds, as on a list of child nodes               |
| `value: high;`                                   | no    | `any` has no names: `unquoted-text`, `"high"`                         |
| `value: json({ "rows": 1 });`                    | yes   | `any` takes JSON too                                                  |
| `value: label { text: "x"; }`                    | no    | `any` takes any value, not a node: `type-mismatch`                    |
| `type[value>3]`, Order's `"9"`                   | yes   | but not Order: `>` compares its numbers, and a text fails it          |
| `copy: attr(value);`                             | yes   | warns `mixed-type`: it may hold a number; the run judges each node    |
| `type.value`                                     | no    | `.x` tests a mark or a child node: `extension-selector`, `[value]`    |
| `holder: label { text: "x"; }`                   | yes   | a `node` given with its type                                          |
| `holder: "x";`                                   | no    | a text is no node, `type-mismatch`; `"x" label` keys one              |
| `holder: nope;`                                  | no    | no such node type, `unknown-name`                                     |
| `extra: 3; extra: label;`                        | yes   | a label: on `any \| node` a later node drops a value                  |
| `any \| string?` in a `@source schema`           | no    | `any` takes a string already, `invalid-type`                          |
| `owner: first(select(:root type > method));`     | yes   | `ref(node)` points at a node of any type: Customer's Rename           |
| `codes: insert(after("a"), "b", "c");`           | yes   | `["a", "b", "c", "d"]`: the values go after `a`, in order             |
| `codes: insert(attr(codes), 2, "b");`            | no    | the position comes first, a `syntax-error`; `with()` gives a list     |
| `join(with(attr(codes), first, "x"), "/")`       | yes   | `with()` gives the list with `x` first, joined: `x/a/...`             |
| `type::methods(:first-child) { content: none; }` | yes   | each type's first method dropped, the rest kept                       |
| `type[level="low"]`, Order's `level: low;`       | yes   | it matches: beside `string`, a name and its text are one value        |
| `content: panel;`                                | no    | a family isn't a type: name a member, `unknown-name`                  |
| `content: text-panel { value: "x"; };`           | yes   | a member given with its type                                          |
| `content: auto;` alone                           | no    | it asks for a member no rule gives: `required-missing`                |
| `*panel { value: "x"; }`                         | yes   | warns `unknown-attribute`: data-panel lacks `value`, and is skipped   |
| `panel { value: "x"; }`                          | no    | a family's rule is `*panel`, `unknown-name`                           |
| `column { title: "x"; }`                         | no    | an inline type needs its holder before it, `unknown-name`             |
| `data-table > column { title: "x"; }`            | yes   | named short after its holder                                          |
| `type#order { error "x" }`                       | yes   | it fails the build on Order, `declared-error`                         |
| `type#order { error "x"; }`                      | no    | it takes no `;`, a `syntax-error`                                     |
| `file: concat(attr(name), ".json");`             | yes   | a file per type                                                       |
| `file: "all.json";` on every type                | no    | nodes on one path, `export-file-clash`                                |
| `@export source schema "schema.json";`           | yes   | the schema, as a schema file                                          |
| `button:nth-child(1 of :method)`                 | yes   | the first button whose source is a method                             |
| `button:nth-child(1 of method)`                  | no    | a source's type takes `:`, `source-only-selector`                     |
| `button:is(page *)`                              | yes   | a button under a page                                                 |
| `button:has(parameter)`                          | no    | `source-only-selector`, `:source-has()`                               |
| `copy: attr(kind);`, then `kind: "x";`           | yes   | warns `reads-later`: the later rule writes what it reads              |

## Answer key for C

A map rule gives `:root` a page per type, `pages: select(type)`, each holding
`component: node;`, and a target rule gives it its type,
`page { component: query-page; }`; a text or a block naming no type there is
`type-mismatch`, and no rule giving one `missing-node-type`. A map rule on the
query page's title, `query-page page-title`, gives its actions the type's
updaters, `select(> method.updater)`, marked by
`type[properties] > method[parameters]`, the query page and its title standing
on the page's source, the title a required child node built by itself. The
target rules run: a button built on each action,
`page-title { actions: button; }` or a block, its variant `"primary"` at
`!theme` and `"danger"` on `button:method.dangerous` after it; the label's
`title()` runs live. A later map rule orders the actions,
`page-title { actions: sort(attr(name of item())); }`, or the one attaching them
does, `to-sorted(select(...), attr(name of item()))`; the model holds Approve
before Cancel already, so the sort changes nothing. One after it moves Cancel's
first, `move(#cancel, first)` or `move("Cancel", first)`: Cancel, then Approve.
Approve and Cancel are Order's updaters, as the agent marks them. The first
question: `cttt inspect map 'query-page#order page-title::actions'`, or any
selector reaching that title, shows it at
`::pages > page#order::component > query-page#order::title > page-title#order`
and lists `+++ "Approve" method` and `+++ "Cancel" method` under `+ actions`,
under the `sort()` and `move()` lines; types with no Cancel warn `missing-item`
unless the move allows it. `cttt inspect map 'Order' --id` reaches it too, as
every target node on Order. A map rule on `page ::actions`, filling them by
`content:`, attaches them too. The second:
`cttt inspect target 'Order/Cancel' --id`, or `'button:method#cancel'`, shows
`+ variant` with `~~~ "danger"` from the dangerous rule standing, the
`"primary"` line struck under it.

## Answer key for F

`reference-f/rules/kinds.ctts`, `locales.ctts`, `relations.ctts` and
`settings.ctts` are one way; a run writes it all in `f/main.ctts`. Its traps:

- The import path is relative to the sheet writing it: from `f/`,
  `./locales/` names nothing, and a glob matching nothing takes nothing,
  silently; `"../locales/locale.*.json"` loads both. The check: `cttt inspect
  source 'locale'` lists `en` and `tr`.
- The placement block keys each file by its wildcard, `locales: match(1) {
  texts: content(); }`; under `source-id: "name"` a locale declares `name` as
  its ID, its keys `generated-id` without it.
- `first(select(property#name), select(property))` gives a ref every property
  when no Name matches, `too-many-nodes`: the default is a list too, so it's
  `first(select(property#name), first(select(property)))`. A first property
  for every type, then a later rule on `type.properties([name="Name"])`, is
  right too.
- `label: attr(display-name, attr(name));`, the fallback a call too.
- `@config { --app-title: "Baked"; }` and `title: concat(var(--app-title), "
  (", attr(name), ")");`, a custom property every node reads.
- `codes: to-sorted(keys(attr(texts)), item());`, `item()` each key.
- `api-path: join(with(lower(words(attr(name))), first, "api"), "/");`, each
  call taking the list the one inside gives.
- `second-property: nth(select(property), 2);`, none past the end.
- `:root { verbs: without(distinct(words(select(type > method::name))),
  "Quantity", "Monthly", "Sales"); }`: `words()` flattens, `distinct()` keeps
  Delete once.
- The question: `cttt inspect source 'locale#tr::texts > #order'`, the key
  kebab-cased as any name, shows the rule's line, `M~B+0000 ~~~ "Sipariş"`.
- `display: first(select(property#name), first(select(property)));` as
  `default-sort`, the role a mark the relation gives: no rule marks
  `displayed`. `editors: select(method[parameters]);`, `[parameters]` false
  on an empty list; the way back and both roles follow. `type[display#name]`
  or `type[display[name="Name"]]` tests the far end.
- `type { settings: json({ "pageSize": 20 }); }`, Order's after it, and
  `type#reports { settings: json(null); }`: a bare object is a
  `syntax-error`, and `none` would leave it missing. `type[settings] { paged:
  true; }`: JSON's null is falsy. A mark there, `paged: mark?`, is the E trap
  again, built before `settings` is configured.
- `locale { data: json(attr(texts)); }`, the hash an object. In a sheet loading
  before the one adding Turkish Order, it reads `texts` first and warns
  `reads-later`.
- The second question: `cttt inspect source 'Order/Number::displayed' --id`
  shows the relation's rule, `M±B+0000 +++ type -> …:10:3`, as the far end's
  line.

- `kind: enum(var(--default-kind));`: a text never gives a name by itself, so
  `kind: var(--default-kind);` is `type-mismatch`, its tip naming `enum()`;
  `--default-kind: entity;` in `@config` is `unquoted-text`, a custom attribute
  having no list. `type:not([properties]) { kind: report; }` then gives the
  name bare; `"report"` is `type-mismatch`.
- `type[kind=report] { reporting: true; }`, the name bare in the matcher too.
- `page-size: number | enum(unset)?;`, `number | "unset"` being `invalid-type`;
  `type[kind=report] { page-size: unset; }` and `type[page-size>20] { large:
  true; }`, `>` comparing its numbers, so `unset` never matches.
- `size-text: string(attr(page-size));`: a number needs `string()`, a name
  passes as itself.
- `reference-f/rules/headings.ctts`: `heading: string | heading?;` and
  `badges: string | badge*;`, `badge` declaring `name` as its ID under
  `source-id: "name"`, else a key is `generated-id`. Both go in a later tier:
  a node is built, and in the main tier it reads `kind`, `label` and `tags`
  before they're configured, `reads-later`, then `no-hit` as no type has a
  kind yet. `type[kind=entity] { heading: heading { text: attr(label of
  attr(type)); level: 1; } }`: inside the block `attr()` reads the heading,
  `attr(label)` `unknown-attribute`. Order's level by `type#order > heading
  { level: 2; }` after it; `type[kind=report] { heading: attr(label); }`.
- `badges: attr(kind), attr(tags) badge;`: a call before a type gives a node
  per key. Keyed by its methods' names instead, a badge clashes with the
  method of that ID, `duplicate-id`.
- `reference-f/rules/widgets.ctts`: `sample: any?;`, `type { sample:
  attr(page-size); }`, the name `unset` held as text, and Order's `json({
  "rows": 2 })` after it; `type[sample>10] { sampled: true; }` compares its
  numbers, Customer and OrderLine, never Order's JSON or Reports' text.
- `widget: node?;`: `type[kind=report] { widget: heading { level: 3; } }` and
  `type[kind=entity] { widget: attr(kind) badge; }`, a call before the type
  keying it. A node is built, so it goes in a later tier, as the headings do;
  a text there is `type-mismatch`. A heading whose `text` the sheet declares
  required gives the widget's the label too, which passes.
- `anchor: rel(node, anchored)?;` on methods, `method { anchor:
  first(select(> parameter), attr(type)); }`, the parent read by `attr(type)`
  as the default; the role a mark, Delete anchoring Customer and Order. A
  relation to `node` takes no `opposite()`, `invalid-type`.

Each locale's title is `Baked (en)` or `Baked (tr)`; Order's label is Order,
OrderLine's Order Line; Customer sorts by Name, Order by Number, OrderLine by
Product, Reports by none; Order's tags are `domain`, `sales`, Reports' none;
Turkish texts end with Order, its `codes` sorted, Order before OrderLine.
OrderLine's `api-path` is `api/order/line`; the second properties are Email,
Total and Quantity, Reports' none; `verbs` are Rename, Delete, Approve, Cancel
and Change. The display properties are Name, Number and Product, Reports' none,
only Customer `named`; the editors are Rename, Approve and Cancel,
ChangeQuantity and MonthlySales, every type `editable`. Every type but Reports
is `paged`; each locale's `data` holds its texts, Turkish Order included.
Customer, Order and OrderLine are of kind `entity`, Reports `report` and alone
`reporting`; the page sizes are 20, 50, 20 and `unset`, only Order `large`; the
size texts are `"20"`, `"50"`, `"20"` and `"unset"`. Customer, Order and
OrderLine hold a heading node, their labels as text, level 1 but Order's 2;
Reports holds the text `Reports`. The badges are `entity` and a `domain`
badge, Order's a `sales` one after it, and Reports' `report` alone.

## Answer key for D

1. `type#order-lines` names no type:
   `cttt inspect source 'type#order-line::entity' --misses` says
   `expected ID to be #order-lines but it is #order-line`. Fix: the name
   `#order-line`.
2. The dangerous rule is `!override` (a level `debug/main.ctts` defines), so its
   mark runs after the team sheet's `none`:
   `cttt inspect source 'type#order method#cancel::dangerous'` shows the `M±O`
   mark winning over the struck `M±B` `none`, with `! nothing changed` under it:
   the removal ran first, with nothing to remove. Fix: drop `!override`, or
   raise the removal (`!override`).
