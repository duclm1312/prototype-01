# Prototype 01 — Game Design & Development Notebook

> Living design & handoff document for **Prototype 01** (`f:\Dev\prototype-01` | GitHub: `https://github.com/duclm1312/prototype-01`).
> Updated so development can seamlessly continue in any session or environment.

---

## 1. High-Level Vision & Center of Gravity

* **Premise (3-Sentence Hook):** Humanity automated its cities, mega-marts, and defense grids with AI—then an **Alien Swarm** invaded and shattered the network. Now the planet is overrun by both **Alien Creatures** (*StarCraft / Tower Dominion* style) and **haywire/corrupted AI Robots**. You and a small crew hold out inside a **fortified Automated Mega-Mart (`WonMart`)**, repurposing its stock, drones, and security tech to survive, trade with wandering survivors, and reclaim the ruins.
* **Genre:** 2D Pixel Art Turn-Based Tactical Isometric RPG + Post-Apocalyptic Outpost, Store & Bond Hub.
* **Tone & Art:** Simple, fun, scrappy/hopeful (*Persona / Disgaea* energy)—bright supermarket/neon-tech accents mixed with alien purples/greens, rather than gloomy zombie mud. **2D Pixel Art** with simple left/right-flipped sprites standing on a 2.5D isometric diamond board.
* **True Center of Gravity (Direction B — ~70% / ~30% Split):**
  - **~70% THE STAR — Compact Tactical Isometric RPG (Night):** Turn-based 4-way isometric battles (2–3 starter characters scaling upward, compact squads) powering **both** Outpost Perimeter Defense and Branching Route Exploration encounters.
  - **~30% STRATEGIC PREP HUB — Streamlined Outpost, Store & Bonds (Day):** Fast, zero-bloat Commander View between nights (place/reinforce perimeter defenses, fill scarce Store Orders, read Intel, assign squads, build *Persona*-lite character bonds).
* **Long-Term North Star (Parking Lot):** Solo-first, structured cleanly so it can grow into *Dicero*-style **semi-multiplayer / async social play** later (player-to-player store trading via counter slots, shared wasteland community goals, weekly seeded leaderboards).

### Narrative, Roster Growth & Flavor Notes *(Remember for Script & Worldbuilding)*
* **Starter Squad & Narrative Recruitment (8–10 Total Cast Target):** Begin with a starter squad of **3 `WonMart` crew members** (**Manager**, **Sparks** the Stock-Bot, and **Pip** the Clumsy Assistant), then recruit additional characters (such as the **Wasteland Scavenger**, **Ex-AI Tech / Field Medic**, etc.) across Act 1 and later Acts through narrative/story beats—targeting a full endgame cast of **8–10 distinct characters**.
* **Campaign Structure (Multi-Act Arc):**
  - **Act 1 — Securing `WonMart` & the Neighborhood *(Intro / Defense-Only)*:** Roughly ~6+ in-game days where each day/beat unlocks one of the 6 sectors (`S1` Main Courtyard & Gate → `S2` South Parking Lot → `S3` `WonMart` Rooftop → `S4` Side Street & Back Alley → `S5` Storage Yard & East Alley → `S6` Power Substation). Focuses solely on **Defense, Perimeter Building, Store Orders, Meal Time, and early Bonds** (no Exploration or Squad Splitting yet) so players learn the core mechanics cleanly. Once secured, the full `44×34` neighborhood becomes the persistent home defense battlefield for later Acts.
  - **Act 2+ — Into the City *(Exploration, Squad Splitting & New Maps)*:** Unlocks **Branching Route Exploration**, **Squad Splitting & Auto-Resolve**, **new maps**, deeper factions, Bio-Mech hybrid enemies, and expands the crew toward the full **8–10 character** roster.
* **Player-Customizable Character Names:** Use default/prototype names during testing, while keeping all internal code and dialogue systems bound to immutable IDs (`UnitData.id`) separated from editable display names (`display_name` / future `default_name` + dialogue name tokens like `{manager}`) so players can freely name their crew.
* **Anonymous World + Subtle Vietnamese Cultural Roots:** Keep the game's geography and culture intentionally anonymous/ambiguous so players anywhere can project themselves onto the characters—while sprinkling subtle nods to Vietnamese roots:
  - **Store Name:** **`WonMart`** (playful reference to Vietnam's *WinMart* that also reads naturally anywhere).
  - **Future Flavor / Easter-Egg Ideas:** Iced condensed-milk coffee (`SPD` boost item at Meal Time!), iconic blue/red plastic sidewalk stools in the breakroom, instant noodle crates, etc.

---

## 2. Player Taste Profile & Key Inspirations

| Inspiration | Role in Prototype 01 |
| :--- | :--- |
| **Persona Series** | Day Prep / Store / Relationships -> Night Combat rhythm; Bonds directly unlock combat passives & boost squad synergy. |
| **Disgaea / Octopath Traveler / Ys** | Grid tactical positioning & fun tone (*Disgaea*); visible **Speed Turn Timeline** & crisp pixel aesthetic (*Octopath*); snappy pacing. |
| **The Last Spell** | Day defense placement physically appearing on the Night battle map *(shrunk down from 60+ hordes to compact 3–8 enemy puzzles)*. |
| **Battle Brothers / DOS2 / Into the Breach** | Crisp 4-way **2.5D Isometric Square Grid** (*Into the Breach / Disgaea* feel) + **Shared AP pool** paying for both movement and skills. |
| **StarCraft & Tower Dominion** | Alien swarm creatures pushing against fortified choke points and tech defenses. |
| **Civilization VI / Mini Metro** | Spatial hex layout planning, adjacency synergies, clean visual readability, stress-relieving pacing. |
| **League (ARAM) / Dicero / Monster Hunter** | Bite-sized 15–30 min sessions; adapting to semi-random intel/routes; prep -> fight -> loot -> upgrade loop; future async semi-multiplayer. |

---

## 3. Core Gameplay Mechanics (Locked In)

### A. Visual Perspective & Grid
* **2.5D Isometric Square (Diamond) Grid** (*Disgaea / Into the Breach / FFT* feel, 4-way cardinal movement & Manhattan distance)—cleanly aligns straight streets, fences, doorways, and L-shaped buildings with zero zig-zag.
* Uses simple left/right-flipped 2D pixel sprites on top of chunky 2.5D diamond slabs so art stays achievable.
* **Shared Expandable Outpost Map (Locked In):** **One unified `44×34` (1,496-tile) `WonMart` Neighborhood** (*Disgaea*-scale courtyard & neighborhood) based on our hand-drawn layout, navigated via `Camera2D` pan & zoom:
  - **Sketch Layout & Landmarks:** Upside-down L-shaped **`WonMart`** (with `Main Entrance` facing East), fenced compound with **`Main Gate`** opening onto **`Front Street`** (North–South road), **`Side Street`** across the North, **`South Parking Lot`** (with Cart Kiosk) along the South, **`Storage`** yard in the North-East, and a walled **`Substation`** in the South-East.
  - **6 Story/Mission-Unlockable Sectors (`S1`–`S6`):** Starts on Day 1 with only **S1 (Main Courtyard & Gate)** unlocked; expands across **S2 (South Parking Lot)**, **S3 (WonMart Rooftop)**, **S4 (Side Street & Back Alley)**, **S5 (Storage Yard & East Alley)**, and **S6 (Power Substation)**—plus **sub-sector clearable Debris pockets** cleared via Day cleanup tasks.
  - **Playable Rooftops (`Elev +2`):** Once unlocked (S3 `WonMart` Roof & S5 `Storage` Roof), squad members with matching ranged weapons can climb roof ladders (`L`) onto elevated roof perches (`R`) for high-ground tactical positioning.

### B. Combat Turn System (Night — Unified Engine)
* **Hybrid Speed Timeline + Shared AP (`C + B`):**
  - **Round-Based Speed Timeline:** At the start of each round, all living units (Allies, Enemies, Auto-Turrets) line up on a visible turn-order bar sorted by **`SPD`**. Speed buffs/debuffs visibly shift turn order.
  - **Shared `AP` Pool:** Each character gets a pool of **Action Points (`AP`)** per turn (buffable via stats/skills/items). `AP` pays for **both**:
    - **Movement:** `1 AP` per normal tile; higher cost (e.g., `2 AP`) to climb raised elevation tiles or cross rough terrain.
    - **Skills / Actions:** Each skill has an explicit `AP` cost (e.g., `2–3 AP`).
  - **Elevation:** Tiles support an `elevation` property (including `Elev +1` crates/docks and `Elev +2` rooftops costing `2 AP` to climb for range/damage advantage).
* **Two Night Modes Sharing ONE Combat Engine:**
  1. **Defend Mode:** Turn-based isometric combat directly on your unlocked `44×34` `WonMart` perimeter (including playable `Elev +2` rooftops once unlocked), where Day-built Barricades, Shock Traps, and Auto-Turrets physically exist on the grid. **Expandable Wave Pacing:** Starts focused on S1's `Front Street` / `Main Gate` approach, adding South Parking, Side Street, Storage, and Substation breach angles as sectors unlock.
  2. **Explore Mode:** Randomly generated **Branching Route Map** (Scrap/Mining nodes, Events, Caches, Enemy encounters -> small procedural isometric arenas using the exact same combat engine).
* **Intel + Free Squad Splitting:**
  - An **Intel Forecast** announces incoming waves *and* high-loot exploration windows.
  - Every night, the player freely assigns characters to **Defending** and **Exploring** squads.
  - **The Main Character manually leads ONE squad** (you play that tactical mode); **the other squad auto-resolves** using stats, gear, relationships, and Day-built defenses.

### Act 1 Defense Objectives, Improvised Defenses & Draft Bestiary
* **Act 1 Objectives (Locked In):**
  - **Player Win:** Clear all attacking enemies in the night's wave.
  - **Enemy Win:** Knock down all defending crew **or** break into `WonMart` by smashing an active **Store Shutter** (starts with **1 shutter** at `Main Entrance` on Day 1, adding more active entrances as sectors unlock).
* **Act 1 Starter Defenses (Locked In — Improvised Supermarket Stock, Zero Electricity):**
  1. **Zip-Tied Shopping Cart Barricade** *(choke-point blocker)*
  2. **Cooking-Oil & Soap Slick** *(walk-over `-SPD` slow trap)*
  3. **Stacked Wooden Pallets** *(placeable `Elev +1` high-ground platform)*
  - *Later Tech:* Damaging traps, **Shock Mats**, **Auto-Turrets**, and advanced weapons unlock later via story/missions (notably **`S5: Storage`** and **`S6: Substation`**).
* **Act 1 Enemy Roster *(Draft — To Revise Later!)*:**
  - *Target slots:* 1–2 common grunts, 1 low-HP/high-SPD rusher, 1–2 high-HP/high-DEF bruisers, 2 distinct ranged types, 1–2 flying types *(introduced to drive `S3: WonMart Rooftop` unlock)*, and 1 Act 1 final boss.
  - *Temporary placeholder cast:* Common (`Chitin Stalker`, `Glitched Service Bot`) | Rusher (`Skitterling`) | Bruisers (`Haywire Delivery Cart`, `Shellback Brute`) | Ranged (`Bile-Tick`, `Traffic-Drone`) | Flying (`Parcel Quad-Drone`, `Spore-Moth`) | Boss (`Corrupted Substation Warden` bio-mech hybrid).
  - *Build focus:* Start Milestone 1 Step 2 with **3–4 early enemies** only (easily renamed/replaced later).

### C. Day Phase (~30% — Streamlined Strategic Prep Hub)
* **Outpost & Gate Layout:** Compact isometric layout around the `WonMart` entrance to place/upgrade economy modules and improvised Act 1 defenses (`Cart Barricades`, `Oil Slicks`, `Stacked Pallets`; powered turrets/traps unlock later via `Storage` / `Substation`).
* **Store Management (Strategic Resource Engine):**
  - **Milestone 1 Core (`C + A`):** **2–3 Daily Orders** from travelers/factions built on **4–5 shared scarce resources** (e.g., *Rations, Med-Gels, Power Cells, Scrap*, + *Credits*). Because the exact same resources fuel the Outpost, Squad, and Store, every order is a real *trade vs. keep* dilemma.
  - **Milestone 2 Layer (Lightweight `B`):** **2–3 expandable Store Counter Slots** + 1 simple daily Market Demand tag for surplus loot *(also doubles as the future async player-to-player trade stall)*.
* **Characters & Relationships (*Persona*-lite):** Squad assignments, pairings, and store orders raise **Bond Ranks**, unlocking combat passives and stronger auto-resolve odds.

---

## 4. Character Sheet, Stat Formulas & Progression *(Locked In)*

*Goal: One complete, reusable Character Sheet template upfront so Combat, UI, Day Hub, and Auto-Resolve share a single clean schema from day one, with numbers easy to tweak iteratively.*

### A. 5 Base Stats *(10× JRPG Integer Scale for Granular Balancing)*
| Stat | Combat Role | Day / Auto-Resolve Role |
| :--- | :--- | :--- |
| **`HP`** | Health before KO *(e.g. ~100–180 at Lv 1)* | Survivability on auto-resolved runs |
| **`ATK`** | Scales weapon and direct combat skill damage *(e.g. ~40–55 at Lv 1)* | Combat power on auto-resolve |
| **`DEF`** | Flat damage reduction (`Damage - DEF`, min `1`) AND scales **Shield** skills *(e.g. ~15–60 at Lv 1)* | Reduces damage taken on raids/defense |
| **`SPD`** | Determines Turn Order Timeline position AND drives stepped base `AP` tiers *(e.g. ~40–95 at Lv 1)* | Scouting / extraction odds |
| **`DEX`** | Scales **Crit %** (`0.75 * DEX / (DEX + 200)`) and **Dodge %** (`0.50 * DEX / (DEX + 250)`) with smooth hyperbolic diminishing returns | Evasion / burst consistency on auto-resolve |

### B. Combat Modifiers *(On Skills / Gear / Buffs — NOT Base Stats)*
* **`PEN`:** Flat `DEF` bypass on specific skills, weapons, or debuffs (keeps target selection tactical against armored Rogue Bots without wasting points vs. low-`DEF` Swarmers).
* **`Shield`:** Temporary barrier scaled by `DEF` (`base_shield + DEF * ratio`).
* **Status Effects:** Speed shifts, knockbacks, hungry debuff, etc.

### C. Derived Combat Resource (`AP`) & Strategic Rating (`PWR`)
* **`AP` (Derived Combat Resource):** `Base 4 + SPD tier (+1 at SPD 100, +1 at SPD 180, base cap 6) + temporary buffs`. Shared pool paying for both movement (`1 AP`/normal hex, `2 AP` climbing elevation) and skills.
* **`PWR` (Combined Power Rating):** Custom per-character **Archetype Weight Profile** (normalized weights across `HP, ATK, DEF, SPD, DEX` so Tanks prioritizing `HP/DEF` aren't penalized vs. Strikers prioritizing `ATK/SPD/DEX`), plus level (`+80/Lv`), bond rank (`+50/Rank`), and gear bonuses (`~1000+ PWR` at Lv 1). Compared directly against Enemy Wave `PWR` to determine Auto-Resolve odds.

### D. Dual-Layer Progression
* **Permanent Character Progression:**
  - **Archetype-Weighted Leveling:** Guaranteed core stat growth + **1 weighted random bonus point** per level (exciting wiggle without whiffing core role stats).
  - **XP Distribution:** Active combat squad (all 3) = `100% XP`; Auto-Resolve Leader = `100% XP`; Auto-Resolve helpers = `50% XP`; paired high-Bond allies gain a **Bond XP bonus** (`+10–20%`).
  - **Day "Meal Time" Routine:** Daily basic Rations prevent the `"Hungry"` debuff and give a tonight-only buff (skipping/starving saves stock, triggers `"Hungry"`, and opens fun easter eggs like bot battery needs). Rare Specialty Stock grants limited permanent stat boosts (strictly capped per character/day).
* **Per-Night Roguelike Layer (Drop / Wave-Clear 1-of-3 Drafts — No XP Bar):**
  - Guaranteed 1-of-3 draft on **Wave / Node clear** and **Elite kills**, plus a capped bonus drop chance on regular kills.
  - Drafts can be team-wide, character-specific, or enemy-wave debuffs.
  - **5 Rarity Tiers (Post-AI Tech Clearance):**
    1. **Standard Issue**
    2. **Refurbished**
    3. **Overclocked**
    4. **Black-Box**
    5. **Classified Prototype**
    *(Build Tiers 1–3 first in Milestones 1–2; add Tiers 4–5 later.)*

---

## 5. Tech Stack & Current Project State

* **Engine:** **Godot 4.7.2 (Standard / GDScript)** — installed at `F:\Setup\Godot`.
* **Project Config (`project.godot`):** `config_version=5`, `1280×720` (`canvas_items` / `keep`), **Nearest** default texture filtering (crisp pixel art), **GL Compatibility** renderer (ready for PC + Web/Vercel/itch.io demos; note: keep Thread Support OFF on Web export to avoid header issues).
* **Repo Structure:**
  - `project.godot` & `icon.svg` — Configured Godot 4.7.2 project (verified running cleanly with 0 errors/warnings).
  - `scenes/main.tscn` — Modular Godot 4.7 scene tree (`Main` -> `IsoBoard`, `BoardCamera`, `HUD` -> `InspectorPanel/PanelVBox` -> `MapInspector` + `CrewSheetPanel`).
  - `scripts/main.gd` — Thin coordinator (~140 lines) wiring signals across `IsoBoard`, `BoardCamera`, `HUDController`, `MapInspector`, and `CrewSheetPanel`.
  - `scripts/board/` — Reusable isometric grid & camera modules:
    - `iso_math.gd` (`IsoMath`) — Pure static 2:1 isometric diamond projection, Manhattan distance, and 4-way cardinal neighbor lookup.
    - `iso_board.gd` (`IsoBoard`) — Renders the `44×34` 2.5D isometric compound in strict diagonal painter's order, manages sector unlocks/debris/landmarks, draws active unit standee, emits `tile_clicked` & `tile_hovered`.
    - `board_camera.gd` (`BoardCamera`) — Smooth pan (RMB/MMB drag or WASD/Arrows), zoom (Mouse Wheel), bounds clamping, and unlocked-area framing.
  - `scripts/ui/` — Modular UI panels:
    - `hud_controller.gd` (`HUDController`) — Status bar, bottom legend, right-panel styling, and `[Map & Sectors (6) | Crew Sheet (3)]` tab switching.
    - `map_inspector.gd` (`MapInspector`) — Sector toggles, presets (`Day 1`, `Mid S1–S3`, `All 6`), Clear Debris mode, hover readout, and camera frame button.
    - `crew_sheet_panel.gd` (`CrewSheetPanel`) — Active crew selector, 5 core stats, derived `AP`/`Crit`/`Dodge`/`PWR`, skills, gear, and level-up test buttons.
  - `scripts/data/` — Reusable Character Sheet, Stat Formula & Map data classes:
    - `stat_formulas.gd` (`StatFormulas`) — Pure static formulas for `AP` tiers, diminishing-return `DEX` Crit/Dodge, `PEN` damage, `DEF`-scaled Shields, custom archetype `PWR`, and Drop Tiers.
    - `skill_data.gd` (`SkillData`) — Skill resource schema (`AP`, range, power, `PEN`, shield, knockback, `SPD`/`AP` deltas).
    - `unit_data.gd` (`UnitData`) — Complete Character Sheet resource (`HP, ATK, DEF, SPD, DEX`, custom `PWR` weights, growth profile, trait, skills, gear slots, bond rank, meal hooks).
    - `starter_roster.gd` (`StarterRoster`) — 3 `WonMart` starter archetypes (*Manager*, *Sparks* the Stock-Bot, *Pip* the Clumsy Assistant) demonstrating 10× integer stats & balanced custom `PWR` weights.
    - `wonmart_map_data.gd` (`WonMartMapData`) — `44×34` (1,496-tile) *Disgaea*-scale sketch-based neighborhood blueprint with 6 unlockable sectors (`S1`–`S6`), L-shaped `WonMart`, Parking Lot, `Side Street`, `Front Street`, `Storage`, `Substation`, playable `Elev +2` roof perches, ladders, and clearable Debris pockets.
    - `defense_data.gd` (`DefenseData`) — Improvised Act 1 defense catalog (`Zip-Tied Cart Barricade`, `Cooking-Oil & Soap Slick`, `Stacked Wooden Pallets`).
    - `enemy_catalog.gd` (`EnemyCatalog`) — 4 early placeholder enemies (`Chitin Stalker`, `Skitterling`, `Bile-Tick`, `Haywire Delivery Cart`), `WonMart` Shutter constants, and Day 1 test wave staging.
  - `assets/sprites/` — 10 crisp 1-frame `16×16` `.png` placeholder pixel sprites (3 crew, 4 early enemies, 3 improvised defenses) using Godot's `Nearest` texture filtering.
  - `data/` & `assets/` — Starter folders ready for data files and pixel art.
  - `.gitignore` — Covers OS/editor files, Node/Web, and Godot `.godot/` cache (keeps `.import` and `.uid` tracked).

---

## 6. Roadmap & Immediate Next Steps

### Completed
- [x] **Design Alignment:** Locked Direction B (70% Tactical Isometric RPG / 30% Mega-Mart Store & Outpost Hub), World Theme (Mega-Mart + Post-AI + Alien Swarm), **2.5D Isometric Square (Diamond) Grid**, and Speed Timeline + Shared AP combat.
- [x] **GitHub Repo:** Initialized & connected `https://github.com/duclm1312/prototype-01` (`main`).
- [x] **Milestone 0 (Engine Setup):** Installed Godot 4.7.2, verified running cleanly, upgraded starter scene to an interactive **8×8 2.5D Tilted Hex Grid**.

### Next Up — Milestone 1: Act 1 Vertical Slice (Defense-Only `WonMart`)
- [x] **Step 1:** Finalize the **Character Sheet / Stat Schema** (Section 4) and implement reusable data classes (`StatFormulas`, `SkillData`, `UnitData`, `StarterRoster`) + live Character Sheet Inspector in Godot.
- [x] **Step 1.5:** Clean **Node/Scene refactor** into modular Godot Nodes and commit to **2.5D Isometric Square Grid** (`IsoMath`, `IsoBoard`, `BoardCamera`, `HUDController`, `MapInspector`, `CrewSheetPanel`).
- [x] **Step 2:** Implement **4 early placeholder enemies** (`Chitin Stalker`, `Skitterling`, `Bile-Tick`, `Haywire Delivery Cart`), the **3 improvised Act 1 Defenses** (`Cart Barricade`, `Oil Slick`, `Stacked Pallets`), `WonMart` Main Entrance Shutter marker, and **10 crisp `16×16` `.png` placeholder sprites** rendered on `IsoBoard`.
- [ ] **Step 3:** Build **Playable Night Defense Battle** on the `44×34` expandable `WonMart` map (testing first inside `S1` Main Courtyard & Gate): visible **Speed Turn Timeline**, **Shared AP** movement (with raised elevation/roof tiles costing `2 AP`) & skills, basic enemy AI, defenses acting/blocking, Store Integrity HP, and win/lose conditions.
- [ ] **Step 4:** Add a **Minimal Day Hub Screen** between nights (spend loot to clear Debris, place/upgrade perimeter defenses, complete 1–2 scarce Daily Store Orders, quick Meal Time -> start next Night) to deliver a complete Act 1 (`S1–S6`) playable demo!

### Later Milestones (Act 2+ Expansion)
- [ ] **Milestone 2 (Act 2 Mechanics):** Branching Route Exploration Map + new exploration/later-Act maps (reusing the exact same combat engine) + Squad Splitting & Auto-Resolve + Intel Forecast + Bond Ranks + lightweight Store Counter Slots (2–3 slots + daily demand tag) + recruiting toward the full **8–10 character** cast.
- [ ] **Milestone 3:** Content expansion (more characters, Alien/Bot/Bio-Mech enemies, skills, relationship vignettes) + Pixel Art & Audio polish + Web demo export (itch.io / Vercel).
- [ ] **Long-Term Parking Lot:** *Dicero*-style async semi-multiplayer (player-to-player trading via Store Counter Slots, co-op community goals, weekly seeded leaderboards).
