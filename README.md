# Pit to Port: Why Do Iron Ore Ships Wait?

**An end-to-end SQL Server and Power BI project on 5 years of real port data from Brazil.**

> **The answer:** ships keep sailing to a queue that is already long. The first fix to pay for is better arrival planning at one port, Ponta da Madeira, worth an estimated **$19m to $33m a year**.

## Live dashboard

[![Dashboard preview: five pages showing where, when and why iron ore ships wait, and what each fix could save](images/dashboard.gif)](https://shababtahsin.github.io/pit-to-port-iron-ore-queue/)

**[Open the live dashboard](https://shababtahsin.github.io/pit-to-port-iron-ore-queue/)** and try the year and port filters and the late fee slider. Nothing to install.

**Status:** SQL analysis, web dashboard and Power BI data model complete. Power BI report pages in progress.

---

## Goal

Iron ore ships can wait days or weeks to load, and waiting ships cost money. This project asks:

**Why do the ships wait, and which one fix should be paid for?**

| Option | Fix |
|---|---|
| A | Build one more loading spot |
| B | Load ships faster |
| C | Plan ship arrivals better |
| D | Build up ore before the wet season |

---

## Results

| Finding | Number |
|---|---|
| Average wait / middle ship's wait | 6.7 days / 4.2 days |
| Share of a ship's time in port spent waiting | 76% |
| Share of all waiting that happens at Ponta da Madeira | 51% |
| Ships already waiting when a new ship arrives there | 15 on average |
| Hours a loading spot there sits empty between ships | 13 on average |
| Estimated cost of waiting in 2025 | $178m |

**What the data showed**

- **The queue is concentrated.** 13% of parkings waited over 14 days, and they make up 43% of all the waiting.
- **Too many ships isn't the simple answer.** Ponta da Madeira's busiest month, August, has its shortest wait (6.0 days). March and April have fewer ships and the longest waits (15.5 days).
- **Slow loading isn't the simple answer.** The port that loads the fastest has the longest wait.
- **Loading spots sit empty while ships wait.** At Ponta da Madeira, the next ship was already there 96% of the time.
- **Things are improving.** The average wait fell 43% from 2021 to 2025.

### Comparing the four fixes

Tested on the same port and the same year (Ponta da Madeira, 2025), with an assumed late fee of $20,000 a day:

| Fix | Waiting days saved a year | Estimated saving a year |
|---|---|---|
| **C. Better arrival planning** | **954 to 1,637** | **$19m to $33m** |
| A. One more loading spot | 665 to 1,329 | $13m to $27m |
| B. Faster loading | 229 to 458 | $5m to $9m |
| D. Build up ore early | 161 to 322 | $3m to $6m |

### Recommendation

Give each ship a loading date early, so it can slow down and arrive closer to it. Start at Ponta da Madeira. Before paying for a new loading spot, find out why the current ones sit empty for 13 hours between ships.

---

## The data

| | |
|---|---|
| Source | [ANTAQ](https://web3.antaq.gov.br/ea/sense/download.html#pt), the Brazilian government's port and shipping regulator (public data) |
| Period | 2021 to 2025 |
| Size | 20 CSV files, 2.76 GB once unpacked, 11.7 million cargo rows |
| Used in the analysis | 8,749 iron ore export ship arrivals at 18 ports, 1.86 billion tonnes |

The files are too big for GitHub. I downloaded a compressed copy of ANTAQ's data from [vinicius-souza/antaq](https://huggingface.co/datasets/vinicius-souza/antaq) on Hugging Face (CC-BY-4.0) and used Python to turn it into CSV files.

---

## How it works

```mermaid
flowchart LR
    A[Raw files<br>2.76 GB] --> B[Raw tables<br>never changed]
    B --> C[Clean tables<br>iron ore only]
    C --> D[Ship table<br>one row per parking]
    D --> E[Final tables<br>star schema]
    E --> F[Power BI]
    E --> G[Web dashboard]
```

| Phase | What happens |
|---|---|
| 1. Load | Load 20 files as text and check every row count |
| 2. Clean | Fix codes, dates, broken letters and impossible values |
| 3. Shape | Build one ship table and split each visit into waiting and loading time |
| 4. Explore | Compare ports, months, years, ship sizes and stoppages |
| 5. Answer | Work out the cost and test the four fixes |
| 6. Power BI | Star schema, 24 measures, and a 14-point check against SQL |
| 7. Recommend | Findings, risks, limits and the recommendation |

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

---

## Data problems I found and fixed

| Problem | What I did |
|---|---|
| Iron ore was stored under two codes. Using one would have missed 39% of the rows. | Combined both |
| 4 waits were over a year, one of them almost 20 years | Marked them and left them out of the averages |
| 3 export ships were entered twice under different IDs | Removed the copies |
| 28 ships parked twice, so their wait was being counted twice | Started the second wait when the ship left the first spot |
| Joining ships straight to cargo added 6,968 extra rows | Added up the cargo to one row per ship before joining |
| The biggest ports only record rain stoppages | Reported it as a limit, and didn't call rain the main cause |

---

## Skills shown

- **SQL:** CTEs, window functions (`ROW_NUMBER`, `LAG`, running `MAX`), self joins, `CASE`, date maths, bulk loading, data quality checks
- **Power BI:** star schema, DAX measures, inactive relationships with `USERELATIONSHIP`, a what-if slider
- **Analysis:** median against average, comparing options with low and high estimates, writing down assumptions
- **Business:** turning a wide question into one clear recommendation

**Tools:** SQL Server 2019, SSMS, Power BI Desktop

---

## Assumptions and limits

- The late fee of **$20,000 a day is my assumption**. It isn't in the data.
- The savings are estimates from simple maths, not a full simulation. Fixes A and B could save more than shown.
- The data has no ore stock, tides or repair dates, so I can't prove why loading spots sat empty.
- Better arrival planning cuts the waiting. It doesn't load more ore.
- This is Brazilian data. The method could be used for Australian ports, but the numbers would be different.

---

## Files

| File | What it is |
|---|---|
| `sql/pit_to_port.sql` | The full SQL script, phase by phase |
| `index.html` | The live web dashboard, with the finished data inside |
| `images/dashboard.gif` | The preview at the top of this page |
| Power BI file | Coming when the report pages are finished |

**To run it:** download the data, save it as CSV files, change the folder path in Phase 1, then highlight and run the SQL script one step at a time. A safety lock at the top stops the whole file running by accident.

---

## Author

**Shabab Tahsin**, Business Data Analyst, Perth, Western Australia

[GitHub](https://github.com/shababtahsin) | [LinkedIn](https://linkedin.com/in/shah-tahsin)
