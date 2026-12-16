# Splitting patterns

Patterns from SPIDR (Mike Cohn) and the Humanizing Work story-splitting guide. Try them in order until every slice passes Item size in [SKILL.md](SKILL.md).

| Pattern | How to split | Example |
|---|---|---|
| Workflow steps | The thinnest end-to-end path first, then enrich it | Import one file → review → save; then several files at once |
| Business rule variations | Each business rule on its own | Skip duplicates on import; visibility rules; expiring records |
| Data variations | One kind of data first, then the others | Suggestions from sent messages, then from edits |
| Simple / complex | The simple case now, the complex case later | One preset, then intensity, then combining presets |
| Input methods | Manual entry first, then automatic | Tags added by hand, then AI-suggested tags |
| Operations (CRUD) | Create and view apart from edit and delete | Create and list records; edit and delete later |
| Defer performance | Make it work, then make it fast | Autocomplete works, then p90 < 1 s |
| Interfaces | One way to control it first, then the others | Accept with Tab; then word by word and Esc |
| Spike | When it's unclear how to build it: a short, time-boxed investigation that ends with an answer, not a feature | Can OCR read this kind of image well enough? |

A split is good when each slice is still something the user can see work, and the first slice alone would already be worth shipping.

Sources: [Mountain Goat Software: SPIDR](https://www.mountaingoatsoftware.com/blog/story-splitting-how-to-split-user-stories-so-teams-can-finish), [Humanizing Work: the guide to splitting user stories](https://www.humanizingwork.com/the-humanizing-work-guide-to-splitting-user-stories/).
