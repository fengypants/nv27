<!--
The text of Help › Keyboard Shortcuts, shown by ShortcutsWindowController in its own window.
Update it whenever a shortcut changes. Format, one item per line:
  ## Section heading
  | keys | what they do |      (consecutive rows form a table)
  > a note
  any other line is a paragraph; **bold** works within a line.
Write keys in the standard macOS order: ⌃ Control, ⌥ Option, ⇧ Shift, ⌘ Command.
The other languages' copies (de, fr, it, pt-PT, zh .lproj folders) list the same rows in the same order;
change them too when a shortcut changes.
-->

## In the order of most to least useful

| ⌘L | Place the insertion point in the search/title area |
| Esc | Clear the current search |
| Return | Begin editing the note, creating it if necessary |
| Tab | Move the insertion point between text areas |
| ⌘K | Select the previous note in the list |
| ⌘J | Select the next note in the list |
| ⌘D | Deselect the current note, restoring the search text |
| ⇧⌘V | Paste the clipboard as a new note (from the search field or notes list) |
| ⌘R | Rename the selected note |
| ⌘⌫ | Delete the selected note(s) |
| ⇧⌘T | Tag the selected note |
| ⌘G | Find the next occurrence of the search text |
| ⇧⌘G | Find the previous occurrence of the search text |
| ⌘Return | Open the URL under the insertion point |
| ⌘← | Move to title editing when at the start of the note body |
| ⌘→ | Move to the note body when at the end of a title |
| ⇧⌘D | Bookmark the selected note |
| ⌘P | Print the selected note(s) |
| ⌘E | Export the selected note(s) to other formats |

## Searching and creating notes

| ↑ ↓ | In the search field: move up or down a note and into the notes list |
| ⌘↑ ⌘↓ | First or last note in the list |
| fn← fn→ | In the notes list: first or last note (or Home, End) |
| fn↑ fn↓ | In the notes list: up or down a page (or Page Up, Page Down) |
| ⇧⌘N | Show the main window |

## Notes

| ⌥⌘C | Copy the note's link |
| ⌥⇧⌘C | Copy the note as HTML, with Markdown rendered as in the preview; while editing, just the selected text if there is any |
| ⇧⌘R | Show in Finder |
| ⇧⌘P | Page Setup |

## Bookmarks

| ⌘0 | Show Bookmarks |
| ⌘1 – ⌘9 | Go to a bookmark |

## Editing

| ⌘Return | Away from a link: start a new line below |
| ⇧⌘Return | Start a new line above |
| ⌘⌫ | In a note: delete to the start of the line |
| Tab | In a note: indent, or move to the next field, depending on the Tab Key setting |
| ⌥Tab | Indent |
| ⌥⌘V | Paste the copied URL as a Markdown link |
| ⇧⌘V | In a note: paste with bold, italic and strikethrough (as Markdown in plain text notes) |
| ⌘F | Find |
| ⌥⌘F | Find and Replace |
| ⌥⌘E | Use Selection for Find |
| ⌥⌘J | Jump to Selection |
| ⌘: | Show Spelling and Grammar |
| ⌘; | Check Spelling |

## Formatting

| ⌘B | Bold |
| ⌘I | Italic |
| ⌘Y | Strikethrough |
| ⌘T | Plain Text Style (remove styles) |
| ⌘] | Shift Right (indent lines) |
| ⌘[ | Shift Left (outdent lines) |

> With Markdown completion on (⇧⌘M), ⌘B, ⌘I and ⌘Y add Markdown around the selection: two asterisks for bold, one for italic, two tildes for strikethrough. With it off, they style the text in notes stored as Rich Text or HTML (Settings › Notes). Plain text notes can’t keep styles, so there they’re unavailable.

## Markdown

| ⇧⌘M | Turn Markdown completion on or off |
| ⌘> | Add a quote level (>) to the selected lines |
| ⌘< | Remove a quote level |
| ⌘+ | Add a heading level (#) |
| ⌘− | Remove a heading level |

> The quote and heading shortcuts work while Markdown completion is on.

## Preview

| ⌃⌘P | Show or hide the preview |
| ⌃⌘M | Preview in Marked |
| ⌘U | Switch between the preview and its HTML source |
| ⌥⇧⌘L | Lock the preview to the current note |
| ⌥⇧⌘P | Print the preview or save it as PDF |
| ⇧⌘S | Save the preview as HTML |

## View

| ⌥⌘L | Switch between vertical and horizontal layout |
| ⇧⌘C | Collapse or expand the notes list |
| ⌥⌘1 | B/W color scheme |
| ⌥⌘2 | Low Contrast color scheme |
| ⌥⌘3 | User color scheme |
| ⌃⌥⌘1 – ⌃⌥⌘4 | Sort by Title, Tags, Date Modified or Date Added; press again to reverse the order |
| ⇧⌘K | Show or hide the word count; with text selected, the counts are for the selection |
| ⌥⇧⌘K | Show or hide the character count (spaces count, line breaks don’t) |
| ⌥⌘P | Show or hide note previews in the list |

## Anywhere

| Your hotkey | Brings nv27 to the front from any app. Set it in Settings › General. |
