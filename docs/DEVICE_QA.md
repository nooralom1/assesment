# Manual QA and submission evidence

Not executed in the authoring environment. Tick these after testing on one phone or emulator; do not submit placeholder screenshots.

| Evidence file | Steps | Expected |
| --- | --- | --- |
| 01-list.png | Launch with a fresh app install, wait 5 seconds | 12 notices, 7 unread initially; readable status labels |
| 02-expanded.png | Tap an unread card | Inline details; count decreases immediately |
| 03-save-rollback.png | Debug > Fail next save, tap another unread | Count restores, friendly snackbar with Retry |
| 04-loading.png | Pull to refresh | Skeleton visible for about 5 seconds |
| 05-empty.png | Debug > Show empty data | No notices yet |
| 06-error.png | Disconnect Wi-Fi and mobile data, refresh | Friendly error, Retry |
| 07-caught-up.png | Reconnect, restore data, Mark all read, select Unread | You're all caught up |
| 08-dark.png | Tap theme icon | Dark mode, readable labels |
| 09-bangla.png | Tap translate icon | Bangla UI and notice data |

Also verify: Retry after reconnect; save failure and retry for Mark all read; double tap during save; restart app after a successful save; pull to refresh in empty state; narrow phone width and larger font scaling. Reset app data before the final recording if needed.

## 30-second screen recording storyboard

0–5 s: Open app and show skeleton then list. 5–10 s: tap an unread notice and show count decrease. 10–17 s: arm next-save failure, tap another unread, show rollback and press Retry. 17–23 s: Mark all read and select Unread. 23–30 s: demonstrate language/theme switch. Record actual screen; trim to 30 seconds if necessary. Capture the slower load/empty/error cases separately as screenshots.
