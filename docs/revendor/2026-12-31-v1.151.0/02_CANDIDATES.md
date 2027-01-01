# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0 and the two API documents it links.

## Delivered by the copy alone

Nothing the player sees: the addon has no text row for the save box to change.

## Candidates

None.

| Surface | What it is | Why it is not offered |
|---|---|---|
| `W.SaveBox` (WidgetsSaveBox 1) | A one-line box in a window, with a Save button and a mark for unsaved text | The addon's only edit boxes are its dialogs' (`modules/UIDialogs.lua:81`). They have their own buttons, and the owner ruled them exempt. |
| `O.SaveBox` (OptionsSaveBox 1) | The same on a settings page | No settings page here makes a text box. |
