# Backup and Restore Guide

## Verified pre-redesign project snapshot

Before the premium UI/UX redesign, the project working tree (including its existing modified and untracked source files) was copied to and verified at:

- ZIP: `C:\Users\aljbr\.codex\visualizations\2026\11\23\01a208f5-08c1-7ad3-a767-4d3014df93da\backups\Sirat-E-Mustaqeem-20261124-173317Z.zip`
- SHA-256: `0185F5E08473AF03E30315F8D2EDAF2D7847E551C8BC04F803BF0C245D3B1652`
- Archive contents: 466 project source/resource/configuration files plus `BACKUP_MANIFEST.txt`; 467 entries total. The archive was opened and all entries read successfully.
- Git branch at redesign start: `codex/premium-ui-ux-redesign` (based on the prior working branch `codex/production-modernization`).

The ZIP is outside the repository and excludes `.git`, generated build/cache directories, local SDK paths, signing keys, and secret/local environment files. It includes the project's existing working-tree edits at backup time. To restore, extract to a **new directory**, verify the extracted files against `BACKUP_MANIFEST.txt`, and recover selected files from that directory. Do not extract over the active project. Git internals and excluded private signing material must be recovered separately from their secure sources.

## In-app personal-data backup

Open **Settings → Backup & Restore**.

1. Select **Create backup** and choose a location in the Android file picker. The app writes a ZIP file containing a versioned manifest and the whitelisted personal-data payload. The payload has a SHA-256 integrity digest.
2. To restore, select **Restore from backup**, choose the ZIP, review its date and data counts, choose **Merge data** or **Replace personal data**, and confirm.
3. Restore first writes a safety ZIP to the app-private `user_backups` directory. If applying the imported data fails, the app attempts to roll back to this snapshot. The screen can restore the latest valid safety ZIP.

Merge keeps current records and adds missing records. Replace affects only the personal-data tables, favorites, and preference keys listed below; it does not replace Quran source content or the whole database. Existing version 1 through 7 user ZIPs are accepted. New exports use format version 7. Version 4 added fasting records, version 5 added Salawat reminder preferences, version 6 added Tasbih session history, and version 7 added local Zakat calculation history. When replacing from an older archive, data types introduced by later versions are preserved because the archive has no values for them. Version 1 archives also have no saved Tasbih counter data, so current Tasbih definitions and progress are preserved.

### Included data

- Salah records, prayer goals, and tracker settings.
- Quran bookmarks, saved reading position, and the current Khatmah/daily Wird plan.
- Tasbih definitions, favorites, each Tasbih's saved current counter, and its local session history.
- Explicit daily Azkar item-completion records, keyed by local date, chapter, and item.
- Fasting dates explicitly entered by the user, including fast type and optional note. Unmarked days are not treated as missed fasts.
- Whether recurring Salawat/Tasbih reminders are enabled and their selected interval. Android notification and Do Not Disturb permissions are device-specific and are not restored.
- Dua and Hadith favorites.
- Whitelisted app settings for language, theme, time format, prayer times, Quran audio, and Quran reading display.

### Not included

The app persists Azkar completion by day and item, but does not track prescribed repeat counts. Zakat calculations are saved locally and included in version 7 archives; the user enters current metal prices and selects a calculation method. This is an estimate, and scholarly rulings about nisab, jewelry, investments, receivables, and deductible liabilities differ. General goals/achievements are not yet persisted or backed up. Location, credentials, API keys, and signing files are excluded. User ZIPs are not encrypted; keep exported files somewhere private. There is no cloud sync.

The automatic safety ZIP is app-private and can be removed if the app is uninstalled or its data is cleared. Export a separate user ZIP if it must survive device migration or app removal.

## Developer project snapshot

The pre-modernization source snapshot is:

- ZIP: `C:\Users\aljbr\Documents\GitHub\_Sirat-E-Mustaqeem-backups\Sirat-E-Mustaqeem-2026-11-24_1453_35.zip`
- Manifest: `C:\Users\aljbr\Documents\GitHub\_Sirat-E-Mustaqeem-backups\Sirat-E-Mustaqeem-2026-11-24_1453_35-manifest.json`
- Rollback tag: `backup/project-2026-11-24`
- Development branch: `codex/production-modernization`

To recover safely, extract the ZIP to a **new directory**, compare or copy the needed files into a separate recovery checkout, and run `C:\Users\aljbr\develop\flutter\bin\flutter.bat pub get`. Do not extract over the active project or use a broad Git reset. The snapshot preserves source/assets/configuration and the recorded working-tree contents, but omits Git internals, generated caches, and private signing material. Recover any required signing key only from its secure source.
