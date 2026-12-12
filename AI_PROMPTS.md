# AI prompt log

Prompts are recorded in the order they were sent for this project. Runtime
wrappers, IDE selection metadata, and system/developer instructions are omitted.

## Prompt 1

```text
Scope: This single file has the whole brief and the wireframe images. The starter data is in the Mock data section at the
end. Finishing the core well beats starting everything. Use AI tools as much as you like. You must be able to know about
every file and every design choice you submit.
Goal
A small notice board on a single screen. Students see notices, unread ones stand out, and tapping a notice opens it in
place and marks it read straight away. A failed save must roll back kindly.
Design direction
Mood: Calm, clear and scannable. Unread items are obvious at a glance and read items fade back.
Suggested palette: #0891B2 #E6F6FA #0F2530 #E5484D
Screens

1. Notices
2. Notice opened (in place)
3. Save failed (rollback)

States (every list or fetch screen needs these)

1. Loading State
Display skeleton placeholders.
Keep the Mock API call enabled with a 5-second delay.
Verify that skeleton loading remains visible during those 5 seconds.
2. Empty State
Comment out the Mock API response to trigger the empty state.
Verify that the empty-state UI appears correctly.
3. Error State
Display error message with a Retry action.
Turn off the internet connection to see this state.
Verify that the error state appears and Retry works after reconnecting.
Expected Result: All three states (Loading, Empty, and Error) should be properly implemented and visually verified.
UI/UX requirements for this project
Unread is obvious without colour alone
Tapping a notice opens it in place (the card expands to show the full text) and marks it read instantly. The unread badge
counts down at once.
A failed save rolls back kindly: the item becomes unread again and a snackbar offers Retry. No raw error.
Pull to refresh and skeletons. The Unread filter shows a friendly empty view ("You're all caught up").

Must have
Fetch notices through a repository from a mock API (the local JSON file, answered after 5sec delay). A Dio mock adapter is
a good way to do it, a plain fake class is fine too.
List with All / Unread filter chips and an unread count badge. Pull to refresh.
Optimistic mark-as-read (on open) and Mark all read, both with rollback if the mock save fails. Protect against double taps.
Tapping a notice expands it in place to show the full text. There is no separate detail screen. Read state survives an app
restart (local storage).
Bonus (optional)
Category filter chips.
Swipe to mark read or unread with undo.
Show an attachment chip when a notice has a link.
Data
Mock JSON with 12 notices in English and Bangla (category, time, read flag). There are no random errors: a small debug
switch makes the next load or save fail once, so you can show the error state and the rollback.
Stack and rules
Latest stable Flutter, Dart 3.
flutter_riverpod with riverpod_annotation codegen, go_router, dio, freezed.
Folders per feature: features/<name>/{data,domain,presentation} . Screens never import the data layer.
Bangla and English with easy_localization. No hard-coded user text.
Colours and spacing from the theme. Light and dark mode.
Mock data only. No real API keys.
Deliverables
Git repo with at least 3 meaningful commits.
flutter analyze clean, code formatted.
README: how to run, key decisions, what you cut, and what you would do with more time.
AI usage log in the README: All prompts in a file one by one.
Screenshots of every screen on one phone, plus a 30-second screen recording.
Mock API
You do not need a real server. Build a small fake API that answers after about half a second, so your loading state is visible.
Use a Dio mock adapter or a plain fake class, whichever you prefer.

Call Returns Notes
GET /notices 200 with { server_time, notices: [...] } All notices
GET /notices?filter=unread 200 with the same shape Only notices with is_read: false
POST /notices/{id}/read 200 with { id, is_read: true } Marks one notice as read
POST /notices/read-all 200 with { updated: <count> } Marks all notices as read

Keep the Read State
Keep the read flags in memory inside the mock API. After a successful read, the next GET returns the new state.
Also save the read flags in local storage, so they survive an app restart.
All data is fictional.

{
"notices": [
{
"id": "n_001",
"category": "classes",
"title_en": "Class rescheduled",
"title_bn": "ক্লা সে র সময় পরি বর্তন",
"body_en": "Tomorrow's Math class moves from 4 PM to 5 PM.",
"body_bn": "আগা মী কা লে র গণি ত ক্লা স বি কা ল ৪টা র বদলে ৫টা য় হবে ।",
"published_at": "09:45:00",
"is_read": false
},
{
"id": "n_002",
"category": "general",
"title_en": "Holiday notice",
"title_bn": "ছুটির বি জ্ঞপ্তি ",
"body_en": "Classes will be off on Monday for the national holiday.",
"body_bn": "জা তী য় ছুটির কা রণে সো মবা র ক্লা স বন্ধ থা কবে ।",
"published_at": "11:59:59",
"is_read": true
},
{
"id": "n_003",
"category": "exams",
"title_en": "Exam reminder",
"title_bn": "পরী ক্ষা র অনুস্মা রক",
"body_en": "Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.",
"body_bn": "মডে ল টে স্ট ২ আগা মী কা ল সকা ল ১০টা য় শুরু হবে । ১০ মি নি ট আগে প্রস্তুত থা কুন।",
"published_at": "16:00:01",
"is_read": false
},
{
"id": "n_004",
"category": "general",
"title_en": "App update available",
"title_bn": "অ্যা পে র নতুন সং স্করণ এসে ছে ",
"body_en": "Update the app to get the latest fixes and features.",
"body_bn": "সর্বশে ষ ফি ক্স ও ফি চা র পে তে অ্যা প আপডে ট করু ন।",
"published_at": "17:30:00",
"is_read": true
},
{
"id": "n_005",
"category": "classes",
"title_en": "Live class recording available",
"title_bn": "লা ইভ ক্লা সে র রে কর্ডিং পা ওয়া যাচ্ছে ",
"body_en": "Yesterday's English class recording is now available.",
"body_bn": "গতকা লে র ইং রে জি ক্লা সে র রে কর্ডিং এখন পা ওয়া যা চ্ছে ।",
"published_at": "19:00:00",
"is_read": true
}
]
}
seems like some of the requirements are not fulfilled find out these and for mock api l10n/bn-BD.json l10n/en-US.json what are these files and does it really follow all instructions
```

## Prompt 2

```text
ok fill up all gap requirements
```
