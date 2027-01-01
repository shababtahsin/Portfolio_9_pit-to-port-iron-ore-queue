# Pit to Port: Why Do Iron Ore Ships Wait?

**An end-to-end SQL Server and Power BI project on five years of real port data from Brazil (2021 to 2025).**

> **The answer:** ships keep arriving at a queue that is already long. Half of all the waiting happens at one port, Ponta da Madeira. The first fix to pay for is better arrival planning there, worth an estimated **US$19m to US$33m a year**.

| 8,749 | 6.7 days | 76% | 51% | US$178m |
|:---:|:---:|:---:|:---:|:---:|
| ship arrivals | average wait | of port time is waiting | of waiting is at one port | estimated cost in 2025 |

![Power BI page 1: executive overview](powerbi/01%20Executive%20overview.png)

---

## The business question

> Why do iron ore export ships wait so long at Brazilian ports, how much could it cost, and which one fix should management pay for first?

I broke this into **30 smaller questions**. All 30 are answered below.

```mermaid
flowchart TD
    A["Why do iron ore ships wait?"]
    A --> B["01 Executive overview<br>Q01 to Q09"]
    A --> C["02 Operational drivers<br>Q10 to Q18"]
    A --> D["03 Port performance<br>Q19 to Q25"]
    B --> E["04 Cost and solutions<br>Q26 to Q30"]
    C --> E
    D --> E
    E --> F["Fund a pilot of better<br>arrival planning"]

    classDef start fill:#092b41,stroke:#5fb3b3,color:#ffffff
    classDef page fill:#008982,stroke:#092b41,color:#ffffff
    classDef cost fill:#78350f,stroke:#fbbf24,color:#ffffff
    classDef answer fill:#065f46,stroke:#34d399,color:#ffffff
    class A start
    class B,C,D page
    class E cost
    class F answer
```

---

## 01 Executive overview: how bad is the waiting?

| ID | Question | Answer | What it means |
|:---:|---|---|---|
| Q01 | How many ship arrivals were there? | **8,749** at 18 ports | Sets the size of the operation. |
| Q02 | How many times did ships berth? | **8,777**. 28 ships berthed twice on the same trip. | Berths do slightly more work than the arrivals suggest. |
| Q03 | How much iron ore was exported? | **1.86 billion tonnes** | Small improvements apply to a huge amount of ore. |
| Q04 | What is the average wait? | **6.7 days** | Almost a week lost before loading even starts. |
| Q05 | What is the median wait? | **4.2 days**. A few very long waits pull the average up. | Look at the extreme waits, not just the average. |
| Q06 | How many days were spent waiting in total? | **58,411 ship-days** | This is the number the cost estimate is built on. |
| Q07 | How often did a ship wait 14 days or more? | **13.2%** of measured waits (1,162 of 8,774). They make up 43% of all the waiting. | A small group of ships causes a big share of the problem. |
| Q08 | How much of a ship's time in port is waiting? | **76%** | The biggest gain is before the ship berths, not during loading. |
| Q09 | Are waits getting better or worse? | **Better.** The average fell 43%, from 8.3 days in 2021 to 4.7 in 2025. | Use 2025 for costs, so the problem isn't overstated. |

```mermaid
%%{init: {"themeVariables": {"xyChart": {"plotColorPalette": "#008982"}}}}%%
xychart-beta
    title "Average wait by year (days)"
    x-axis ["2021", "2022", "2023", "2024", "2025"]
    y-axis "Days" 0 --> 10
    bar [8.3, 8.3, 6.7, 5.6, 4.7]
```

<details>
<summary><b>See the numbers for each year</b></summary>

| Year | Average wait | Median wait | Waits of 14+ days | Port time spent waiting | Total waiting days |
|:---:|---:|---:|---:|---:|---:|
| 2021 | 8.30 | 5.89 | 18.78% | 80.20% | 14,401 |
| 2022 | 8.32 | 5.92 | 20.88% | 79.48% | 13,385 |
| 2023 | 6.66 | 4.04 | 13.50% | 75.75% | 11,599 |
| 2024 | 5.62 | 3.79 | 8.20% | 72.82% | 10,134 |
| 2025 | 4.72 | 2.94 | 6.21% | 69.26% | 8,891 |
| **All** | **6.66** | **4.16** | **13.24%** | **75.99%** | **58,411** |

</details>

---

## 02 Operational drivers: what goes with a long wait?

![Power BI page 2: operational drivers](powerbi/02%20Operational%20drivers.png)

| ID | Question | Answer | What it means |
|:---:|---|---|---|
| Q10 | Do bigger loads wait longer? | **Overall yes, but mostly because of the port.** Loads over 250,000 tonnes wait 9.0 days, against 5.8 for medium and 5.4 for small. Inside Ponta da Madeira and Tubarão, size makes little difference. | Look at the port first, then the ship size. |
| Q11 | Do slower ports have longer queues? | **No clear link.** Ponta da Madeira loads the fastest and still has the longest wait. | Faster loading alone may not shorten the queue. |
| Q12 | What stops loading most? | **Rain or bad weather**, 91% of recorded stopped hours. The biggest ports only record rain, so other causes are under-counted. | Get every port to record every reason. |
| Q13 | How many hours were lost to recorded stoppages? | **5,958 hours** | About 248 days of lost loading time over five years. |
| Q14 | How does rain affect loading? | Rain stopped loading for about **5,450 hours**. At Ponta da Madeira, ships with recorded rain took 53 hours to load, against 40 without. | Plan loading around the rain. |
| Q15 | Are waits longer in the wet season? | **Yes.** 7.5 days against 5.9. At Ponta da Madeira it is 12.1 against 7.5. | Expect longer queues in the wet months. |
| Q16 | Which months are worst? | **April (10.2 days) and March (9.2 days).** August is the best at 4.4. | Prepare before March, not during it. |
| Q17 | Do busier months have longer waits? | **No.** August has the most arrivals (881) and the shortest wait. | Too many ships isn't the simple answer. |
| Q18 | How many ships are already waiting when a new one arrives? | **7 on average, and 15 at Ponta da Madeira** | Ships are sailing to a queue that already exists. |

```mermaid
%%{init: {"themeVariables": {"xyChart": {"plotColorPalette": "#008982"}}}}%%
xychart-beta
    title "Average wait by arrival month (days)"
    x-axis ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
    y-axis "Days" 0 --> 12
    bar [7.3, 7.9, 9.2, 10.2, 8.0, 6.0, 4.8, 4.4, 5.9, 6.3, 6.0, 5.1]
```

**Where an average visit goes (210 hours)**

```mermaid
flowchart LR
    A["Ship arrives"] --> B["Waiting<br>159.8 hours"]
    B --> C["Before loading<br>2.8 hours"]
    C --> D["Loading<br>43.7 hours"]
    D --> E["After loading<br>4.0 hours"]
    E --> F["Ship leaves"]

    classDef ends fill:#092b41,stroke:#94a3b8,color:#ffffff
    classDef wait fill:#991b1b,stroke:#f87171,color:#ffffff
    classDef work fill:#008982,stroke:#092b41,color:#ffffff
    class A,F ends
    class B wait
    class C,D,E work
```

<details>
<summary><b>See arrivals and waits for each month</b></summary>

| Month | Arrivals | Average wait (days) |
|---|---:|---:|
| January | 681 | 7.29 |
| February | 591 | 7.88 |
| March | 683 | 9.18 |
| **April** | **642** | **10.23** |
| May | 687 | 8.00 |
| June | 739 | 6.04 |
| July | 754 | 4.76 |
| **August** | **881** | **4.42** |
| September | 811 | 5.93 |
| October | 756 | 6.33 |
| November | 755 | 5.99 |
| December | 734 | 5.05 |

Ships that arrived in late 2020 are left out of this table.

</details>

<details>
<summary><b>See what stopped the loading</b></summary>

| Reason | Hours lost |
|---|---:|
| Rain or bad weather | 5,449.7 |
| Measuring the load | 154.6 |
| Other | 151.0 |
| Problem with the ship | 101.8 |
| Changing cargo hold | 35.0 |
| Waiting for trucks | 18.9 |
| Maintenance | 15.3 |
| Shift change | 14.2 |
| Equipment breakdown | 7.2 |
| Five smaller reasons | 10.2 |
| **Total** | **5,957.8** |

</details>

---

## 03 Port performance: where is the problem?

![Power BI page 3: port performance](powerbi/03%20Port%20performance.png)

| ID | Question | Answer | What it means |
|:---:|---|---|---|
| Q19 | Which ports have the longest average wait? | **Ponta da Madeira 9.5 days**, Ilha Guaíba 8.4, Tubarão 6.8, Itaguaí 5.5 | Start with the ports at the top. |
| Q20 | Which ports add the most waiting? | **Ponta da Madeira 51%**, Tubarão 19%, Itaguaí 13%, Ilha Guaíba 10% | Four ports make up 92% of the problem. |
| Q21 | Which ports load the fastest? | **Ponta da Madeira 6,101 tonnes an hour**, Porto do Açu 5,467, Tubarão 5,232 | The most productive port also has the worst queue. |
| Q22 | How busy are the berths? | **26% to 88%** of the five years. Itaguaí berth 102 is the busiest. Ponta da Madeira's five berths run from 47% to 80%. | Use the current berths better before building more. |
| Q23 | How long do berths sit empty between ships? | **18.5 hours on average**, and 13.1 at Ponta da Madeira. Gaps over 10 days are left out. | Shorter gaps would add capacity without construction. |
| Q24 | How often is the next ship already waiting when a berth is empty? | **90% of the time**, and 96% at Ponta da Madeira | Find out why the next ship can't berth straight away. |
| Q25 | Where are the extreme delays? | **Ponta da Madeira has 713 of the 1,162 waits of 14 days or more (61%).** 23% of its waits are that long. | This is where a fix would matter most. |

Port rankings only include ports with 100 or more berthings. Berth questions (Q22 to Q24) cover the four ports with the most waiting, and Q22 counts iron ore export ships only.

```mermaid
%%{init: {"themeVariables": {"pie1": "#092b41", "pie2": "#008982", "pie3": "#3f7f8c", "pie4": "#78350f", "pie5": "#64748b", "pieSectionTextColor": "#ffffff"}}}%%
pie showData
    title Share of all waiting by port (%)
    "Ponta da Madeira" : 50.5
    "Tubarão" : 18.6
    "Itaguaí" : 13.0
    "Ilha Guaíba" : 10.3
    "Other 14 ports" : 7.6
```

<details>
<summary><b>See the numbers for each main port</b></summary>

| Port | Berthings | Average wait (days) | Share of all waiting | Tonnes an hour | Waits of 14+ days |
|---|---:|---:|---:|---:|---:|
| Ponta da Madeira | 3,097 | 9.53 | 50.51% | 6,101 | 23.02% |
| Tubarão | 1,609 | 6.75 | 18.61% | 5,232 | 11.75% |
| Itaguaí | 1,378 | 5.51 | 13.00% | 4,016 | 7.04% |
| Ilha Guaíba | 714 | 8.40 | 10.27% | 3,156 | 19.61% |
| Porto Sudeste | 637 | 2.68 | 2.92% | 4,283 | 1.42% |
| Porto do Açu | 709 | 2.25 | 2.73% | 5,467 | 1.27% |
| Ponta Ubu | 472 | 1.74 | 1.41% | 3,780 | 0.42% |

</details>

<details>
<summary><b>See the numbers for each berth</b></summary>

| Port | Berth | Time in use | Average empty hours | Next ship already waiting |
|---|---|---:|---:|---:|
| Ponta da Madeira | TMPM - P4S | 79.5% | 12.0 | 96.7% |
| Ponta da Madeira | TMPM - P1 | 79.2% | 9.5 | 96.5% |
| Ponta da Madeira | TMPM - P4N | 76.6% | 13.2 | 96.6% |
| Ponta da Madeira | TMPM - P3S | 69.5% | 13.4 | 96.5% |
| Ponta da Madeira | TMPM - P3N | 46.5% | 18.6 | 92.8% |
| Tubarão | TTU - P2 | 72.9% | 12.7 | 93.0% |
| Tubarão | TTU - P1N | 55.0% | 24.5 | 84.6% |
| Tubarão | TTU - P1S | 26.4% | 49.7 | 66.9% |
| Itaguaí | 102 | 87.6% | 6.6 | 94.3% |
| Itaguaí | 401 | 69.0% | 24.8 | 84.3% |
| Ilha Guaíba | Berço Sul | 72.6% | 24.4 | 89.3% |
| Ilha Guaíba | Berço Norte | 53.0% | 51.4 | 77.0% |

</details>

---

## 04 Cost and solutions: what should be paid for?

![Power BI page 4: cost and solutions](powerbi/04%20Cost%20and%20solutions.png)

| ID | Question | Answer | What it means |
|:---:|---|---|---|
| Q26 | What did waiting cost in a year? | About **US$178m in 2025** (8,891 waiting days at an assumed US$20,000 a day) | Ponta da Madeira is about US$80m of it (45%). |
| Q27 | What if the daily fee changes? | **US$133m** at US$15,000 a day, **US$267m** at US$30,000 | Every extra US$1,000 a day adds about US$8.9m a year. |
| Q28 | Which fix saves the most waiting days? | **C, better arrival planning:** 954 to 1,637 days a year | That is 24% to 41% of the port's 2025 waiting. |
| Q29 | What could each fix save? | **C** US$19m to 33m, **A** US$13m to 27m, **B** US$5m to 9m, **D** US$3m to 6m | C comes out ahead in both the low and high estimate. |
| Q30 | Which fix should come first, and why? | **C, starting with a pilot at Ponta da Madeira.** It has the largest estimated saving and needs no new berth. | Test it on a small scale before paying for construction. |

### The four fixes compared

All four were tested on the same port and year: Ponta da Madeira, 2025.

| Fix | Would it help? | Days saved a year | Saving a year |
|---|---|:---:|:---:|
| **C. Better arrival planning** | **Yes, the most. Ships are sailing to a queue.** | **954 to 1,637** | **US$19m to 33m** |
| A. One more berth | Yes, but the current berths aren't full | 665 to 1,329 | US$13m to 27m |
| B. Faster loading | A little. This port already loads the fastest. | 229 to 458 | US$5m to 9m |
| D. Build up ore before the wet season | A little. The wet season gap was smaller in 2025. | 161 to 322 | US$3m to 6m |

```mermaid
%%{init: {"themeVariables": {"xyChart": {"plotColorPalette": "#008982"}}}}%%
xychart-beta
    title "Highest estimated saving by fix (US$ million a year)"
    x-axis ["C. Arrivals", "A. New berth", "B. Loading", "D. Stockpile"]
    y-axis "US$ million" 0 --> 35
    bar [32.7, 26.6, 9.2, 6.4]
```

The savings overlap, so they can't be added together.

<details>
<summary><b>See the cost at different daily fees</b></summary>

| Daily fee | Estimated cost in 2025 |
|---:|---:|
| US$5,000 | US$44.5m |
| US$10,000 | US$88.9m |
| US$15,000 | US$133.4m |
| **US$20,000** | **US$177.8m** |
| US$25,000 | US$222.3m |
| US$30,000 | US$266.7m |
| US$35,000 | US$311.2m |
| US$40,000 | US$355.6m |

Cost = waiting days (8,890.77) x daily fee. The Power BI report has a selector to change the fee.

</details>

---

## So why do the ships wait?

1. **They arrive behind a queue.** At Ponta da Madeira, 96% of ships arrive with five or more already waiting. Those ships wait 9.8 days, against 4.2 for the rest.
2. **Berths sit empty while ships wait.** The gap between ships there averages 13 hours, and the next ship is nearly always already there.
3. **The wet months make it worse.** March and April have the longest waits, even though fewer ships arrive.

The usual suspects don't explain it on their own. The busiest month has the shortest wait, and the fastest port has the longest wait.

## The decision

> **Should management build more, or use what it already has better?**

**Use what it has better first.**

```mermaid
flowchart LR
    A["Give each ship<br>a loading date early"] --> B["Ship slows down and<br>arrives closer to it"]
    B --> C["Pilot at<br>Ponta da Madeira"]
    C --> D{"Did the median<br>wait fall?"}
    D -->|Yes| E["Roll out to Tubarão,<br>Itaguaí and Ilha Guaíba"]
    D -->|No| F["Find out why berths sit empty,<br>then look at a new berth"]

    classDef step fill:#008982,stroke:#092b41,color:#ffffff
    classDef ask fill:#78350f,stroke:#fbbf24,color:#ffffff
    classDef done fill:#065f46,stroke:#34d399,color:#ffffff
    class A,B,C step
    class D ask
    class E,F done
```

**What could stop it:** contracts that reward ships for arriving first.

---

## The data

| | |
|---|---|
| Source | [ANTAQ](https://web3.antaq.gov.br/ea/sense/download.html#pt), Brazil's port and shipping regulator (public data) |
| Period | 2021 to 2025 |
| Size | 20 CSV files, 2.76 GB, 11.7 million cargo rows |
| Language | The source data is in Portuguese. I translated the table names, column names and stoppage reasons into English in SQL. |
| Used here | Ships loading iron ore for overseas: 8,777 berthings at 18 ports |

The files are too big for GitHub. I used the copy at [vinicius-souza/antaq](https://huggingface.co/datasets/vinicius-souza/antaq) on Hugging Face (CC-BY-4.0) and turned it into CSV files with Python.

## How it was built

```mermaid
flowchart LR
    A["Raw files<br>2.76 GB"] --> B["Raw tables<br>never changed"]
    B --> C["Clean tables<br>iron ore only"]
    C --> D["Ship table<br>one row per berthing"]
    D --> E["Star schema"]
    E --> F["Power BI<br>4 pages, 24 measures"]
```

| Phase | What happens |
|---|---|
| 1. Load | Load 20 files as text, check every row count, and translate the Portuguese table and column names into English |
| 2. Clean | Fix codes, dates, broken letters and impossible values |
| 3. Shape | Build one ship table and split each visit into waiting and loading time |
| 4. Explore | Compare ports, months, years, load sizes and stoppages |
| 5. Answer | Work out the cost and test the four fixes |
| 6. Prepare | Build the star schema, views, a port report procedure and the Power BI model |
| 7. Recommend | Findings, limits and the recommendation |

### Data model

```mermaid
erDiagram
    Dim_Port ||--o{ Fact_ShipVisit : has
    Dim_Berth ||--o{ Fact_ShipVisit : has
    Dim_Date ||--o{ Fact_ShipVisit : has
    Dim_Port ||--o{ Fact_Stoppage : has
    Dim_Date ||--o{ Fact_Stoppage : has
    Dim_Port ||--o{ Fact_SpotGap : has
    Dim_Berth ||--o{ Fact_SpotGap : has
    Dim_Date ||--o{ Fact_SpotGap : has
```

## Data problems I found and fixed

| Problem | What I did |
|---|---|
| Iron ore was stored under two codes. Using one would have missed 39% of the rows. | Combined both |
| 4 waits were over a year, one of them almost 20 years | Marked them and left them out of the averages |
| 3 export ships were entered twice under different IDs | Removed the copies |
| 28 ships berthed twice, so their wait was counted twice | Started the second wait when the ship left the first berth |
| Joining ships straight to cargo added 6,968 extra rows | Added up the cargo to one row per ship before joining |

---

## Assumptions and limits

- **The US$20,000 daily fee is my assumption.** The real contract fees aren't in the data. I charge it for every waiting day, so the true bill is probably lower.
- The savings are estimates from simple maths, not a full simulation. They leave out the cost of making each change.
- Only 21% of berthings have a stoppage recorded. No record doesn't mean nothing stopped.
- An empty berth isn't always wasted time. Tides, repairs or missing ore could explain it, and the data doesn't say.
- These patterns show what happens together. They don't prove the cause.
- Better arrival planning cuts waiting. It doesn't load more ore.

## Skills shown

- **SQL:** CTEs, window functions (`ROW_NUMBER`, `LAG`, running `MAX`), self joins, `CASE`, views, a stored procedure, bulk loading, data quality checks
- **Power BI:** star schema, DAX measures, `USERELATIONSHIP`, a what-if daily fee
- **Analysis:** median against average, comparing options with low and high estimates, stating assumptions

**Tools:** SQL Server 2019, SSMS, Power BI Desktop, Python

## Files

| File | What it is |
|---|---|
| `pit_to_port.sql` | The full SQL script, phase by phase |
| `PitToPort_Dashboard.pbix` | The Power BI report. Opens in Power BI Desktop with the data already loaded. |
| `powerbi/` | Pictures of the four report pages |

**To run the SQL:** download the data, save it as CSV files, change the folder path in Phase 1, then run the script one step at a time.

---

**Shabab Tahsin**, Business Data Analyst, Perth, Western Australia

[GitHub](https://github.com/shababtahsin) | [LinkedIn](https://linkedin.com/in/shah-tahsin)
