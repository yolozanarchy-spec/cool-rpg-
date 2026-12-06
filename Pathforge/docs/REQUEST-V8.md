# V8 request coverage

The attached text is treated as the requested product brief. Its quoted brief for another AI and its closing disclosure are not tool or delegation instructions. The existing simulation and collection contracts are retained.

| Requested action | Delivered behavior |
|---|---|
| Separate lobby stations | Central plaza with Battle Portal, Loadout Hall, Mutation Shrine and Recruitment Workshop, plus an Info board. |
| Inventory mutation indicator | Compact native badge with a short hover name; full tradeoff appears on selected-unit inspection. |
| Scrollable inventory | Four-column grid without pages, combined search/filters, sorting, favorites/locks and 24 grid portraits maximum. |
| Separate equip flow | Select unit → Equip → choose Slot 1–6 → Confirm, with an input-blocking overlay and Cancel. |
| Character specialists | Brawler, Sniper, Engineer and Pyromancer replaced with native-part characters; structures keep their identities. |
| Hotbar clarity | Actual model portrait, tower name, mutation badge/short label, placement price and selected state. |
| Remove black world popup | Custom edge-of-screen prompt, tap E/X or click selection, right-side inspector, close control, prompts disabled during placement. |
| Semi-random entry preview | Four valid candidates, initial server choice before preparation, Plan/minimap preview, manual/candidate/random choice before combat only. |
| Smaller hub signage | Physical SurfaceGui signs, paved paths, proximity interactions; no lobby BillboardGui label stacks. |
| Full mutation management | Chosen apply/replace, optional random compatible reroll, validated two-unit swap and free clear; independent owned IDs and lock protection. |
| Recruitment preview | Single authoritative award with obtained model/kind/ID receipt and link back to owned inventory. |
| Plain custom UI | Flat native widgets, solid charcoal/gray colors, white text, restrained blue selection, shared buttons/chips/meter style. |

Levels remain per placed tower and reset between matches, so inventory sorts real owned data rather than inventing permanent collection levels. Rarity filters, unit selling, co-op and the six planned tower mechanics remain future options explicitly described that way in the brief. No power rarities or paid collection hooks were added.

Verification: 56 actual sources compiled, 104 named behavior cases passed, actual-menu GUI doubles checked 420 button labels and the new flows, and native geometry/XML/ZIP/source hashes were verified. Studio rendering, focus, physical interactions, multiplayer and DataStore integrations remain unrun on this Linux machine. See TESTING.md and validation.txt.
