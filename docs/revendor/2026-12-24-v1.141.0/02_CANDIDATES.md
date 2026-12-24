# Candidates: LibKa0s v1.140.1 -> v1.141.0

**Class A (delivered on the copy):** nothing. The release changes Forever-only files (ForeverDB.IsToy,
ForeverDBSpots), which this addon prunes under `LibKa0s forever: no.`

**Class B:** `ForeverDB.IsToy` (CHANGELOG v1.141.0, `docs/api/ForeverDB/`) is new, but it is a
Forever-only surface; OutfitterReborn reads no ForeverDB member by recorded decision (ISF-OR-01,
`core/Database.lua:15-16`). Settled, not offered.

**Class C:** none.
