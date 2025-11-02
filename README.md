# TrackFlow

## Project Description

This project is a **recurring event tracker** that focuses on **how long it has been since** a user last performed an activity. It is not a streak habit app. The primary value is **one-tap logging** and **clear elapsed-time awareness**.

Users define custom events (e.g., “Took medication”, “Watered plants”, “Practiced piano”). Each event shows a **live-updating timer** indicating the time since its last occurrence. Each event also has a detailed view with full history, visual patterns, and CSV export.

---

## Core Functional Requirements

### 1. Event Types
Users can create and manage multiple event types.

**Event Type Fields:**
- Name (text)
- Icon (choice from predefined set)
- Color (used for identity and UI consistency)
- *Optional*: Target interval (e.g., repeat every 24h)

**Actions:**
- Create new event type
- Edit event type (name, icon, color, interval)
- Delete event type (with confirmation)

---

### 2. Logging Events
Users record when an event occurs.

**Requirements:**
- Logging is **one tap** from the home screen.
- Logged data includes:
  - Event type reference
  - Timestamp (default = now)
  - Optional note field

**Behavior:**
- Logging updates the **time-since-last** timer immediately.
- *Optional future enhancement:* Undo last log.

---

### 3. Home Screen (Overview)
Displays all event types in a list or grid.

**Each tile shows:**
- Event icon
- Event name
- **Live timer**: time since last logged occurrence (e.g., `3h 14m`)
- Sub-label: last logged date/time (e.g., “Last: Today 07:21”)

**Interactions:**
- **Tap tile → Log event immediately**
- **Tap details button → Open Event Detail Screen**

**Visual Behavior:**
- Tile color **fades** or changes intensity as more time passes since last occurrence.
- Avoid gamified streak visuals; focus on **recency clarity**.

---

### 4. Event Detail Screen

**Sections:**
1. **Status header**
   - Large display: time since last occurrence
   - If target interval exists: show **due / overdue** status

2. **Visualization**
   - Primary visualization: **interval durations over time**
     - Example: line or bar chart showing spacing between events
   - Secondary visualization: optional **vertical barcode timeline** (minimal streak interpretation)

3. **History List**
   - Reverse chronological list (newest first)
   - Show timestamp + note (if any)
   - Ability to delete individual entries

4. **Export**
   - Export history as **CSV**
   - Share via email or file share

---

## Data & Storage Requirements

- **Local-first storage** (no cloud required initially).
- Must handle:
  - Device restarts
  - Time zone changes
  - Daylight savings shifts
- Data schema:
  - `EventType`
  - `EventLog` (references EventType)

---

## Non-Functional Requirements

| Category       | Requirement                                                               |
|----------------|---------------------------------------------------------------------------|
| Usability      | Logging must be fast and effortless (one tap).                            |
| Performance    | Live timers update smoothly without excessive battery drain.              |
| Accessibility  | High contrast mode and adjustable text size supported.                    |
| Privacy        | No personal data uploaded by default; everything stored on device.        |
| Platform       | Mobile-first (iOS + Android). Optional Web/PWA later.                    |
| Reliability    | No data loss; logging should always succeed or show error when failing.   |

---

## Design Direction

- Aesthetic: **calm, minimal, data-forward**.
- Typography-first: elapsed time is the main visual element.
- Per-event color identity that **fades over time** (instead of pixel grids).
- No streak heatmap as core design (avoid copying habit apps directly).

---

## Future (Not Required Now)

- Notifications when target interval is exceeded
- Home/lockscreen widgets
- Cloud backup & multi-device sync
- Insights (average frequency, longest interval, etc.)

---

## Summary

This app is a **time-based activity tracker** with:
- Custom events
- One-tap logging
- Live elapsed timers
- Pattern visualization
- Exportable history

Focus is **clarity, speed, and meaningful representation of time**, not streaks or gamification.
