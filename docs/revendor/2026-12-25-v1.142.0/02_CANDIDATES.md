# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing visible. The four moved modules are not consumed here.

**Class B (host change):** none against a consumed major. v1.142.0's new surfaces are settings on modules
this addon does not use:

- Callout 9 / CalloutSettings 8: `alpha`, `tagScale`, `fade` (CHANGELOG v1.142.0, *The call-out's
  opacity, tag line size and fade-out duration*; `docs/api/Callout/version-9.1.1.8-docs.md`).
- WaypointArrow 6 / WaypointArrowSettings 4: `alpha` and the Arrow opacity row
  (`docs/api/WaypointArrow/version-6.4.1-docs.md`).
- Toast 6: `d.alpha`, `SetAlpha`, `d.channel` (`docs/api/Toast/version-6-docs.md`).
- Feed 6 / FeedModel 10 / FeedInput 4: `layout.alpha` (`docs/api/Feed/version-6.10.9.3.4.4-docs.md`).

**Class C (whole module):** Callout, WaypointArrow, Toast and Feed are all unconsumed majors. Nothing in
OutfitterReborn's UI calls for any of them today.

All of the above are **deferred to the addon's next settings coverage pass**
(`/dev-copilot:wow-settings-coverage`), which is where an opacity or sound-channel knob would be judged if
the addon ever adopts one of these modules. Not offered in this run (brief: payload only).
