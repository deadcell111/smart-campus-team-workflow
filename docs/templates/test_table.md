# Test table (command + real output; expected vs observed)
Command: `node tests/code_shared_cases.js` and `node --test tests/code_unit_tests.js`
Start time for duration tests: choose a start where the room is free (e.g. 11:00 + 120 min ends exactly at 13:00 = adjacent to "Club meeting"). NOTE: 11:30 + 120 min overlaps the 13:00 booking and returns `overlap`, not `ok`.

| # | Case | Input (start, duration, blocked) | Expected | Observed BEFORE fix | Observed AFTER fix | Pass/Fail |
|---|---|---|---|---|---|---|
| 1 | duration 0 | 11:00, 0 | invalid_duration, message explains minimum | | | |
| 2 | duration 120 (max) | 11:00, 120 | available (ok) | | | |
| 3 | duration 121 | 11:00, 121 | invalid_duration, message mentions 121 and the 120 maximum | | | |
| 4 | overlap | 10:30, 60 | overlap | | | |
| 5 | blocked room | 11:30, 60, blocked | blocked | | | |
| 6 | adjacent interval | 11:00, 60 | ok | | | |
| 7 | bookings unchanged | any of the above | data.bookings identical | | | |
Failures (if any), with exact output: 
