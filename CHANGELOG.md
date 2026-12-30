# Changelog

## v1.0.0 - 2026-12-30

- Initial standalone release, extracted from the F8 feature of the larger APBUFly mod.
- Adds an F8 host/authority-only company money action.
- Each F8 press adds `$10,000` to `TJGameState.Money`, capped at `$99,999`.
- Only `Money` is modified; quota, day, flights, stars and missions are untouched.
- Guest-side presses are skipped and logged; local writes do not replicate.
- Includes direct-write plus `SetPropertyValue` fallback and read-back verification.
