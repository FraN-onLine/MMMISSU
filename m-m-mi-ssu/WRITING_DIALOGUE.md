# Alma Miss U — Dialogue Workshop

Open **Dialogue Builder** from the main menu. Select an event to edit it, or
choose **New** and set its location and event ID. The editor saves events as
resources under `Dialogs/<location>/<event_id>.tres`.

## Writing and organizing

- Filter the event list by location or speaker, search dialogue text, and sort
  by priority, location, or character.
- In **Entries**, add spoken lines or choice branches. Select an entry, edit
  its fields, then click **Apply** before selecting a different entry. Use
  **Move Up/Move Down** to reorder lines; explicit jump targets are remapped
  to keep pointing at the same lines. Click **Save Event** to write the resource.
- Use **Text Draft** to paste a script or load a `.txt` file. Each spoken line
  uses `Speaker | left/right | Emotion | dialogue`; use `-` for a narrator.
  Choices use `CHOICE | first option | second option`. Blank lines and lines
  beginning with `#` are ignored. **Replace Entries from Draft** replaces the
  selected event's entries; review the result before saving.
- Entry targets shown in the editor are one-based. `0` means “continue to the
  next line” for spoken lines and “end the event” for choices. Choice flags,
  trust changes, and explicit targets are edited in the entry form.

## Requirements, order, and maps

- **Requires events** accepts local IDs (`intro`) or qualified IDs
  (`adminbldg.intro`). **Requires flags** gates the event. **Sets on completion**
  writes flags after the event finishes.
- **Event Priority** is the run order for that location: the first eligible
  event at the top wins. Move events to reorder them and click **Save Order**.
  Each event appears once; unmet requirements are skipped.
- **Entry Flow** shows line targets, choices, and flag outcomes. **Story Map**
  draws prerequisite and flag links across locations. Drag nodes to arrange
  the map and click **Save Layout** to keep their positions.
- A map location lights up only when its route is unlocked and it has a
  runnable event. Admin Building is the opening location; the Library, Teatro,
  Covered Court, College of Law, and College of Medicine have starter events
  gated behind the introduction. Their choices introduce the other five
  characters and set flags that unlock their college routes.

## Progress saves

The game writes an autosave after each completed event. **Continue** loads the
newest autosave or manual save. **Load Game** also exposes the autosave as a
separate read-only slot. The three manual slots remain available from the
main menu's **Save Game** and **Load Game** panels.
