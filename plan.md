<div align="center">

# 🧭 Week 2 Plan: AI-Assisted Product Discovery

### *Use AI to understand our users, scope the MVP and position ServiGo in the market.*

![Deadline](https://img.shields.io/badge/Deadline-Thu_12_Nov_2026-red?style=for-the-badge)
![Duration](https://img.shields.io/badge/Duration-1_week-blue?style=for-the-badge)
![Deliverable](https://img.shields.io/badge/Deliverable-PDF_report-orange?style=for-the-badge)
![Targets](https://img.shields.io/badge/Users-Clients_%7C_Prestataires-3DDC84?style=for-the-badge)

[Goal](#-the-goal) •
[Deliverables](#-deliverables) •
[Roadmap](#%EF%B8%8F-roadmap) •
[Step by step](#-step-by-step-plan) •
[Tasks](#-task-board) •
[Skills](#-skills-required) •
[Prompts](#-prompt-kit) •
[Report](#-report-structure) •
[Done checklist](#-definition-of-done)

</div>

---

## 🎯 The goal

> Apply **AI-assisted techniques** to **analyze target users**, **prioritize application features**, **evaluate market positioning** and **support strategic product decisions**.

**Scope reminder:** ServiGo targets **two user types only: clients and prestataires (service providers)**. There are no administrator personas, features or analyses in this work.

> [!IMPORTANT]
> AI is a decision-support tool, not a substitute for critical thinking. Every AI output must be **checked, corrected and justified** by the team, and each correction must be recorded.

---

## 📦 Deliverables

```mermaid
mindmap
  root((Week 2<br/>PDF report))
    Personas
      AI-generated profiles
      Validated with evidence
      Record of corrections
    MVP scope
      Feature list
      Prioritization matrix
      Justified selection table
    SWOT
      Validated matrix
      Corrected assumptions
      2 strategic decisions
    Competitors
      3+ competitors
      Comparison table
      Competitive advantage
    AI usage appendix
      Tools used
      Prompts and outputs
      Corrections and decisions
```

| # | Activity | Expected output |
| :---: | --- | --- |
| 1 | 👥 Persona generation and validation | Validated persona profiles and a record of the corrections made |
| 2 | 🧩 Feature prioritization (MVP) | MVP prioritization matrix and a justified feature selection table |
| 3 | 📊 SWOT analysis | Validated SWOT matrix and two actionable strategic decisions |
| 4 | 🔎 Competitive market research | Competitor comparison table and a clearly defined competitive advantage |
| 5 | 🤖 Prompt engineering and evaluation | AI interaction log: prompts, outputs, corrections, final decisions |
| ★ | 📄 **Final report** | One structured PDF with all analyses, evidence, decisions and an AI usage appendix |

---

## 🗺️ Roadmap

### How the activities depend on each other

```mermaid
flowchart LR
    K([🚀 Kickoff<br/>roles and feature list]) --> P[👥 Personas]
    K --> C[🔎 Competitors]
    P --> M[🧩 MVP<br/>prioritization]
    C --> S[📊 SWOT]
    P --> S
    M --> D[🎯 Strategic<br/>decisions]
    S --> D
    C --> A[💎 Competitive<br/>advantage]
    D --> R[[📄 PDF report]]
    A --> R
    L[(🤖 AI log<br/>filled all week)] -.-> R

    classDef start fill:#02569B,color:#fff,stroke:#02569B
    classDef work fill:#E3F2FD,stroke:#1976D2,color:#0D47A1
    classDef out fill:#FFF3E0,stroke:#EF6C00,color:#E65100
    classDef log fill:#F3E5F5,stroke:#8E24AA,color:#4A148C
    class K start
    class P,C,M,S work
    class D,A,R out
    class L log
```

**Personas** and **competitor research** run in parallel first, because the MVP matrix needs the personas and the SWOT needs both.

### Timeline

```mermaid
gantt
    title Week 2 schedule (deadline Thu 12 Nov)
    dateFormat YYYY-MM-DD
    axisFormat %a %d

    section Setup
    Kickoff, roles, feature list        :done0, 2026-11-08, 1d
    AI log (kept up to date)            :active, log, 2026-11-08, 5d

    section Users
    Generate personas with AI           :p1, 2026-11-09, 1d
    Survey and interviews (evidence)    :p2, 2026-11-08, 2d
    Validate and correct personas       :p3, after p1, 1d

    section Market
    Find and verify competitors         :c1, 2026-11-09, 1d
    Comparison table and advantage      :c2, after c1, 1d

    section Strategy
    MVP prioritization matrix           :m1, 2026-11-10, 1d
    SWOT and strategic decisions        :s1, 2026-11-10, 2d

    section Report
    Write and assemble report           :r1, 2026-11-11, 1d
    Review, export PDF, submit          :crit, r2, 2026-11-12, 1d
```

---

## 🪜 Step by step plan

<details open>
<summary><b>Day 1 · Sun 8 Nov · Kickoff</b></summary>

<br>

1. Split the team into three pairs (see the [task board](#-task-board)).
2. Create a shared folder with: the report draft, the AI log sheet and an `evidence/` folder for screenshots and survey results.
3. Agree on the AI tools you'll use (for example Claude or ChatGPT) and note them in the log.
4. Write the **candidate feature list** together, starting from the week 1 presentation (see [draft list](#-draft-mvp-matrix)).
5. Launch a short **survey** (Google Forms): one version for clients, one for prestataires. Share it with family, friends and local workers.

</details>

<details>
<summary><b>Day 2 · Mon 9 Nov · Personas and competitors</b></summary>

<br>

**Pair A: personas**

1. Prompt the AI to generate **2 client personas and 2 prestataire personas** using the persona prompt from the [prompt kit](#-prompt-kit).
2. Run **3 to 5 short interviews** (about 10 minutes each) with real clients and workers (a plumber, an electrician, a mechanic, a neighbour who hired one).
3. Mark each AI statement as ✅ confirmed, ✏️ corrected or ❌ removed, based on the interviews and survey answers.

**Pair C: competitors**

1. Ask the AI to list apps that address the same need, both in Tunisia and abroad.
2. Check each one on its **official website and the Play Store or App Store**: does it exist, what does it do, what does it cost, which platforms does it support?
3. Keep **at least 3** relevant competitors, mixing direct and indirect ones. Save screenshots as evidence.

</details>

<details>
<summary><b>Day 3 · Tue 10 Nov · MVP and SWOT</b></summary>

<br>

**Pair A: finalize personas**: write the final profiles and the corrections table.

**Pair B: MVP prioritization**

1. Give the AI the validated personas and the feature list, and ask it to rate **user value** and **implementation effort** for each feature.
2. Rate the same features as a team, **without looking at the AI answer first**.
3. Compare both ratings, discuss any differences, then place each feature in a quadrant.
4. Fill the justified selection table: feature, value, effort, AI decision, team decision, justification.

**Pair C: SWOT**

1. Ask the AI for a SWOT of ServiGo, giving it the personas and the competitor table as context.
2. Check every factor: is it accurate? Is it **internal** (strength or weakness) or **external** (opportunity or threat)? Move misclassified items and justify each change.

</details>

<details>
<summary><b>Day 4 · Wed 11 Nov · Decisions and report</b></summary>

<br>

1. Derive **at least 2 strategic decisions** from the SWOT, stating which factors each one is based on (for example *Strengths + Opportunities*).
2. Write the **competitive advantage**: at least 2 differentiators supported by the comparison table.
3. Assemble the report using the [report structure](#-report-structure).
4. Clean up the AI log and move it to the appendix.

</details>

<details>
<summary><b>Day 5 · Thu 12 Nov · Review and submit</b></summary>

<br>

1. Each pair reviews a section it didn't write.
2. Go through the [definition of done](#-definition-of-done).
3. Export to PDF, check the layout, then **submit before the deadline**.

</details>

---

## ✅ Task board

| Pair | Members | Main work | Support work |
| :---: | --- | --- | --- |
| **A** | *to fill* | 👥 Personas, survey, interviews | Feeds the MVP and the SWOT |
| **B** | *to fill* | 🧩 Feature list, MVP matrix, selection table | Report layout and PDF export |
| **C** | *to fill* | 🔎 Competitors, 📊 SWOT, strategic decisions | Competitive advantage |
| **All** | Everyone | 🤖 AI log entries for their own work | Final review |

<details>
<summary><b>👥 Personas checklist</b></summary>

- [ ] Survey launched for clients and prestataires
- [ ] 3 to 5 interviews done and summarized
- [ ] AI generated 2 client and 2 prestataire personas
- [ ] Every persona has: identity, background, goals, needs, behaviors, motivations, frustrations, context of use, usage scenario, quote
- [ ] Each AI assumption marked as confirmed, corrected or removed
- [ ] Corrections table written, with the evidence for each change
- [ ] No stereotypes or attributes that don't explain a need

</details>

<details>
<summary><b>🧩 MVP checklist</b></summary>

- [ ] Candidate feature list agreed by the team
- [ ] AI rated value and effort for each feature
- [ ] Team rated value and effort on its own
- [ ] Differences between AI and team discussed and explained
- [ ] Quadrant matrix drawn
- [ ] Justified selection table completed
- [ ] Final MVP scope fits the remaining 5 weeks

</details>

<details>
<summary><b>📊 SWOT checklist</b></summary>

- [ ] AI SWOT generated with personas and competitors as context
- [ ] Each factor checked for accuracy
- [ ] Misclassified factors moved and justified
- [ ] Final validated SWOT matrix
- [ ] At least 2 strategic decisions, each linked to its SWOT factors

</details>

<details>
<summary><b>🔎 Competitors checklist</b></summary>

- [ ] At least 3 competitors, direct or indirect
- [ ] Each one verified on its official site or app store, with screenshots
- [ ] Table compares target users, core features, pricing, platforms, strengths, limitations
- [ ] Market gaps identified
- [ ] At least 2 differentiators and a clear competitive advantage

</details>

<details>
<summary><b>🤖 AI log checklist</b></summary>

- [ ] Tool and date recorded for every prompt
- [ ] Prompt refinements shown (first version vs improved version)
- [ ] Inaccuracies and unsupported claims listed
- [ ] Final team decision recorded for every entry

</details>

---

## 🧠 Skills required

| Skill | Used for | Who needs it most |
| --- | --- | :---: |
| 🗣️ **User research** (surveys, interviews) | Collecting evidence to validate personas | Pair A |
| 🧑‍🎨 **Persona design** | Turning research into useful profiles | Pair A |
| 🧩 **Product prioritization** (value vs effort) | Choosing the MVP scope | Pair B |
| ⏱️ **Effort estimation** for Flutter | Rating how hard each feature is to build | Pair B |
| 📊 **Strategic analysis** (SWOT) | Classifying factors and deriving decisions | Pair C |
| 🔎 **Market research and fact-checking** | Verifying competitors on stores and sites | Pair C |
| 🤖 **Prompt engineering** | Getting relevant, specific AI outputs | Everyone |
| 🧐 **Critical thinking** | Spotting wrong or unsupported AI claims | Everyone |
| ✍️ **Technical writing** | A clear, structured report | Pair B and reviewers |

---

## 🧩 Draft MVP matrix

A **starting hypothesis** for discussion, to be replaced by the validated matrix after the AI and team ratings.

```mermaid
quadrantChart
    title ServiGo candidate features (draft)
    x-axis Low effort --> High effort
    y-axis Low value --> High value
    quadrant-1 Evaluate carefully
    quadrant-2 Prioritize for MVP
    quadrant-3 Optional
    quadrant-4 Exclude from MVP
    Sign up as client or provider: [0.25, 0.85]
    Provider profile: [0.3, 0.9]
    Create a service request: [0.3, 0.92]
    Browse providers by category: [0.2, 0.8]
    Ratings and reviews: [0.35, 0.78]
    Report a problem: [0.2, 0.62]
    Photo portfolio: [0.4, 0.7]
    Location-based search: [0.62, 0.88]
    Provider verification: [0.7, 0.82]
    Offers and comparison: [0.6, 0.75]
    Push notifications: [0.55, 0.6]
    In-app chat: [0.78, 0.65]
    Video portfolio: [0.72, 0.4]
    Subscription payment: [0.85, 0.45]
    AR FR EN languages: [0.45, 0.55]
    Dark mode: [0.15, 0.2]
    In-app job payment: [0.92, 0.3]
```

| Feature | Value | Effort | Draft decision |
| --- | :---: | :---: | :---: |
| Sign up as client or provider | High | Low | ✅ Include |
| Provider profile | High | Low | ✅ Include |
| Create a service request | High | Low | ✅ Include |
| Browse providers by category | High | Low | ✅ Include |
| Ratings and reviews | High | Low | ✅ Include |
| Report a problem | Medium | Low | ✅ Include |
| Photo portfolio | Medium | Low | ✅ Include |
| Location-based search | High | High | ⚖️ Simplified version (city or distance filter) |
| Provider verification | High | High | ⚖️ Simplified version (ID upload and a "verified" badge) |
| Offers and comparison | High | Medium | ⚖️ Evaluate |
| Push notifications | Medium | Medium | 🤔 Consider |
| Arabic, French, English | Medium | Medium | 🤔 Consider |
| In-app chat | Medium | High | ⏳ Later |
| Video portfolio | Low | High | ⏳ Later |
| Subscription payment | Medium | High | ⏳ Later (show plans without real payment) |
| In-app job payment | Low | High | ❌ Exclude |
| Dark mode | Low | Low | 💤 Optional |

> [!NOTE]
> **Open question for the team:** with no administrator role, how is a provider "verified"? Options to discuss: automatic checks at sign-up, verification based on reviews, or a manual check by the project team that stays outside the app. Record the decision in the report.

---

## 🔎 Competitors to investigate

Candidates to check with AI and then **verify on official sites and app stores**. Keep the ones that turn out to be relevant.

| Candidate | Type | Why look at it |
| --- | :---: | --- |
| Facebook groups and Marketplace | Indirect | How many Tunisians find workers today |
| Tayara.tn (services listings) | Indirect | Local classifieds with service ads |
| Google Maps business listings | Indirect | Search by location with reviews |
| TaskRabbit | Direct | International reference for local services |
| Thumbtack | Direct | Request-and-quotes model, close to ours |
| Bark | Direct | Providers pay to answer client requests |

Compare each one on: **target users · core features · pricing model · platforms · strengths · limitations · availability in Tunisia**.

---

## 🤖 Prompt kit

Start from these prompts, then **refine them** and record both versions in the AI log.

<details>
<summary><b>1 · Persona generation</b></summary>

```text
You are a UX researcher. ServiGo is a mobile marketplace in Tunisia that connects
clients with local service providers (plumbers, electricians, mechanics...).
There are only two user types: clients and service providers. No administrators.

Generate 2 client personas and 2 service provider personas. For each, give:
name, age range, occupation, city, tech proficiency, preferred device, goals,
needs, behaviors, motivations, frustrations, context of use, a typical usage
scenario and a short quote.

Base them on the Tunisian context. Mark every statement that is an assumption
rather than a widely known fact.
```

</details>

<details>
<summary><b>2 · Feature prioritization</b></summary>

```text
Here are our validated personas: [paste personas]
Here is our candidate feature list: [paste list]

For each feature, rate user value (High/Medium/Low) and implementation effort
(High/Medium/Low) for a team of 6 students building a Flutter MVP in 5 weeks.
Place each feature in one quadrant: Prioritize for MVP, Evaluate carefully,
Optional, Exclude from MVP. Justify each rating in one sentence, citing the
persona it serves.
```

</details>

<details>
<summary><b>3 · SWOT analysis</b></summary>

```text
Context: [paste product summary, personas and competitor table]

Produce a SWOT analysis of ServiGo. Strengths and weaknesses must be internal
(the product or team). Opportunities and threats must be external (market,
competitors, regulation, technology). Give 4 items per category, then propose
2 strategic decisions and state which SWOT factors each one is based on.
```

</details>

<details>
<summary><b>4 · Competitive research</b></summary>

```text
List mobile apps or platforms that help people find local service providers,
both in Tunisia and internationally. For each, give: target users, core
features, pricing model, supported platforms, strengths, limitations and
whether it is available in Tunisia. Give the official website for each so we
can verify it. Say clearly when you are unsure.
```

</details>

<details>
<summary><b>📝 AI log template</b></summary>

| # | Date | Activity | Tool | Prompt (v1 → v2) | Key output | Issue found | Correction | Final decision |
| :---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 09/11 | Personas | *tool* | *short summary* | *summary* | *e.g. assumed all providers use iPhones* | *survey shows mostly Android* | *changed device to Android* |

</details>

### The AI workflow for every activity

```mermaid
flowchart LR
    A[✍️ Write prompt] --> B[🤖 AI output]
    B --> C{🧐 Check against<br/>evidence}
    C -- correct --> E[✅ Keep]
    C -- wrong or unsupported --> D[✏️ Correct or<br/>refine prompt]
    D --> A
    E --> F[📝 Log it]
    D --> F
    F --> G[🎯 Team decision]
```

---

## 📄 Report structure

```text
ServiGo · Week 2 Report: AI-Assisted Product Discovery
│
├── Cover page (team, course, date)
├── 1. Introduction (ServiGo summary, the two user types, method)
├── 2. Target users and personas
│     ├── Research evidence (survey and interview summary)
│     ├── Final personas: 2 clients, 2 prestataires
│     └── Corrections table (AI version → validated version + evidence)
├── 3. MVP feature prioritization
│     ├── Candidate features
│     ├── Prioritization matrix
│     └── Justified selection table (AI vs team)
├── 4. Competitive market research
│     ├── Comparison table (3+ competitors)
│     ├── Market gaps
│     └── Competitive advantage
├── 5. SWOT analysis
│     ├── Validated SWOT matrix
│     ├── Corrections to the AI version
│     └── Strategic decisions (2+)
├── 6. Conclusion and next steps (week 3: UI/UX design)
└── Appendix: AI usage log (tools, prompts, outputs, corrections, decisions)
```

---

## 🏁 Definition of done

- [ ] Every section in the report structure is complete
- [ ] Only clients and prestataires appear: no administrator personas or features
- [ ] Every AI output has a visible correction or validation step
- [ ] All competitor facts are verified and have a source
- [ ] At least 2 strategic decisions and at least 2 differentiators
- [ ] The MVP scope is realistic for the remaining 5 weeks
- [ ] The AI log is complete and in the appendix
- [ ] The PDF is exported, proofread and submitted before **Thu 12 Nov 2026**

<div align="center">

<br>

**Next week:** UI/UX design, with mockups and a prototype built from this MVP scope 🎨

</div>
