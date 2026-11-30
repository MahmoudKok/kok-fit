# Kok Fit — Product Scope

**Version:** 1.0  
**Status:** Approved Core Scope  
**Product Family:** Kok Studio  
**Visual Identity:** Organic Luxury  
**Release:** V1 — Core Experience

## 1. Product Overview

Kok Fit is a premium, local-first personal health, nutrition, fitness, and weight management application.

It helps users record their daily meals, physical activities, and body weight, maintain a permanent personal health journal, and understand their progress through meaningful visual analytics.

The application prioritizes exceptional UI/UX, effortless daily interactions, privacy, flexibility, and long-term usability.

Kok Fit must be a complete and useful product without requiring artificial intelligence, internet connectivity, or external services.

## 2. Problem Statement

Users attempting to manage their weight often struggle with:

- Understanding whether their dietary changes are producing meaningful results.
- Distinguishing temporary weight fluctuations from long-term progress.
- Maintaining a consistent history of meals and physical activities.
- Understanding the relationship between nutrition, activity, and weight.
- Using tracking applications that feel tedious, repetitive, or unnecessarily complicated.

Kok Fit addresses these problems through fast logging, permanent records, interactive experiences, and clear visual insights.

## 3. Product Vision

Make personal health and weight management an effortless, enjoyable, and sustainable daily habit.

**Core philosophy:** Your weight, your pace.

## 4. Product Pillars

### Effortless Tracking
Recording daily health information must require minimal effort.

### Meaningful Progress
Present understandable trends rather than isolated numbers.

### Permanent Personal History
Maintain reliable, searchable, long-term health records.

### Exceptional Experience
Every interaction must feel polished, intuitive, responsive, and visually rewarding.

### Privacy & Independence
The core product must function entirely offline, without accounts or external dependencies.

## 5. V1 Functional Scope

### 5.1 — Onboarding & Personal Profile

Collect and manage:

- Name.
- Optional profile picture.
- Date of birth.
- Height.
- Initial body weight.
- Current body weight, derived from the latest measurement.
- Target body weight.
- Daily activity level.
- Optional biological sex for nutritional calculations.
- Preferred measurement units.
- Preferred currency.
- Journey start date.

The onboarding experience must be visual, progressive, and interactive rather than a long traditional form.

### 5.2 — Goals Management

Support the following goal types:

- Weight loss.
- Weight maintenance.
- Weight gain.

Support:

- Target weight.
- Daily calorie target.
- Optional target date.
- Estimated BMR and TDEE when sufficient profile information is available.
- Manually configurable calorie targets.
- Goal progress visualization.
- Historical goal changes.

Changing a goal must not invalidate historical records or statistics.

### 5.3 — Meal Tracking

| Field | Requirement |
|---|---|
| Name | Required |
| Estimated calories | Optional |
| Meal type | Required |
| Date and time | Required |
| Price | Optional |
| Notes | Optional |
| Quantity and unit | Optional |
| Protein | Optional |
| Carbohydrates | Optional |
| Fat | Optional |

Meal categories: Breakfast, Lunch, Dinner, Snack, Drink, and custom categories.

Supported operations:

- Create, edit, and delete meals.
- Add meals to previous dates.
- Duplicate previously recorded meals.
- Save frequently consumed meals as favorites.
- View meal history.
- Filter meals by category and date.

Experience requirements:

- Visual meal category selector.
- Interactive calorie dial.
- Quick calorie adjustment controls.
- Direct numerical input.
- Optional information revealed progressively.
- Current date and time selected automatically.

Unknown calories must remain unknown, not be silently recorded as zero.

### 5.4 — Physical Activity Tracking

| Field | Requirement |
|---|---|
| Activity name | Required |
| Activity type | Required |
| Duration | Required |
| Date and time | Required |
| Estimated calories burned | Optional |
| Distance | Optional |
| Intensity | Optional |
| Notes | Optional |

Activity categories: Walking, Running, Cycling, Strength training, Swimming, Cardio, Sports, and custom activities.

Supported operations:

- Create, edit, and delete activities.
- Record previous activities.
- Duplicate frequently performed activities.
- View activity history.

Experience requirements:

- Visual activity picker.
- Interactive duration dial.
- Quick duration presets.
- Direct numerical input.
- Activity-specific iconography.

Estimated activity calories must remain separate from food intake. The system must avoid double-counting activity expenditure or automatically increasing the calorie target.

### 5.5 — Weight Tracking

Weight record:

- Body weight.
- Date and time.
- Optional notes.

Supported operations:

- Record body weight.
- Edit and delete measurements.
- Record historical measurements.
- Support multiple measurements on the same day.
- View complete measurement history.

Weight intelligence:

- Latest recorded weight.
- Initial weight.
- Total weight change.
- Weekly and monthly averages.
- Smoothed weight trend.
- Rate of weight change.
- Distance from target weight.
- Goal progress.

Weight calculations must be deterministic, local, and independent of artificial intelligence.

The application must distinguish actual measurements from calculated trends and must not equate short-term weight fluctuations with changes in body fat.

Experience requirements:

- Interactive weight ruler.
- Horizontal sliding interaction.
- Haptic feedback.
- Quick increment and decrement controls.
- Direct weight entry.
- Comparison with the previous measurement.

### 5.6 — Unified Health Journal

Provide a unified chronological timeline containing meals, physical activities, and weight measurements.

Support:

- Daily summaries.
- Calendar navigation.
- Historical browsing.
- Search.
- Filtering by record type.
- Editing and deleting records.
- Adding records directly from the selected date.

The journal must be designed as a personal health timeline, not a traditional database table.

### 5.7 — Today Dashboard

The dashboard provides an immediate understanding of the user's current day.

Dashboard content:

- Current date and personal greeting.
- Daily calorie target.
- Recorded calorie consumption.
- Remaining calorie budget.
- Daily meal count.
- Recorded activity duration.
- Estimated activity calories.
- Latest body weight.
- Weight trend preview.
- Goal progress.
- Recent health records.
- Quick logging actions.

The daily calorie visualization must be the primary visual element, followed by relevant weight and activity summaries.

### 5.8 — Statistics & Analytics

Supported periods: Daily, weekly, monthly, and custom date range.

Nutrition analytics:

- Total recorded calories.
- Average daily recorded calories.
- Meal count.
- Meal category distribution.
- Calorie target comparison.

Activity analytics:

- Total activity duration.
- Estimated calories burned.
- Activity frequency.
- Activity category distribution.

Weight analytics:

- Actual weight measurements.
- Smoothed weight trend.
- Average weight.
- Weight change.
- Goal progress.
- Period comparisons.

Food expenses:

- Total recorded food expenses.
- Average recorded daily expenses.
- Expenses by period.
- Expenses by meal category.

Data completeness:

- Days with recorded information.
- Missing or incomplete records.
- Daily logging coverage.

Missing information must not be interpreted as zero consumption, zero expenditure, or zero activity. The application must communicate the limitations of incomplete or estimated data.

### 5.9 — Reminders & Notifications

Provide configurable local notifications for weight measurements, meal logging, physical activity, daily journal review, and weekly progress review.

Users must be able to configure enable/disable status, reminder time, selected weekdays, and reminder frequency.

Notifications must work without a backend or cloud messaging service. Reminders must be supportive, non-judgmental, and optional.

### 5.10 — Data Management

- Persistent local database.
- Complete data backup.
- Data restoration.
- CSV export.
- JSON export.
- Database migrations.
- Data validation.
- Safe record deletion.
- Long-term historical integrity.

The application must not send personal health information to external services by default.

## 6. Information Architecture

### Main Navigation

Four primary destinations and one global action:

1. Today.
2. Journal.
3. Global Add.
4. Progress.
5. Profile.

### Additional Screens

- Onboarding.
- Add/Edit Meal.
- Add/Edit Activity.
- Add/Edit Weight.
- Goals Management.
- Reminders.
- Settings.
- Backup & Restore.
- Design System Gallery (development only).

## 7. Quick Logging Experience

Meal, activity, and weight logging are the application's most frequently used actions. They must never be unnecessarily hidden behind navigation.

### Direct Quick Actions

Display three accessible actions on the Today and Journal screens: Add Meal, Add Activity, Log Weight. Each opens its corresponding input experience directly.

### Global Add

The central navigation action opens a compact quick-action menu without navigating to a dedicated selection page.

### Contextual Actions

- Calorie card → Add Meal.
- Activity card → Add Activity.
- Weight card → Log Weight.
- Journal → Add a record for the selected date.

### Logging Navigation

Allow quick switching between meal, activity, and weight input experiences. Preserve the previous navigation context when closing or completing an input flow.

| Action | Target |
|---|---|
| Open meal input from Today | 1 tap |
| Open activity input from Today | 1 tap |
| Open weight input from Today | 1 tap |
| Open any input from another main screen | Maximum 2 taps |
| Switch logging type | 1 tap |
| Repeat a saved record | 1–2 taps to review |

## 8. UX & Design Philosophy

Kok Fit must not resemble a generic CRUD application. Its interfaces must transform routine data entry into an enjoyable, visual, and interactive experience.

- Visual over textual.
- Interaction over typing.
- Progressive disclosure.
- Clear information hierarchy.
- Fast daily usage.
- Meaningful motion.
- Comfortable visual density.
- Consistent visual language.
- Accessible alternative input methods.
- Positive reinforcement without guilt.
- Full Arabic and English support.
- Proper RTL and LTR layouts.

The application must never encourage extreme calorie restriction, compulsive tracking, or rapid weight loss.

## 9. Visual Identity

**Organic Luxury with playful, purposeful interactions.** Premium, modern, calm, confident, and visually engaging.

| Token | HEX |
|---|---|
| Deep Forest | #172B25 |
| Botanical Sage | #729583 |
| Soft Pistachio | #C4D4AD |
| Warm Ivory | #F4F1E8 |
| Champagne Sand | #D4B58C |
| Midnight Forest | #101C18 |

Champagne Sand is primarily reserved for goals and meaningful milestones.

Use the approved Kok Fit K-mark with the descending weight-trend stroke and champagne goal dot. Use the original exported brand assets without recreating or modifying the mark.

Proposed application typography:

- Arabic: Readex Pro.
- English: Manrope.
- Numerical display: Space Grotesk.

Preserve the approved wordmark artwork separately. Application typography requires final reconciliation with the exported brand guide.

Iconography: Hugeicons — Rounded Stroke visual style.

Themes: Light mode, dark mode, system preference. Both themes must be intentionally designed and accessibility-checked.

## 10. Specialized Interactive Components

- Calorie Gauge.
- Interactive Calorie Dial.
- Weight Ruler.
- Activity Picker.
- Meal Type Selector.
- Duration Dial.
- Quick Amount Chips.
- Quick Logging Actions.
- Expandable Optional Fields.
- Animated Numerical Displays.
- Interactive Weight Charts.
- Activity Charts.
- Calendar Strip.
- Calendar Heatmap.
- Health Timeline.
- Goal Journey.
- Progress Cards.
- Meal Template Cards.
- Reminder Cards.
- Empty, Loading, Error, and Success States.
- Floating Navigation Bar.
- Quick Add Sheet.

Every interactive numerical component must provide a direct input alternative.

## 11. Motion & Interaction

- Smooth screen transitions.
- Animated numerical changes.
- Responsive gesture-based controls.
- Subtle haptic feedback.
- Animated charts and progress indicators.
- Natural bottom-sheet transitions.
- Meaningful save confirmations.
- Reduced-motion accessibility support.

Animations must improve clarity and responsiveness rather than delay frequent actions.

## 12. Non-Functional Requirements

- **Offline First:** All V1 functionality must operate without internet connectivity.
- **Performance:** The application must remain responsive with years of historical records.
- **Extensibility:** The architecture must support additional health record types and future input methods without major restructuring.
- **Historical Integrity:** Stored records must remain historically accurate when preferences, goals, or templates change.
- **Maintainability:** Business logic, data persistence, calculations, and presentation must remain appropriately separated.
- **Accessibility:** Support readable typography, sufficient contrast, accessible controls, screen readers, and direct input alternatives.
- **Privacy:** Personal health records must remain local unless the user explicitly exports or shares them.

## 13. Explicitly Out of Scope — V1

- Artificial intelligence integration.
- AI calorie estimation.
- Voice-based meal logging.
- Food image recognition.
- AI health assistant.
- External food databases.
- Barcode scanning.
- Health Connect integration.
- Apple Health integration.
- Smart scale integration.
- Wearable synchronization.
- Cloud synchronization.
- User accounts.
- Social features.
- Automated meal planning.
- Water tracking.
- Body measurements.
- Progress photos.
- Advanced workout planning.

These features may be evaluated for future releases.

## 14. Future-Proofing Principles

The V1 data model must not depend on how information is entered. Future records may originate from manual input, saved templates, voice, artificial intelligence, images, and external integrations.

All future input methods should use the same domain validation and persistence workflows. Do not implement unused future infrastructure prematurely.

## 15. Success Criteria

V1 is considered successful when:

- The application is genuinely useful without AI.
- All three core record types are easy to access and manage.
- Daily logging feels fast, comfortable, and visually enjoyable.
- Historical information is preserved and easily accessible.
- Weight trends are understandable and mathematically reliable.
- Statistics are consistent with recorded information.
- Incomplete information is represented accurately.
- The application works completely offline.
- Arabic and English experiences are equally polished.
- The user can confidently rely on Kok Fit as their primary personal health journal.

## 16. Definition of V1

Kok Fit V1 is a complete, visually exceptional, offline-first personal health tracker focused on nutrition, physical activity, weight management, meaningful analytics, and effortless daily logging.

Artificial intelligence will enhance this foundation in future releases, not replace it.
