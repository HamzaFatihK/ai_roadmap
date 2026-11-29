# AI Roadmap — AI-Powered Goal Planning & Weekly Calendar Assistant

A cross-platform mobile application built with **Flutter**, **Dart**, and the **Google Gemini API** that bridges the gap between AI-generated learning plans and actual daily execution.

Instead of outputting a static wall of text, AI Roadmap turns user goals into progressive **week-by-week action plans**, stores them locally with **Isar**, and integrates them directly with a **weekly hourly calendar**, **recurring personal routines**, and **timezone-aware reminder notifications**.

---

## Key Features

- **Context-Aware Goal Intake:** Collects structured user context before prompting the LLM—goal definition, current knowledge level, motivation, available timeframe, and optional notes—to generate focused, actionable plans.
- **Weekly Progressive AI Roadmaps:** Uses the **Google Gemini API** (`google_generative_ai`) to break long-term goals into structured, week-by-week task sets.
- **Interactive Weekly Planner (`Takvim`):** An hourly weekly calendar view where users drag and assign generated roadmap tasks directly into open time slots.
- **Weekly Routine Management (`Programım`):** Lets users define recurring day-by-day commitments (Monday through Sunday) so goal tasks fit cleanly around existing schedules.
- **Offline-First Local Persistence:** Stores goals, weekly tasks, and recurring routines locally using **Isar** NoSQL database for fast, offline access.
- **Scheduled Notifications & Weekly Check-Ins:** Uses timezone-aware local notifications to remind users of scheduled tasks and notify them at the start of each week when a new batch of tasks is ready to be placed on the calendar.

---

## How It Works

1. **Set Your Routine:** Define recurring weekly commitments in the *Weekly Routine* (`Programım`) tab.
2. **Define a Goal:** Fill out the *Create New Goal* form (goal, current level, motivation, timeframe, and optional notes).
3. **Generate the Roadmap:** The app builds a contextual prompt and calls the Gemini API to generate a multi-week plan.
4. **Schedule Tasks:** Drag and assign the current week's AI-generated tasks onto specific days and hours in the *Weekly Planner* (`Takvim`).
5. **Stay on Track:** Receive timezone-aware notifications for upcoming tasks and weekly prompts to schedule newly unlocked tasks.

---

## Screenshots

| My Goals (`Hedefler`) | Create New Goal | Weekly Planner (`Takvim`) | Weekly Routine (`Programım`) |
| :---: | :---: | :---: | :---: |
| ![Goals](assets/goals.png) | ![Create Goal](assets/create_goal.png) | ![Weekly Planner](assets/weekly_planer.png) | ![Weekly Routine](assets/weekly_routine.png) |

*(Note: The current UI language is Turkish.)*

---

## Tech Stack

- **Framework & Language:** Flutter, Dart (`SDK ^3.9.2`)
- **Generative AI:** Google Gemini API (`google_generative_ai`)
- **Local Database & Code Generation:** Isar (`isar`, `isar_flutter_libs`, `isar_generator`, `build_runner`, `path_provider`)
- **Calendar & Date Formatting:** `table_calendar`, `intl`
- **Local Notifications:** `flutter_local_notifications`, `timezone`

---

## Getting Started

### Prerequisites
- Flutter SDK (with Dart `^3.9.2`)
- A valid **Google Gemini API key**

### Installation

```bash
git clone https://github.com/HamzaFatihK/ai_roadmap.git
cd ai_roadmap
flutter pub get
```

If Isar generated files (`*.g.dart`) are not included or you modify schemas, run code generation:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Configuration & Running

Pass your Gemini API key at runtime via `--dart-define` (never hardcode API keys in source files):

```bash
flutter run --dart-define=GEMINI_API_KEY=your_api_key_here
```

---

## Project Status & Planned Improvements

This repository is a working **mobile prototype** exploring practical LLM-to-calendar workflows. Planned engineering improvements include:

- **Strict JSON Schema Validation:** Enforcing structured output validation and automatic retry/fallback logic for LLM responses.
- **Conflict-Aware Auto-Scheduling:** Automatically recommending optimal open calendar slots based on saved weekly routines.
- **Adaptive Replanning:** Dynamically rebalancing upcoming weeks when tasks are missed or completed ahead of schedule.
- **Localization:** Adding full English UI support alongside Turkish.
