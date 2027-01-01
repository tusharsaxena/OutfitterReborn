# Test and sim mode re-look, 2026-12-30: the fix list

Run with `release`: the owner's ruling of 2026-12-28 is the approval for every row that test data, a state word, a
case, a smoke row or a doc line can close. **No P1.** Both clients unless a row says otherwise.

## Taken now

### TS-1 (P2): a held state with a long list and a long name

- **Closes:** W19 and W22. Carried ids: `SIM:2026-12-09:TS-4` and `SIM:2026-12-09:TS-8`.
- **Evidence:** the default set makes 9 list entries for 14 rows (`modules/Window_Rows.lua:48`, `COUNT`), so the
  scroll bar never shows; its longest name is 13 letters. Both were deferred because a state word was too dear for one
  view. Three views now want it.
- **Fix:** a **state** word, `/or test full`: the seven samples and eleven more, 20 entries, Test Outfit 8 with a
  name longer than its row. The new samples reuse the four checked icons.
- **Cases:** `test_preview_samples`, *preview full* (two), *preview states*; `test_preview_place`, the swap;
  `test_slash`, the words. Red under a `full` that answers the default set.
- **Smoke:** TSM-OR-14.

### TS-2 (P3): a held state with no outfit

- **Closes:** B4 and W20. Carried id: `SIM:2026-12-09:TS-9`, declined then only for the cost of the word.
- **Fix:** the **state** word `/or test empty`: the two category headers and the bar's band, under their strips.
- **Case:** `test_preview_samples`, *preview empty*. **Smoke:** TSM-OR-15.

## Left for later (each needs a change to what the addon draws or offers)

### TS-3 (P3): a long outfit name can run over the rows beside it

- **Id:** `SIM:2026-12-30:TS-3`. New, found while building TS-1.
- **Evidence:** the name's text is held between two side anchors with no height, and nothing turns word wrap off
  (`modules/Window_Rows.lua:401-404`; the item name at `:419-422` is the same). A client wraps such a text onto a
  second line by default, and a row is 18 px high. The bar's labels do turn it off (`modules/Bar.lua:275`). Read from
  the code; TSM-OR-14 shows it in game.
- **Fix:** one line, cut off with an ellipsis: `SetWordWrap(false)` on both texts, with a case.
- **Why not now:** it changes what the live window draws.

### TS-4 (P3): the folded bar's test marker as the fold's own word

- **Id:** `SIM:2026-12-16:TS-4`, reason unchanged: the strip stays the marker by the fade and fold run's call B2, and
  a change would reopen TSM-OR-8 and MIN-OR-6.

### TS-5 (P2): an in-game simulator

- **Id:** `SIM:2026-12-14:TS-5`, reason unchanged: a new feature that reverses owner ruling H18.

### TS-6 (P2): the item sections in test mode

- **Id:** `SIM:2026-12-09:TS-5`, reason unchanged: a real item row arms a secure button with a real bag slot, so a
  sample would need a second row renderer that the live list does not use.

### TS-7 (P3): a real outfit's tooltip in test mode

- **Id:** `SIM:2026-12-09:TS-10`, reason unchanged: that tooltip reads the outfit's items from the saved outfits and
  the bags, so a sample would need made-up items.

## Side findings, reported and left alone

| ID | Finding | Severity |
|---|---|---|
| SF-1 (carried) | The bar's strip says nothing is saved, yet a fold or a drag made in test mode is | Nit |
| SF-2 | The strips read *sample outfits* in the `empty` state too, where there are none | Nit |

## Upstream items

None.

## Trade-offs, and the calls

| Trade-off | Call |
|---|---|
| One data set against many states | Two state words. The default view a player places and skins is unchanged |
| Overflow without noise | 20 entries for 14 rows, at any row width; the row count is fixed |
| What a bare `/or test` does while a state is held | It ends test mode, as the launcher and the checkbox do: one switch, one meaning |
| What `/or test word` does with an unknown word | It says what the verb takes. Until now any word toggled |
| Determinism | Literal samples, the same ids in every state |
