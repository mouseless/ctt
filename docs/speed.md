# Speed

The goal is any run under 100 ms on the reference machine (i9-11900H, 8 cores /
16 threads, 32 GB) for a mid-size project. The code is shaped for that from the
start; these choices are about structure, not tuning.

## Measured

### Last and best

| E | Metric      |  Off | Last        | M | Best on A  | Best on B   |
| - | ----------- | ---: | ----------- | - | ---------- | ----------- |
| C | API         | 0.45 | 0.61 s      | B | —          | 0.42 s      |
|   | UI          | 0.19 | 0.62 s      | B | —          | 0.52 s      |
| . | ........... | .... | ........... | . | .......... | ........... |
| H | Rules       | 0.10 | 11 ms       | B | 18 ms      | 10 ms       |
|   | Target      | 0.10 | 113–172 ms  | B | —          | 101–157 ms  |
|   | Compile     | 0.34 | 126 ms      | B | 153–156 ms | 92–94 ms    |
| . | ........... | .... | ........... | . | .......... | ........... |
| M | Root        | 0.50 | 6 ms        | B | 6 ms       | 4 ms        |
|   | Sibling     | 0.40 | 7 ms        | B | 6–7 ms     | 5 ms        |
|   | Keyed       | 0.50 | 18 ms       | B | 18 ms      | 11–12 ms    |
|   | Built       | 0.23 | 27 ms       | B | —          | 22 ms       |
|   | Attach      | 0.19 | 16–19 ms    | B | —          | 13–16 ms    |
|   | Mixed       | 0.33 | 28 ms       | B | —          | 21 ms       |
|   | Keys        | 0.17 | 28 ms       | B | —          | 24 ms       |
|   | Position    | 0.30 | 13 ms       | B | —          | 10 ms       |
|   | Calls       | 0.34 | 23–39 ms    | B | —          | 18–29 ms    |
|   | Role        | 0.17 | 7 ms        | B | —          | 6 ms        |
|   | Load        | 0.50 | 8–24 ms     | B | 7–25 ms    | 3–16 ms     |
|   | List        | 0.43 | 10–20 ms    | B | 21–26 ms   | 6–14 ms     |
|   | Clear       | 0.60 | 8 ms        | B | 6 ms       | 5 ms        |
| . | ........... | .... | ........... | . | .......... | ........... |
| L | Values      | 0.81 | 3.0–4.7 ms  | B | 1.9–4.0 ms | 1.5–2.6 ms  |
|   | Nodes       | 0.39 | 3.9–6.8 ms  | B | 3.8–7.6 ms | 2.1–4.9 ms  |
|   | Sorts       | 0.52 | 4.5–10 ms   | B | 3.5–14 ms  | 2.1–6.6 ms  |
|   | Growth      | 0.33 | 1.6–2.8×    | B | 1.4–3.8×   | 1.1–2.1×    |
|   | Words       |    0 | 6.4–9.9 ms  | B | —          | 6.4–9.9 ms  |
|   | Cases       | 0.18 | 0.88–8.4 ms | B | —          | 0.90–7.1 ms |
|   | Plural      |    0 | 0.93–17 ms  | B | —          | 0.93–17 ms  |
|   | Others      |    0 | 1.2–23 ms   | B | —          | 1.0–23 ms   |
|   | Long        | 0.10 | 0.13–6.8 ms | B | —          | 0.16–6.2 ms |
|   | Parse       | 1.27 | 3.2–5.0 µs  | B | 3 µs       | 2.2 µs      |
|   | File 10k    | 0.32 | 7 ms        | B | 7.5 ms     | 5.3 ms      |
|   | Block 10k   | 0.29 | 12 ms       | B | 13 ms      | 9.3 ms      |
|   | File 100k   | 0.30 | 79 ms       | B | 79 ms      | 61 ms       |
|   | Block 100k  | 0.29 | 126 ms      | B | 127 ms     | 98 ms       |
|   | 250 pages   |    0 | 6 ms        | B | —          | 6 ms        |
|   | 2,500 pages |    0 | 79–82 ms    | B | —          | 79–82 ms    |
|   | Misses      | 0.64 | 28–54 ms    | B | 33–53 ms   | 21–33 ms    |
|   | Inspect     | 1.00 | 4 ms        | B | 3 ms       | 2 ms        |
|   | Traced      | 0.16 | 58 ms       | B | —          | 50 ms       |
|   | Asked       | 0.36 | 15 ms       | B | —          | 11 ms       |

E: C the coverage case, H high, M mid and L low, how much a bench weighs on the
coverage case's figures.

### Coverage

|      Run | M | Sheets | Total  | Parse  | Prepare | Running | Writing |
| -------: | - | ------ | ------ | ------ | ------- | ------- | ------- |
|       #4 | B | API    | 0.61 s | 2.3 ms | 163 ms  | 335 ms  | 106 ms  |
|       #4 | B | UI     | 0.62 s | 3.7 ms | 304 ms  | 294 ms  | 18 ms   |
|       #4 | B | API+UI | 0.87 s | 6.0 ms | 129 ms  | 0.73 s  | —       |
|   #4 old | B | API    | 0.61 s | 2.3 ms | 162 ms  | 338 ms  | 103 ms  |
|   #4 old | B | UI     | 0.61 s | 4.6 ms | 320 ms  | 269 ms  | 17 ms   |
|   #4 old | B | API+UI | 0.91 s | 6.0 ms | 135 ms  | 0.76 s  | —       |
|       #3 | B | API    | 0.51 s | 1.8 ms | 146 ms  | 250 ms  | 109 ms  |
|       #3 | B | UI     | 0.52 s | 4.2 ms | 294 ms  | 209 ms  | 15 ms   |
|       #2 | B | API    | 0.43 s | 1.9 ms | 149 ms  | 204 ms  | 82 ms   |
|       #2 | B | UI     | 0.52 s | 3.4 ms | 289 ms  | 212 ms  | 19 ms   |
| 26-12-24 | B | API    | 0.42 s | 1.9 ms | 77 ms   | 250 ms  | 90 ms   |
| 26-12-24 | B | UI     | 0.72 s | 3.8 ms | 313 ms  | 369 ms  | 34 ms   |
|       #9 | B | API+UI | 0.88 s | 6.0 ms | 153 ms  | 0.72 s  | —       |
|       #8 | B | API+UI | 0.88 s | 5.8 ms | 153 ms  | 0.72 s  | —       |
|       #7 | B | API+UI | 0.84 s | 5.8 ms | 138 ms  | 0.70 s  | —       |
|       #6 | B | API+UI | 0.98 s | 6.8 ms | 149 ms  | 0.82 s  | —       |
|       #5 | B | API+UI | 1.02 s | 6.4 ms | 165 ms  | 0.85 s  | —       |
|       #4 | B | API+UI | 0.99 s | 6.2 ms | 153 ms  | 0.83 s  | —       |
|       #3 | B | API+UI | 1.24 s | 6.5 ms | 241 ms  | 1.00 s  | —       |
|       #2 | B | API+UI | 1.76 s | 7.5 ms | 270 ms  | 1.48 s  | —       |
| 26-12-23 | B | API+UI | 1.71 s | 6.5 ms | 231 ms  | 1.47 s  | —       |
|       #4 | B | API+UI | 1.57 s | 5.3 ms | 265 ms  | 1.30 s  | —       |
|       #3 | B | API+UI | 1.54 s | 5.5 ms | 249 ms  | 1.29 s  | —       |
|       #2 | B | API+UI | 1.68 s | 5.2 ms | 295 ms  | 1.38 s  | —       |
| 26-12-22 | B | API+UI | 1.47 s | 5.5 ms | 245 ms  | 1.22 s  | —       |

### Running

|      Run | M | Rules    | Inspect | Misses     | Target     | Compile    |
| -------: | - | -------- | ------- | ---------- | ---------- | ---------- |
| 26-12-24 | B | 11 ms    | 4 ms    | 28–54 ms   | 113–172 ms | 126 ms     |
|       #9 | B | 10 ms    | 3 ms    | 27–50 ms   | 111–166 ms | 123 ms     |
|       #8 | B | 734 ms   | 4 ms    | 661–786 ms | 118–176 ms | 136 ms     |
|       #7 | B | 495 ms   | 4 ms    | 515–632 ms | 106–159 ms | 124 ms     |
|       #6 | B | 10 ms    | 3 ms    | 26–48 ms   | 108–168 ms | 124 ms     |
|       #5 | B | 10 ms    | 3 ms    | 25–45 ms   | 103–164 ms | 125 ms     |
|       #4 | B | 10 ms    | 3 ms    | 25–49 ms   | 101–157 ms | 122 ms     |
|       #3 | B | 12 ms    | 4 ms    | 28–56 ms   | 114–180 ms | 126 ms     |
|       #2 | B | 16 ms    | 4 ms    | 48–59 ms   | 161–388 ms | 143 ms     |
| 26-12-23 | B | 17 ms    | 4 ms    | 35–57 ms   | 156–255 ms | 142 ms     |
|       #3 | B | 13 ms    | 3 ms    | 28–46 ms   | 191–346 ms | 140 ms     |
|       #2 | B | 59 ms    | 4 ms    | 73–91 ms   | 180–374 ms | 142 ms     |
| 26-12-22 | B | 59 ms    | 3 ms    | 69–88 ms   | 164–377 ms | 127 ms     |
|       #2 | B | 13 ms    | 4 ms    | 28–53 ms   | 160–348 ms | 161–174 ms |
| 26-12-14 | B | 16 ms    | 3–4 ms  | 30–55 ms   | 273–539 ms | 216–218 ms |
|       #3 | A | 20 ms    | 5 ms    | 34–72 ms   | 133–325 ms | 213 ms     |
|       #2 | A | 18 ms    | 10 ms   | 38–67 ms   | 151–321 ms | 183 ms     |
| 26-12-06 | A | 27 ms    | 13 ms   | 47–78 ms   | 151–228 ms | 252 ms     |
| 26-12-05 | B | 19 ms    | 9 ms    | 31–49 ms   | 92–157 ms  | 119 ms     |
|       #2 | B | 12–13 ms | 3 ms    | 27–47 ms   | 79–134 ms  | 102–103 ms |
| 26-12-02 | B | 13–16 ms | 3–4 ms  | 31–54 ms   | 88–182 ms  | 104–110 ms |
|       #2 | A | 18 ms    | 4 ms    | 34–72 ms   | 131–276 ms | 173–175 ms |
| 26-11-30 | A | 16–19 ms | 4 ms    | 34–71 ms   | 181–257 ms | 172–176 ms |
| 26-11-28 | A | 18–22 ms | 3 ms    | 34–70 ms   | 132–193 ms | 153–156 ms |
|       #2 | B | 10–16 ms | 2 ms    | 21–33 ms   | —          | 92–94 ms   |
| 26-11-27 | B | 14 ms    | 2 ms    | 26–37 ms   | —          | 94 ms      |
|       #2 | B | 14–16 ms | 2 ms    | 25–43 ms   | —          | 101–103 ms |
|       #1 | A | 17–19 ms | 3 ms    | 37–56 ms   | —          | 156–157 ms |
| 26-11-26 | B | 13–15 ms | 2–3 ms  | 28–41 ms   | —          | 157–167 ms |
|       #2 | A | 19 ms    | 3 ms    | 33–53 ms   | —          | 217 ms     |
| 26-11-25 | A | 18 ms    | 4 ms    | 45–57 ms   | —          | 227 ms     |
|       #2 | A | —        | —       | —          | —          | 212–216 ms |
|       #1 | A | —        | —       | —          | —          | 208–218 ms |
| 26-11-24 | B | 14 ms    | 2 ms    | 27–39 ms   | —          | 152 ms     |
|       #3 | B | 12–13 ms | 6–10 ms | 27–40 ms   | —          | 118–122 ms |
|       #2 | A | 18–19 ms | 3–5 ms  | 36–63 ms   | —          | 176–178 ms |
|       #2 | B | 20–22 ms | 2–3 ms  | 28–43 ms   | —          | 113–130 ms |
|       #1 | A | 19 ms    | 4 ms    | 28–63 ms   | —          | 152–176 ms |
| 26-11-23 | B | 10–11 ms | 2 ms    | 23–39 ms   | —          | 103–104 ms |
|       #3 | A | 18 ms    | 3 ms    | 36–54 ms   | —          | 150–163 ms |
|       #2 | A | 16–24 ms | 4 ms    | 38–66 ms   | —          | 4.9 s      |
| 26-11-21 | A | 25–32 ms | 3 ms    | 45–81 ms   | —          | —          |
| 26-11-15 | A | 24 ms    | 3 ms    | 42–76 ms   | —          | —          |
|       #2 | B | 15–24 ms | 6 ms    | 30–52 ms   | —          | —          |
| 26-11-13 | B | 35 ms    | 244 ms  | 65–90 ms   | —          | —          |
| 26-11-02 | A | 20 ms    | —       | —          | —          | —          |

### Parsing and loading

|      Run | M | Parse      | File 10k | Block 10k | File 100k  | Block 100k |
| -------: | - | ---------- | -------- | --------- | ---------- | ---------- |
| 26-12-24 | B | 3.2–5.0 µs | 7 ms     | 12 ms     | 79 ms      | 126 ms     |
|       #9 | B | 3.1–4.1 µs | 7 ms     | 12 ms     | 78 ms      | 119 ms     |
|       #8 | B | 2.7–4.5 µs | 9 ms     | 13 ms     | 85 ms      | 123 ms     |
|       #7 | B | 2.8–4.4 µs | 7 ms     | 11 ms     | 74 ms      | 117 ms     |
|       #6 | B | 3.0–4.1 µs | 10 ms    | 13 ms     | 85 ms      | 133 ms     |
|       #5 | B | 2.7–4.3 µs | 8 ms     | 12 ms     | 83 ms      | 125 ms     |
|       #4 | B | 2.6–4.6 µs | 8 ms     | 12 ms     | 86 ms      | 127 ms     |
|       #3 | B | 2.8–4.2 µs | 8 ms     | 13 ms     | 92 ms      | 135 ms     |
|       #2 | B | 2.9–4.9 µs | 10 ms    | 18 ms     | 105 ms     | 151 ms     |
| 26-12-23 | B | 3.2–4.5 µs | 8 ms     | 13 ms     | 95 ms      | 136 ms     |
|       #3 | B | 2.5–3.7 µs | 6 ms     | 11 ms     | 82 ms      | 121 ms     |
|       #2 | B | 2.3–4.1 µs | 7 ms     | 11 ms     | 78 ms      | 119 ms     |
| 26-12-22 | B | 2.3–3.6 µs | 9 ms     | 10 ms     | 84 ms      | 126 ms     |
|       #2 | B | 2.6–4.1 µs | 9–12 ms  | 12–14 ms  | 103–111 ms | 141–151 ms |
| 26-12-14 | B | 2.5–3.7 µs | 13–14 ms | 17–18 ms  | 169–183 ms | 201–211 ms |
|       #3 | A | 3.6–4.3 µs | 8.7 ms   | 13 ms     | 97 ms      | 135 ms     |
|       #2 | A | 3.5–4.4 µs | 8.4 ms   | 13 ms     | 79 ms      | 127 ms     |
| 26-12-06 | A | 4.8–5.8 µs | 7.5 ms   | 13 ms     | 98 ms      | 141 ms     |
| 26-12-05 | B | 2.7–3.9 µs | 5.3 ms   | 9.3 ms    | 61 ms      | 98 ms      |
|       #2 | B | 2.7–2.8 µs | —        | —         | —          | —          |
| 26-12-02 | B | 2.4–3.0 µs | —        | —         | —          | —          |
|       #2 | A | 3.6–3.9 µs | —        | —         | —          | —          |
| 26-11-30 | A | 3.4–3.7 µs | —        | —         | —          | —          |
| 26-11-28 | A | 3.3–3.6 µs | —        | —         | —          | —          |
|       #2 | B | 2.2–2.5 µs | —        | —         | —          | —          |
| 26-11-27 | B | 2.2 µs     | —        | —         | —          | —          |
|       #2 | B | 2.5 µs     | —        | —         | —          | —          |
|       #1 | A | 3 µs       | —        | —         | —          | —          |
| 26-11-26 | B | 5 µs       | —        | —         | —          | —          |
|       #2 | A | 7 µs       | —        | —         | —          | —          |
| 26-11-25 | A | 7 µs       | —        | —         | —          | —          |
| 26-11-24 | B | 5 µs       | —        | —         | —          | —          |
|       #3 | B | 5 µs       | —        | —         | —          | —          |
|       #2 | A | 7 µs       | —        | —         | —          | —          |
|       #2 | B | 5 µs       | —        | —         | —          | —          |
| 26-11-23 | A | 7 µs       | —        | —         | —          | —          |
|       #3 | A | 7 µs       | —        | —         | —          | —          |
|       #2 | A | 7 µs       | —        | —         | —          | —          |
| 26-11-21 | A | 8 µs       | —        | —         | —          | —          |
| 26-11-15 | A | 7 µs       | —        | —         | —          | —          |
|       #2 | B | 5 µs       | —        | —         | —          | —          |
| 26-11-13 | B | 5 µs       | —        | —         | —          | —          |
| 26-11-02 | A | 4 µs       | —        | —         | —          | —          |

### Lists

|      Run | M | Load     | List     | Clear    | Keyed    | Sibling | Root   |
| -------: | - | -------- | -------- | -------- | -------- | ------- | ------ |
| 26-12-24 | B | 8–24 ms  | 10–20 ms | 8 ms     | 18 ms    | 7 ms    | 6 ms   |
|       #9 | B | 7–23 ms  | 10–21 ms | 9 ms     | 16 ms    | 6 ms    | 5 ms   |
|       #8 | B | 7–27 ms  | 14–20 ms | 9 ms     | 19 ms    | 6 ms    | 6 ms   |
|       #7 | B | 5–22 ms  | 11–18 ms | 7 ms     | 16 ms    | 5 ms    | 5 ms   |
|       #6 | B | 5–23 ms  | 10–18 ms | 9 ms     | 16 ms    | 6 ms    | 8 ms   |
|       #5 | B | 5–26 ms  | 10–18 ms | 7 ms     | 17 ms    | 6 ms    | 5 ms   |
|       #4 | B | 5–24 ms  | 10–18 ms | 7 ms     | 16 ms    | 6 ms    | 6 ms   |
|       #3 | B | 5–24 ms  | 11–19 ms | 8 ms     | 20 ms    | 7 ms    | 6 ms   |
|       #2 | B | 4–30 ms  | 11–20 ms | 8 ms     | 20 ms    | 7 ms    | 7 ms   |
| 26-12-23 | B | 5–26 ms  | 11–17 ms | 8 ms     | 19 ms    | 7 ms    | 7 ms   |
|       #3 | B | 4–24 ms  | 13–21 ms | 7 ms     | 17 ms    | 6 ms    | 6 ms   |
|       #2 | B | 4–27 ms  | 13–20 ms | 7 ms     | 18 ms    | 6 ms    | 7 ms   |
| 26-12-22 | B | 3–22 ms  | 12–18 ms | 7 ms     | 16 ms    | 6 ms    | 5 ms   |
|       #2 | B | 5–30 ms  | 13–19 ms | 8 ms     | 24 ms    | 7 ms    | 6–7 ms |
| 26-12-14 | B | 9–40 ms  | 13–74 ms | 16 ms    | 26–39 ms | 7 ms    | 6–7 ms |
|       #3 | A | 6–41 ms  | 21–26 ms | 14 ms    | 20 ms    | 8 ms    | 10 ms  |
|       #2 | A | 7–31 ms  | 22–39 ms | 17 ms    | 28 ms    | 8 ms    | 8 ms   |
| 26-12-06 | A | 8–31 ms  | 24–39 ms | 13 ms    | 47 ms    | 16 ms   | 14 ms  |
| 26-12-05 | B | 3–19 ms  | 15–16 ms | 6 ms     | 12 ms    | 6 ms    | 6 ms   |
|       #2 | B | 3–16 ms  | 14–22 ms | 6 ms     | 16–18 ms | 5–7 ms  | 4–5 ms |
| 26-12-02 | B | 4–18 ms  | 14–22 ms | 7 ms     | 14 ms    | 5 ms    | 5 ms   |
|       #2 | A | 30–63 ms | 18–44 ms | 8 ms     | 31 ms    | 7–8 ms  | 7 ms   |
| 26-11-30 | A | 26–36 ms | 17–52 ms | 8 ms     | 30 ms    | 7 ms    | 7 ms   |
| 26-11-28 | A | 7–25 ms  | 27–33 ms | 9–19 ms  | 17–28 ms | 7 ms    | 6–7 ms |
|       #2 | B | 6–17 ms  | 11–18 ms | 5–7 ms   | 11–12 ms | 5 ms    | 4 ms   |
| 26-11-27 | B | 4–19 ms  | 15–20 ms | 7 ms     | 13 ms    | 5 ms    | 6 ms   |
|       #2 | B | 5–20 ms  | 14–23 ms | 7–8 ms   | 13–21 ms | 5–6 ms  | 5 ms   |
|       #1 | A | 10–25 ms | 18–30 ms | 15 ms    | 23–24 ms | 7–8 ms  | 7–8 ms |
| 26-11-26 | B | 9–21 ms  | 15–22 ms | 6–7 ms   | 14–15 ms | 6–7 ms  | 5 ms   |
|       #2 | A | 11–25 ms | 26–27 ms | 8 ms     | 18 ms    | 7 ms    | 7 ms   |
| 26-11-25 | A | 12–25 ms | 25–27 ms | 8 ms     | 19 ms    | 8 ms    | 8 ms   |
|       #2 | A | —        | —        | 12–16 ms | 26–30 ms | 6–7 ms  | 6 ms   |
|       #1 | A | —        | —        | 8–16 ms  | 18–27 ms | 6–10 ms | —      |
| 26-11-24 | B | 8–18 ms  | 14–15 ms | 7 ms     | 19 ms    | 5 ms    | 5 ms   |
|       #3 | B | 7–22 ms  | 14–20 ms | 5 ms     | 11–15 ms | —       | —      |
|       #2 | A | 10–26 ms | 27–31 ms | 6 ms     | 14–20 ms | —       | —      |
|       #2 | B | 8–21 ms  | 14–21 ms | 5–6 ms   | 11–15 ms | —       | —      |
|       #1 | A | 12–25 ms | 21–31 ms | 7 ms     | 14–29 ms | —       | —      |
| 26-11-23 | B | 8–20 ms  | 14–24 ms | 5–6 ms   | 15–16 ms | —       | —      |
|       #3 | A | 13–25 ms | 21–33 ms | 7 ms     | 14–24 ms | —       | —      |
|       #2 | A | 19–32 ms | 19–46 ms | 1.4 s    | 249 ms   | —       | —      |
| 26-11-21 | A | 17–34 ms | 18–56 ms | —        | —        | —       | —      |
| 26-11-15 | A | 31–51 ms | 18–30 ms | —        | —        | —       | —      |
|       #2 | B | 15–25 ms | 6–14 ms  | —        | —        | —       | —      |
| 26-11-13 | B | 23–25 ms | 41–52 s  | —        | —        | —       | —      |

### Writing

|      Run | M | 250 pages | 2,500 pages |
| -------: | - | --------- | ----------- |
| 26-12-14 | B | 6 ms      | 79–82 ms    |

### Unions

|      Run | M | Attach   | Built     | Mixed | Keys     | Position |
| -------: | - | -------- | --------- | ----- | -------- | -------- |
| 26-12-24 | B | 16–19 ms | 27 ms     | 28 ms | 28 ms    | 13 ms    |
|       #9 | B | 17–18 ms | 25 ms     | 24 ms | 27 ms    | 13 ms    |
|       #8 | B | 16–19 ms | 27 ms     | 22 ms | 28 ms    | 13 ms    |
|       #7 | B | 13–17 ms | 23 ms     | 21 ms | 25 ms    | 10 ms    |
|       #6 | B | 15–18 ms | 24 ms     | 21 ms | 26 ms    | 11 ms    |
|       #5 | B | 14–16 ms | 24 ms     | 22 ms | 25 ms    | 11 ms    |
|       #4 | B | 13–16 ms | 22 ms     | 21 ms | 24 ms    | 10 ms    |
|       #3 | B | 16–18 ms | 24 ms     | 25 ms | 29 ms    | 12 ms    |
|       #2 | B | 19–26 ms | 30 ms     | 27 ms | 29 ms    | 12 ms    |
| 26-12-23 | B | 18–22 ms | 30 ms     | 27 ms | 29 ms    | 13 ms    |
|       #3 | B | 20–23 ms | 31 ms     | 28 ms | 25 ms    | 11 ms    |
|       #2 | B | 18–23 ms | 30 ms     | 26 ms | 24 ms    | 11 ms    |
| 26-12-22 | B | 19–22 ms | 33 ms     | 26 ms | 25 ms    | 11 ms    |
|       #2 | B | 23–27 ms | 36 ms     | 29 ms | 26 ms    | 11–12 ms |
| 26-12-14 | B | 24–27 ms | 3.2–3.4 s | 30 ms | 28–29 ms | 12–15 ms |

|      Run | M | Calls     | Traced   | Asked    | Role       |
| -------: | - | --------- | -------- | -------- | ---------- |
| 26-12-24 | B | 23–39 ms  | 58 ms    | 15 ms    | 7 ms       |
|       #9 | B | 22–34 ms  | 55 ms    | 16 ms    | 6 ms       |
|       #8 | B | 24–39 ms  | 54 ms    | 16 ms    | 7 ms       |
|       #7 | B | 21–32 ms  | 53 ms    | 14 ms    | 6 ms       |
|       #6 | B | 23–35 ms  | 56 ms    | 15 ms    | 7 ms       |
|       #5 | B | 22–41 ms  | 53 ms    | 14 ms    | 7 ms       |
|       #4 | B | 18–29 ms  | 50 ms    | 15 ms    | 6 ms       |
|       #3 | B | 22–38 ms  | 57 ms    | 15 ms    | 7 ms       |
|       #2 | B | 26–49 ms  | 67 ms    | 19 ms    | 8 ms       |
| 26-12-23 | B | 28–45 ms  | 61 ms    | 14 ms    | 8 ms       |
|       #3 | B | 24–40 ms  | 57 ms    | 12 ms    | 7 ms       |
|       #2 | B | 30–44 ms  | 59 ms    | 11 ms    | 6 ms       |
| 26-12-22 | B | 23–40 ms  | 60 ms    | 12 ms    | 6 ms       |
|       #2 | B | 54–76 ms  | 65–66 ms | 12–13 ms | 7 ms       |
| 26-12-14 | B | 60–106 ms | 81–87 ms | 12–13 ms | 333–335 ms |

### Functions

|      Run | M | Values     | Nodes      | Sorts      | Growth   |
| -------: | - | ---------- | ---------- | ---------- | -------- |
| 26-12-24 | B | 3.0–4.7 ms | 3.9–6.8 ms | 4.5–10 ms  | 1.6–2.8× |
|       #9 | B | 2.5–5.1 ms | 3.5–8.7 ms | 4.2–8.7 ms | 1.7–3.2× |
|       #8 | B | 3.4–4.6 ms | 4.2–11 ms  | 5.8–14 ms  | 1.8–2.5× |
|       #7 | B | 2.6–3.8 ms | 3.4–9.1 ms | 3.9–8.9 ms | 1.7–2.8× |
|       #6 | B | 2.8–3.7 ms | 3.8–7.1 ms | 4.2–8.9 ms | 1.8–2.4× |
|       #5 | B | 2.5–3.5 ms | 3.5–6.7 ms | 4.2–9.4 ms | 1.8–2.2× |
|       #4 | B | 2.5–3.4 ms | 3.5–6.6 ms | 4.1–8.7 ms | 1.7–2.1× |
|       #3 | B | 3.0–4.0 ms | 4.5–8.6 ms | 4.4–10 ms  | 1.8–2.7× |
|       #2 | B | 2.5–3.7 ms | 4.3–9.3 ms | 4.9–11 ms  | 1.1–2.1× |
| 26-12-23 | B | 2.6–3.5 ms | 4.3–9.5 ms | 5.7–12 ms  | 1.8–2.2× |
|       #3 | B | 1.7–2.9 ms | 3.4–10 ms  | 3.0–9.3 ms | 1.3–2.7× |
|       #2 | B | 1.9–3.3 ms | 3.3–9.8 ms | 2.8–9.7 ms | 1.8–2.8× |
| 26-12-22 | B | 1.5–2.6 ms | 2.9–9.3 ms | 2.8–8.5 ms | 2.1–2.6× |
|       #2 | B | 1.9–3.3 ms | 2.6–5.7 ms | 3.4–14 ms  | 2.0–3.1× |
| 26-12-14 | B | 2.0–3.9 ms | 2.8–7.9 ms | 3.6–14 ms  | 1.9–3.2× |
|       #3 | A | 3.2–4.4 ms | 3.8–7.6 ms | 4.4–15 ms  | 1.4–3.8× |
|       #2 | A | 1.9–4.0 ms | 3.6–29 ms  | 3.5–14 ms  | 0.5–6.6× |
| 26-12-06 | A | 2.1–4.8 ms | 3.9–17 ms  | 7.4–19 ms  | 0.9–5.3× |
| 26-12-05 | B | 1.1–2.8 ms | 2.1–4.9 ms | 2.1–6.6 ms | 1.1–6.1× |
| 26-12-04 | B | 1.3–4.7 ms | 2.0–9.8 ms | 2.7–11 ms  | 1.9–2.5× |

### Wording

|      Run | M | Words      | Cases       | Plural     | Others     | Long          |
| -------: | - | ---------- | ----------- | ---------- | ---------- | ------------- |
|       #6 | B | 6.4–9.9 ms | 0.88–8.4 ms | 0.93–17 ms | 1.2–23 ms  | 0.13–6.8 ms   |
|       #5 | B | 6.5–12 ms  | 0.90–7.1 ms | 0.94–26 ms | 0.99–26 ms | 0.12–6.5 ms   |
|       #4 | B | 6.6–16 ms  | 0.88–10 ms  | 0.95–20 ms | 0.93–26 ms | 0.13–6.7 ms   |
|       #3 | B | 14 ms      | 0.90–8.1 ms | 0.98–20 ms | 1.0–23 ms  | 0.16–6.2 ms   |
|       #2 | B | 6.6–10 ms  | 0.92–8.1 ms | 0.97–21 ms | 0.98–25 ms | 0.12–6.5 ms   |
| 26-12-04 | B | 45–49 ms   | 73–137 ms   | 469–517 ms | 105–112 ms | 0.89 ms–5.1 s |

### Reading the tables

Last and best gives each column below by its effect, E, shown on its group's
first row; then Off, how far its newest figure is above the best of the machine
it ran on, 0.25 for a quarter, then that figure, M the machine, and each
machine's best, by the top of its range; Target's best counts only runs on
today's pages, since B's 26-12-14. Below the coverage case, its rows go hottest
first, as the coverage case's profile spends its time: matching rules, building
the target, preparing rules, then selecting, building nodes, lists, functions
and wording; parsing and writing weigh least, and the inspect questions are no
part of a build. Each table lists its runs newest first, M the machine each ran
on: A is the reference machine, an i9-11900H with 8 cores / 16 threads and 32
GB, and B Linux on Apple silicon, 4 cores and 15 GB. `#2` is the second run, on
its machine, of the date below it; a dash is a bench not in that run yet. Times
vary by a third from run to run. The coverage case is the one that matters: the
others each blow up one feature, so they catch a slowdown, while the gains come
from profiling the coverage case. Rules, Misses and Compile's run in `#7` and
`#8` show such a slowdown: the node index stopped narrowing by an ancestor's
ID; `#9` has it back.

`make bench` builds every bench into one release binary, `bench/benches.cr`, and
runs them in turn, collecting garbage before each bench and each timed step;
`make bench ARGS=coverage` runs the benches named, by their file's name less
`_bench.cr`. `make bench-write` and `make bench-utils` run apart from it.

- **Coverage:** `coverage_bench.cr`, the coverage check's sheets in
  `misc/evals/baked-coverage` on its `model.json`, the playground's namespaces
  copied up to about 5,000 types, five methods and properties a type: the
  parse, prepare, run and write of its api and ui runs, each meant to take
  200 ms. The two aren't added up, as they won't run together: api runs when
  the .NET part changes, ui when the UI does. API+UI is one run of both, from
  before they were split, its writing not timed. Each figure is the worst
  measured. From `#2` of 26-12-24 the model is the whole playground, copied 17
  times where a slice of it was copied 45, so its figures don't compare with
  those before. From `#3` the api run builds and writes the API model too, from
  `#4` the data access and services as well, and the UI has an actions column on
  each list of a type with actions. `#4 old` is the code before `#4`'s on the
  same sheets, the two run in turn: none of `#4`'s added time is the code's.
  Their API+UI is `#9`'s sheets and model, run one last time.
- **Running:** Rules is `run_bench.cr`'s 10,000 rules on 11,000 nodes; Inspect
  `inspect_bench.cr`'s `inspect source 'method'` there, cut at 1,000 lines, and
  Misses its three `--misses` questions on single nodes; Target is
  `target_bench.cr`'s six shapes, map rules building a page per type, on 2,500
  types of 43 components a page, and before B's 26-12-14 on 10,000 types of ten
  buttons; Compile is `change_bench.cr`'s prepare of 10,000 rules reading an
  attribute none writes.
- **Parsing and loading:** Parse is `parse_bench.cr`, per rule; File and Block
  are `tree_bench.cr`, a tree of 10,000 or 100,000 nodes loaded from a JSON file
  or a `@source tree` block, its parse and prepare.
- **Writing:** `write_bench.cr`, `make bench-write`, the target of
  `target_bench.cr`, its values given, written as one file.
- **Lists:** Load is `list_bench.cr`'s loading of 20,000 items, given or
  generated IDs, and List `inspect source 'item'` on them; Clear is
  `change_bench.cr`'s `items: empty` on that list, Keyed a keyed child built on
  each item, none with an ID, Sibling `first(select(& > item#item0))` on each of
  2,000 items holding 5 kids, and Root `first(select(:root item#item0))` on
  them.
- **Unions:** `union_bench.cr` on 20,000 values or nodes: Attach is a map rule
  attaching them to a `string | inner*` list, `auto` implied or a text given,
  and Built a node built on each; Mixed a `select()` of a mixed list, its nodes
  5 deep; Keys nodes keyed by a `split()` call, Position a rule on
  `:nth-child()` among them, and Calls a `mark | string` call on each, single
  and listed; Traced texts written to a split list in a traced run, and Asked
  `inspect source` on it. Role is `relation_bench.cr`, a role taken back from a
  node 4,000 refs reach.
- **Functions:** `function_bench.cr` on 20,000 items: Values is `concat()`,
  `join()`, `nth()`, `distinct()`, `without()`, `with()`, `insert()` and
  `move()` on names; Nodes `nth()`, `distinct()`, `without()` and `move()` on
  items; Sorts `to-sorted()` and `sort()` on both; Growth each on 20,000 items
  over its time on 10,000.
- **Wording:** `wording_bench.cr`, `make bench-utils`, run only by a work item
  adding or changing a utility's function: each `Ctt::Wording` function 200,000
  times, on 6 names repeated and 10,000 distinct ones. Words is `words`; Cases
  the other nine cases; Plural `plural`, `singular`, `inflected` and `counted`;
  Others the rest; Long `words`, `kebab`, `title`, `plural` and `without_words`
  on one text of 40,000 words, ASCII and not.

## In place

- **Interned names.** Every name becomes a number (`Names`), names that find
  each other sharing one, so matching compares numbers instead of strings.
- **Names, once.** A name as a selector or declaration holds it is worked out
  once per node type, its attribute and key, and once for its number, then
  read back by the very string it is, not hashed again.
- **Less built per node.** The node types an attribute holds and its data
  types are worked out once. A selector with nothing computed is used as it
  is; one with something computed is bound from its last part, the rest only on
  a hit. Nodes the walk enters alike share one state, and a part's keep picks
  its nodes without building a list of them. A node shares its type, not a
  copy, and finds its children through the attributes holding them alone.
- **A node index.** For each rule, `NodeIndex` picks the nodes that could match:
  by the most specific part of the selector's last compound (a given ID, then a
  mark, then a node type), or the nodes below an ancestor named by ID, whichever
  is fewer.
  Its buckets follow the child nodes rules build and take out, removals dropped
  all at once when a rule next asks, and nodes without a given ID stay out of
  its names.
- **Stepped searches.** `select()` steps through its selector from the left: `>`
  reaches only a node's children, and a given ID finds them through the node's
  children by ID, kept until its children change; an exact ID, or one computed
  from `current()`, literals and text functions over them, worked out once a
  search, does so past 16 children. A search from `:root` takes its first step
  from `NodeIndex`'s buckets, and one from a node's own part, as in
  `:has(::x > #key)`, reads that part, not every node below.
- **Entries by key.** A hash's entries found by key, with `> #key` or
  `::x(#key)`, come from an index of its keys, by name and as written, kept
  until the hash changes.
- **Right-to-left matching.** A selector checks the node itself first, and its
  ancestors only on a hit; matching never builds the explanation a miss gets in
  `inspect --misses`.
- **Memory by the tree's size.** Reading a tree reserves 64 bytes per byte of
  its text, so the collector stops less often; a small tree reserves next to
  nothing, and a run needing more grows as it goes. On Linux it's asked for in
  2 MB pages, about 80 ms less on the coverage case, not measured elsewhere.
- **Written as it's read.** An export goes from the nodes straight to its file,
  no JSON tree built in between.
- The tree is parsed once and never copied, and its node list is built once.
- The trace is recorded only when asked for, and misses are judged only for the
  nodes asked about, in a replay.
- An answer stops at 20 lines, an agent's at 5 (`--limit`), and what's past
  it isn't built.
- Each stage is timed on its own: `--timings` prints how long each took, so a
  slowdown points at one stage, and `make bench` times each stage on generated
  projects and the coverage case.

## Still to come

By expected gain, largest first, each a guess, none measured: on
B-2026-12-14-2's 2,500 pages, where the build alone, the Target row, takes 160
to 348 ms, writing 80, and compiling 10,000 rules 140. A whole run of them,
timed once from the sheet to the written file, three shapes three times each,
took 360 to 860 ms: prepare 130 to 210, the run 210 to 630, writing 30 to 220,
no garbage collected between the stages as the benches do.

| Idea                                                     | Expected gain |
| -------------------------------------------------------- | ------------: |
| [Incremental evaluation](#incremental-evaluation)        |    360–860 ms |
| [Memoized subtrees](#memoized-subtrees)                  |     80–170 ms |
| [Parallel subtrees](#parallel-subtrees)                  |     80–170 ms |
| Compiled sheets                                          |        110 ms |
| [Content-addressed exports](#content-addressed-exports)  |         80 ms |
| Compact output                                           |         20 ms |
| The lazy DFA of [top-down matching](#top-down-matching)  |         10 ms |
| Wording's caches                                         |   memory only |

Incremental evaluation gains the whole run when no input changed, else all but
the changed files' share. Memoized subtrees gain up to half the build, by how
often a subtree repeats, and parallel ones build 1.5 to 2 times as fast on 4
cores, the collector unsplit, on a large target only. Compiled sheets gain 110
of compiling's 140 ms on 10,000 rules, less with fewer. Content-addressed
exports gain up to all of writing, less the hashing, and compact output a
quarter of it. Entering a node is about 4% of the build, the lazy DFA's share.

In [ROADMAP.md](../ROADMAP.md):

- **Writing:** compact output.
- **Compiled sheets:** compiling reads the schema, never the data, and leaves
  a list of declaration records in memory, so each sheet's can be kept on disk
  between runs, as binary, keyed by a hash of its text, the schema, the layers
  and the version, and only a changed sheet compiled again. Each record writes
  itself field by field, names into one string table, node types looked up in
  the schema on load. The format is the easy part; what a sheet's compiling
  reads from other sheets is the work. On B-2026-12-14-2 the 10,000 rules
  compile in 140 ms past their 27 of parsing: sharing a rule's selector types
  and checkers among its declarations is guessed to bring that to 110, a cache
  to 20 or 30, and a parser slicing its input, as native CSS ones do, the 27
  to 5 or 10.
- **Wording's caches:** `Ctt::Wording`'s memo caches live as long as the
  process. A process that stays up (watch, guest mode) clears them per run, and
  parallel subtrees keep them per thread.

## Tried and dropped

- **Compiled rules** (26-12-23): each selector turned into closures per node
  type, its names, places and values settled once. On the coverage case's
  source rules, finding the same nodes took 133 to 144 ms against 149 to 157,
  and 25 against 33 on the 80 rules compiling whole. Plain value writes take
  about 20 ms in all, so compiling them gains little either. Building and
  mapping nodes wasn't tried compiled. Not to be confused with compiled
  sheets, a cache of what compiling leaves.
- **A larger starting heap** (26-12-23): 512 MB took about 50 ms off the
  coverage case, at a peak of 716 MB against 290.

## Target build

Top-down matching is built, as a state set per node; the lazy DFA, memoized
subtrees, content-addressed exports, incremental evaluation and parallel
subtrees aren't yet.

### Top-down matching

The target is built from its root down
([transformation](../lang/transformation.md)), so its selectors match left to
right, as streaming XPath engines do, not right to left.

Before the run, every map and target selector compiles into one automaton, each
prefix of compounds a state: a descendant space keeps a state active at every
level below, `>` for one level.

Entering a node steps its parent's state set by the node's facts, read from its
source (type, `#x`, `.x`, `[x]`, only those some selector mentions); the states
reaching a selector's end are the rules that apply, so no declaration runs to
know them.

Built lazily as a DFA, each distinct state set interned to an integer and each
(state, facts) step memoized (Green et al., _Processing XML Streams with
Deterministic Automata_, 2004), a node's context is one integer: the selector
parts its ancestors left pending.

Today `Transforming::Automaton` keeps the state set as it is, the prefixes
matching at a node and those still open below it, and interns each distinct set
to an integer, its `id`; each step tests the compounds its prefixes wait for,
unmemoized.

### Memoized subtrees

Within a run: a method renders the same button and dialog on many pages. A
target value never reads upward, only the source, which is fixed before the
target is built, so a subtree is a function of its type, its source node and its
context state.

That key is known on entering the node: look it up before descending, a hit
copying the stored subtree and skipping everything under it, and store the
finished subtree on leaving.

A rule inside that depends on an ancestor (`page#orders field`) keeps its part
pending in the state, so the key differs where it must. `~` and positions read a
node's siblings, outside its subtree: a node whose own match uses them skips the
cache, its children still using it.

Keyed on the source node's Merkle hash rather than its ref ID, from its
attributes and its children's hashes, links as their ref IDs, computed once
bottom-up after the source rules, equal subtrees of different source nodes share
too.

### Parallel subtrees

A node's children never read each other: a target value reads only the fixed
source and what its ancestors pass down, and a parent builds its whole list
before any item goes deeper. So each sibling subtree can build on a core of its
own, fork-join, as work-stealing schedulers split recursive work.

Crystal's fibers run on one thread by default; a
`Fiber::ExecutionContext::Parallel` with a worker per core takes the subtrees,
on every platform the tool ships for. What a run shares today, the node index,
the history, the requests and the errors, is kept per subtree and merged in tree
order, so the tree, the messages and `inspect` stay the same whatever finishes
first.

It pays only on a large target: a small subtree builds faster than a fiber
starts, so it stays on its parent's fiber. It's switched on once the map and
target benches show the build's share of a run.

The collector takes a third of a target build on B, and 9 to 14% more goes to
zeroing what was just allocated; a parallel build splits neither, and its
marking already runs on 3 helper threads. So cutting allocation comes first.

### Content-addressed exports

Each shared subtree also gets a content hash, of what it writes, computed on
leaving it from its children's, and is written as its own file named by it
(`shared/a3f9c2.json`, as bundlers name `[contenthash]` assets), referenced from
where it's used: a Vue page reads the files it references.

A file whose name exists isn't written again, so a run writes only what changed.
The files form a Merkle DAG, as git's objects do: a changed subtree rewrites its
file and those on its path up, nothing else.

Named by hash, never by hand, as a name would promise a sameness a context rule
can break. Needs baked's page format to take a reference.

### Incremental evaluation

Between runs: keep each key and its result, a constructive trace in Mokhov,
Mitchell and Peyton Jones's _Build Systems à la Carte_ (2018), as Bazel keys an
action on its inputs' digests.

The key then holds the source node's Merkle hash, and the source a node reads
outside its own subtree (links crossed with `->`, `select(:root ...)`, function
results) is recorded and its hashes verified next run. Early cutoff: a node
rebuilt with the same content hash leaves its readers' keys unchanged.

Coarse to fine:

- one hash of all inputs skips the run
- content hashes leave unchanged files unwritten
- per page, in a process that stays up (watch, guest mode)
- per node, only if those aren't fast enough

The dump helps: one model file per assembly, rewritten only when its MVID
changes.

> [!NOTE]
>
> Consider using Ref ID for that. so same full-id must have the same subtree. If
> generated ID calculation guarantees the uniqueness of subtree, then this work
> can be done through IDs. In other words, consider using Ref ID to keep the
> unique value instead of creating another internal field.
