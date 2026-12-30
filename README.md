# Pit to Port: Why Do Iron Ore Ships Wait?

**An end-to-end SQL Server and Power BI project on 5 years of real port data from Brazil.**

> **The answer:** ships keep sailing to a queue that is already long. The first fix to pay for is better arrival planning at one port, Ponta da Madeira, worth an estimated **$19m to $33m a year**.

## 🎯 Business Questions

### The central business question

> Why do iron ore export ships experience prolonged waiting times at Brazilian ports, how much could these delays cost, and which operational improvement should management prioritise?

This project investigates five years of maritime operations data (2021–2025) across 18 Brazilian ports, examining operational efficiency, vessel congestion, loading performance, seasonal disruptions and potential financial exposure.

The analysis is structured around **30 business questions, four analytical areas and four proposed operational improvements.**

---

## 🧭 Analytical Framework

```mermaid
flowchart TD
    A["Why Do Iron Ore Ships Wait?"]

    A --> B["01 · Executive Overview"]
    A --> C["02 · Operational Drivers"]
    A --> D["03 · Port Performance"]

    B --> E["Waiting Times and Cargo Volumes"]
    C --> F["Weather, Loading and Congestion"]
    D --> G["Berth Availability and Efficiency"]

    E --> H["04 · Financial Impact"]
    F --> H
    G --> H

    H --> I["Operational Scenario Analysis"]

    I --> J["A · Additional Berth"]
    I --> K["B · Faster Loading"]
    I --> L["C · Arrival Planning"]
    I --> M["D · Early Stockpiling"]

    J --> N["Investment Recommendation"]
    K --> N
    L --> N
    M --> N

    classDef primary fill:#0f172a,stroke:#38bdf8,color:#ffffff,stroke-width:2px
    classDef analytical fill:#164e63,stroke:#22d3ee,color:#ffffff
    classDef evidence fill:#1e3a5f,stroke:#60a5fa,color:#ffffff
    classDef financial fill:#78350f,stroke:#fbbf24,color:#ffffff,stroke-width:2px
    classDef solution fill:#312e81,stroke:#a5b4fc,color:#ffffff
    classDef recommendation fill:#065f46,stroke:#34d399,color:#ffffff,stroke-width:3px

    class A primary
    class B,C,D analytical
    class E,F,G evidence
    class H,I financial
    class J,K,L,M solution
    class N recommendation
```

---

## 01 · Executive Overview

**Business objective:** Establish the scale of maritime congestion and assess how operational performance has changed over time.

| ID | Business Question |
|:---:|---|
| Q01 | How many vessel arrivals were recorded between 2021 and 2025? |
| Q02 | How many berthing events occurred during the reporting period? |
| Q03 | How many tonnes of iron ore were exported? |
| Q04 | What is the average vessel waiting time? |
| Q05 | What is the median vessel waiting time? |
| Q06 | How many cumulative vessel-days were spent waiting? |
| Q07 | What percentage of berthing events involved waiting times of 14 days or more? |
| Q08 | What proportion of total port time was spent waiting? |
| Q09 | Have vessel waiting times improved or deteriorated over the five-year period? |

**Key performance indicators**

- Vessel arrivals
- Berthing events
- Total cargo tonnage
- Average waiting days
- Median waiting days
- Cumulative waiting days
- Severe delay percentage
- Waiting time as a percentage of total port time

---

## 02 · Operational Drivers

**Business objective:** Investigate the operational, environmental and seasonal factors associated with prolonged waiting times.

| ID | Business Question |
|:---:|---|
| Q10 | Do vessels carrying larger cargo loads experience longer waiting times? |
| Q11 | Is slower loading performance associated with longer vessel queues? |
| Q12 | What are the primary recorded causes of loading interruptions? |
| Q13 | How many operational hours are lost to recorded stoppages? |
| Q14 | How is rainfall associated with loading interruptions and operational performance? |
| Q15 | Are vessel waiting times longer during the wet season? |
| Q16 | Which months experience the longest waiting times? |
| Q17 | Do periods of higher vessel traffic experience longer delays? |
| Q18 | How many vessels are already waiting when another vessel arrives? |

### Vessel turnaround analysis

The operational lifecycle is separated into individual stages to identify where vessels spend their time.

```mermaid
flowchart LR
    A["Vessel Arrival"] --> B["Waiting for Berth"]
    B --> C["Pre-loading"]
    C --> D["Cargo Loading"]
    D --> E["Post-loading"]
    E --> F["Departure"]

    classDef event fill:#0f172a,stroke:#94a3b8,color:#ffffff
    classDef waiting fill:#991b1b,stroke:#f87171,color:#ffffff,stroke-width:3px
    classDef preparation fill:#92400e,stroke:#fbbf24,color:#ffffff
    classDef loading fill:#065f46,stroke:#34d399,color:#ffffff

    class A,F event
    class B waiting
    class C,E preparation
    class D loading
```

**Key performance indicators**

- Average waiting hours
- Average pre-loading hours
- Average loading hours
- Average post-loading hours
- Tonnes loaded per hour
- Recorded stoppage hours
- Rain-related interruption hours
- Average vessels ahead on arrival

---

## 03 · Port and Berth Performance

**Business objective:** Identify where delays are concentrated and assess whether existing loading infrastructure could be used more efficiently.

| ID | Business Question |
|:---:|---|
| Q19 | Which ports experience the longest average vessel waiting times? |
| Q20 | Which ports contribute most to cumulative waiting time? |
| Q21 | Which ports achieve the highest loading productivity? |
| Q22 | How heavily utilised are individual berths? |
| Q23 | How long do berths remain unoccupied between consecutive vessels? |
| Q24 | How frequently are berths unoccupied while the next vessel is already waiting? |
| Q25 | Which ports experience the greatest concentration of extreme delays? |

### Berth availability investigation

```mermaid
flowchart TD
    A["Vessel Waiting"] --> B{"Is the berth occupied?"}

    B -->|Yes| C["Investigate Capacity"]
    B -->|No| D["Investigate Availability"]

    C --> E["Loading Productivity"]
    C --> F["Vessel Congestion"]

    D --> G["Scheduling Constraints"]
    D --> H["Operational Restrictions"]

    E --> I["Assess Improvement Opportunities"]
    F --> I
    G --> I
    H --> I

    classDef primary fill:#0f172a,stroke:#38bdf8,color:#ffffff,stroke-width:2px
    classDef decision fill:#78350f,stroke:#fbbf24,color:#ffffff
    classDef capacity fill:#1e3a8a,stroke:#60a5fa,color:#ffffff
    classDef availability fill:#581c87,stroke:#c084fc,color:#ffffff
    classDef result fill:#065f46,stroke:#34d399,color:#ffffff,stroke-width:2px

    class A primary
    class B decision
    class C,E,F capacity
    class D,G,H availability
    class I result
```

An unoccupied berth does not automatically indicate avoidable inefficiency. Tidal restrictions, maintenance requirements, cargo availability and vessel compatibility may influence berth accessibility.

**Key performance indicators**

- Average waiting time by port
- Percentage contribution to total waiting time
- Loading productivity by port
- Berth utilisation
- Average empty berth hours
- Percentage of berth gaps where the next vessel was already waiting
- Severe delays by port and reporting period

---

## 04 · Financial Impact and Operational Solutions

**Business objective:** Estimate the financial exposure associated with vessel delays and evaluate alternative operational improvements.

| ID | Business Question |
|:---:|---|
| Q26 | What is the estimated annual financial exposure associated with vessel waiting times? |
| Q27 | How does estimated financial exposure change under different daily fee assumptions? |
| Q28 | Which operational improvement could deliver the greatest reduction in waiting days? |
| Q29 | What potential financial savings could each improvement generate? |
| Q30 | Which operational improvement should management prioritise and why? |

### Financial calculation methodology

Estimated waiting cost is calculated using cumulative vessel waiting days and an assumed daily fee.

$$
\text{Estimated Waiting Cost}
=
\text{Total Waiting Days}
\times
\text{Daily Fee}
$$

Potential financial savings are calculated using estimated reductions in waiting days.

$$
\text{Estimated Savings}
=
\text{Waiting Days Saved}
\times
\text{Daily Fee}
$$

### Financial sensitivity analysis

| Scenario | Assumed Daily Fee |
|---|---:|
| Conservative | US$15,000 |
| Base case | US$20,000 |
| High exposure | US$30,000 |

An interactive Power BI what-if parameter allows users to explore alternative daily fee assumptions.

> [!IMPORTANT]
> Actual contractual demurrage rates are unavailable. Financial calculations represent illustrative exposure under stated assumptions. Contractual allowances, implementation costs and other commercial conditions may materially affect realised financial outcomes.

---

## 💡 Operational Improvement Scenarios

Four alternative interventions are evaluated to support management decision-making.

| Option | Proposed Intervention | Strategic Question |
|:---:|---|---|
| **A** | Additional berth capacity | Could additional infrastructure reduce vessel congestion? |
| **B** | Faster cargo loading | Could improved loading productivity reduce queue lengths? |
| **C** | Improved vessel arrival planning | Could coordinated arrival schedules reduce unnecessary waiting? |
| **D** | Early iron ore stockpiling | Could advance preparation reduce seasonal operational disruptions? |

### Decision framework

```mermaid
flowchart TD
    A["Reduce Vessel Waiting Time"]

    A --> B["Infrastructure"]
    A --> C["Productivity"]
    A --> D["Scheduling"]
    A --> E["Supply Preparation"]

    B --> F["Additional Berth"]
    C --> G["Faster Loading"]
    D --> H["Planned Arrivals"]
    E --> I["Early Stockpiling"]

    F --> J["Estimated Waiting Days Saved"]
    G --> J
    H --> J
    I --> J

    J --> K["Potential Financial Savings"]
    K --> L["Feasibility and Implementation Risk"]
    L --> M["Management Recommendation"]

    classDef primary fill:#0f172a,stroke:#38bdf8,color:#ffffff,stroke-width:2px
    classDef strategy fill:#164e63,stroke:#22d3ee,color:#ffffff
    classDef option fill:#312e81,stroke:#a5b4fc,color:#ffffff
    classDef impact fill:#78350f,stroke:#fbbf24,color:#ffffff
    classDef final fill:#065f46,stroke:#34d399,color:#ffffff,stroke-width:3px

    class A primary
    class B,C,D,E strategy
    class F,G,H,I option
    class J,K,L impact
    class M final
```

The four scenarios are assessed individually using a common operational baseline at Ponta da Madeira in 2025. Their estimated benefits may overlap and should not be added together.

---

## 🔍 Analytical Methodology

| Analytical Approach | Business Question | Application |
|---|---|---|
| **Descriptive Analytics** | What happened? | Historical vessel movements, cargo volumes and waiting times |
| **Diagnostic Analytics** | What factors may explain the delays? | Congestion, weather, loading productivity and berth availability |
| **Scenario Analysis** | What could happen under alternative assumptions? | Estimated reductions in waiting days and financial exposure |
| **Prescriptive Analytics** | What should management prioritise? | Evaluation and recommendation of operational improvements |

---

## ⚠️ Analytical Limitations

- Recorded stoppage coverage varies across ports and reporting periods.
- Missing interruption records cannot automatically be interpreted as zero interruptions.
- Berth gap analysis is restricted to four selected ports.
- Unoccupied berth time may reflect legitimate operational constraints.
- Actual contractual demurrage rates are unavailable.
- Operational improvement scenarios rely on stated assumptions.
- Estimated savings exclude implementation and capital expenditure.
- Historical associations do not independently establish causation.

---

## 🏁 Final Management Decision

The analysis ultimately supports one strategic investment decision:

> **Should management invest in additional port infrastructure, or can existing infrastructure deliver better operational outcomes through improved scheduling, loading productivity and supply coordination?**

The objective is to provide an evidence-based foundation for reducing vessel waiting times, improving operational efficiency and prioritising future investment.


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
