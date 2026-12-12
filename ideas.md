# Prototype 01 — Game Design & Development Notebook

> Living design & handoff document for **Prototype 01** (`f:\Dev\prototype-01` | GitHub: `https://github.com/duclm1312/prototype-01`).
> Updated so development can seamlessly continue in any session or environment.

---

## 1. High-Level Vision & Center of Gravity

* **Premise (3-Sentence Hook):** Humanity automated its cities, mega-marts, and defense grids with AI—then an **Alien Swarm** invaded and shattered the network. Now the planet is overrun by both **Alien Creatures** (*StarCraft / Tower Dominion* style) and **haywire/corrupted AI Robots**. You and a small crew hold out inside a **fortified Automated Mega-Mart**, repurposing its stock, drones, and security tech to survive, trade with wandering survivors, and reclaim the ruins.
* **Genre:** 2D Pixel Art Turn-Based Tactical Hex RPG + Post-Apocalyptic Outpost, Store & Bond Hub.
* **Tone & Art:** Simple, fun, scrappy/hopeful (*Persona / Disgaea* energy)—bright supermarket/neon-tech accents mixed with alien purples/greens, rather than gloomy zombie mud. **2D Pixel Art** with simple left/right-flipped sprites standing on a tilted hex board.
* **True Center of Gravity (Direction B — ~70% / ~30% Split):**
  - **~70% THE STAR — Compact Tactical Hex RPG (Night):** Turn-based tactical grid battles (~8×8 hexes, 2–3 characters per squad, 3–8 enemies) powering **both** Outpost Perimeter Defense and Branching Route Exploration encounters.
  - **~30% STRATEGIC PREP HUB — Streamlined Outpost, Store & Bonds (Day):** Fast, zero-bloat Commander View between nights (place/reinforce perimeter defenses, fill scarce Store Orders, read Intel, assign squads, build *Persona*-lite character bonds).
* **Long-Term North Star (Parking Lot):** Solo-first, structured cleanly so it can grow into *Dicero*-style **semi-multiplayer / async social play** later (player-to-player store trading via counter slots, shared wasteland community goals, weekly seeded leaderboards).

---

## 2. Player Taste Profile & Key Inspirations

| Inspiration | Role in Prototype 01 |
| :--- | :--- |
| **Persona Series** | Day Prep / Store / Relationships -> Night Combat rhythm; Bonds directly unlock combat passives & boost squad synergy. |
| **Disgaea / Octopath Traveler / Ys** | Grid tactical positioning & fun tone (*Disgaea*); visible **Speed Turn Timeline** & crisp pixel aesthetic (*Octopath*); snappy pacing. |
| **The Last Spell** | Day defense placement physically appearing on the Night battle map *(shrunk down from 60+ hordes to compact 3–8 enemy puzzles)*. |
| **Battle Brothers / DOS2** | **Tilted 2.5D Hex tabletop angle** + **Shared AP pool** paying for both movement and skills. |
| **StarCraft & Tower Dominion** | Alien swarm creatures pushing against fortified choke points and tech defenses. |
| **Civilization VI / Mini Metro** | Spatial hex layout planning, adjacency synergies, clean visual readability, stress-relieving pacing. |
| **League (ARAM) / Dicero / Monster Hunter** | Bite-sized 15–30 min sessions; adapting to semi-random intel/routes; prep -> fight -> loot -> upgrade loop; future async semi-multiplayer. |

---

## 3. Core Gameplay Mechanics (Locked In)

### A. Visual Perspective & Grid
* **Tilted / 2.5D Pointy-Top Hex Grid** (looking down from height at a tabletop diagonal angle, *Civ VI / Battle Brothers* feel—NOT steep multi-angle isometric).
* Uses simple left/right-flipped 2D pixel sprites on top of chunky 2.5D hex slabs so art stays achievable.
* **Shared Grid:** Day perimeter defense placement and Night Outpost Defense use the same hex grid so walls, traps, and turrets transfer 1-to-1.

### B. Combat Turn System (Night — Unified Engine)
* **Hybrid Speed Timeline + Shared AP (`C + B`):**
  - **Round-Based Speed Timeline:** At the start of each round, all living units (Allies, Enemies, Auto-Turrets) line up on a visible turn-order bar sorted by **`SPD`**. Speed buffs/debuffs visibly shift turn order.
  - **Shared `AP` Pool:** Each character gets a pool of **Action Points (`AP`)** per turn (buffable via stats/skills/items). `AP` pays for **both**:
    - **Movement:** `1 AP` per normal hex; higher cost (e.g., `2 AP`) to climb raised elevation tiles or cross rough terrain.
    - **Skills / Actions:** Each skill has an explicit `AP` cost (e.g., `2–3 AP`).
  - **Elevation:** Hex tiles support an `elevation` property (start simple in Milestone 1 with 1–2 raised high-ground tiles costing `2 AP` to climb for range/damage advantage).
* **Two Night Modes Sharing ONE Combat Engine:**
  1. **Defend Mode:** Turn-based hex combat directly on your reinforced Mega-Mart perimeter (gate / outside the store), where Day-built Barricades, Shock Traps, and Auto-Turrets physically exist on the grid.
  2. **Explore Mode:** Randomly generated **Branching Route Map** (Scrap/Mining nodes, Events, Caches, Enemy encounters -> small procedural hex arenas using the exact same combat engine).
* **Intel + Free Squad Splitting:**
  - An **Intel Forecast** announces incoming waves *and* high-loot exploration windows.
  - Every night, the player freely assigns characters to **Defending** and **Exploring** squads.
  - **The Main Character manually leads ONE squad** (you play that tactical mode); **the other squad auto-resolves** using stats, gear, relationships, and Day-built defenses.

### C. Day Phase (~30% — Streamlined Strategic Prep Hub)
* **Outpost & Gate Layout:** Compact hex layout around the Mega-Mart entrance to place/upgrade economy modules and perimeter defenses (Barricades, Shock Traps, Auto-Turrets).
* **Store Management (Strategic Resource Engine):**
  - **Milestone 1 Core (`C + A`):** **2–3 Daily Orders** from travelers/factions built on **4–5 shared scarce resources** (e.g., *Rations, Med-Gels, Power Cells, Scrap*, + *Credits*). Because the exact same resources fuel the Outpost, Squad, and Store, every order is a real *trade vs. keep* dilemma.
  - **Milestone 2 Layer (Lightweight `B`):** **2–3 expandable Store Counter Slots** + 1 simple daily Market Demand tag for surplus loot *(also doubles as the future async player-to-player trade stall)*.
* **Characters & Relationships (*Persona*-lite):** Squad assignments, pairings, and store orders raise **Bond Ranks**, unlocking combat passives and stronger auto-resolve odds.

---

## 4. Character Sheet / Stat Schema *(In Progress — Next Decision!)*

*Goal: Define one complete, reusable Character Sheet template upfront so Combat, UI, Day Hub, and Auto-Resolve share a single clean schema from day one, then tweak values iteratively.*

### Current Draft Under Review *(Not Finalized Yet)*
* **6 Core Stats:**
  | Stat | Combat Role | Day / Auto-Resolve Role |
  | :--- | :--- | :--- |
  | **`HP`** | Health before KO | Survivability on auto-resolved runs |
  | **`AP`** | Shared pool for movement (`1–2 AP`/hex) & skills | Actions / tactical flexibility per turn |
  | **`SPD`** | Turn Order Timeline position | Scouting / extraction odds |
  | **`ATK`** | Weapon & direct combat skill damage | Combat power on auto-resolve |
  | **`DEF`** | Flat damage reduction (`Damage - DEF`, min 1) | Reduces damage on raids/defense |
  | **`TEC`** | Healing, shields, traps/turrets, bot hacking | Repair, crafting & store-tech utility |
* **Identity & Growth Blocks:**
  - **Profile:** `Name`, `Role`, `Level / XP`
  - **Passive Trait (1):** Unique playstyle rule
  - **Skills (2–4):** `AP Cost`, `Range`, `Scaling (ATK/TEC)`, `Effect` *(damage, knockback, speed debuff, shield, etc.)*
  - **Gear Slots (3):** `Weapon`, `Armor`, `Gadget` *(wired on schema early, populated gradually)*
  - **Bond Rank (1–5):** *Persona*-lite relationship tier
* **Open Question to Decide Next:** Confirm or customize this stat sheet (e.g., whether to add/change `MP/Energy`, `Crit %`, `Accuracy/Dodge`, or a Store/Charm stat).

---

## 5. Tech Stack & Current Project State

* **Engine:** **Godot 4.7.2 (Standard / GDScript)** — installed at `F:\Setup\Godot`.
* **Project Config (`project.godot`):** `config_version=5`, `1280×720` (`canvas_items` / `keep`), **Nearest** default texture filtering (crisp pixel art), **GL Compatibility** renderer (ready for PC + Web/Vercel/itch.io demos; note: keep Thread Support OFF on Web export to avoid header issues).
* **Repo Structure:**
  - `project.godot` & `icon.svg` — Configured Godot 4.7.2 project (verified running cleanly with 0 errors/warnings).
  - `scenes/main.tscn` — Minimal root `Node2D` scene pointing to `scripts/main.gd`.
  - `scripts/main.gd` — **Working 8×8 Tilted 2.5D Pointy-Top Hex Grid prototype**:
    - Odd-r offset ↔ axial coordinate math, accurate mouse-to-hex cube rounding, hex distance helper.
    - Chunky 2.5D hex tile slabs drawn back-to-front, red spawn row (row 0), teal Mega-Mart gate row (row 7), 2-hex range highlight, and clickable blue standee placeholder unit.
  - `data/` & `assets/` — Starter folders ready for data schemas and pixel art.
  - `.gitignore` — Covers OS/editor files, Node/Web, and Godot `.godot/` cache (keeps `.import` and `.uid` tracked).

---

## 6. Roadmap & Immediate Next Steps

### Completed
- [x] **Design Alignment:** Locked Direction B (70% Tactical Hex RPG / 30% Mega-Mart Store & Outpost Hub), World Theme (Mega-Mart + Post-AI + Alien Swarm), Tilted 2.5D Hex Grid, and Speed Timeline + Shared AP combat.
- [x] **GitHub Repo:** Initialized & connected `https://github.com/duclm1312/prototype-01` (`main`).
- [x] **Milestone 0 (Engine Setup):** Installed Godot 4.7.2, verified running cleanly, upgraded starter scene to an interactive **8×8 2.5D Tilted Hex Grid**.

### Next Up — Milestone 1 (Tiny Playable Vertical Slice)
- [ ] **Step 1 (Right Here!):** Finalize the **Character Sheet / Stat Schema** (Section 4) and implement reusable data classes (`UnitData`, `SkillData`, `DefenseData`) in Godot.
- [ ] **Step 2:** Define the **3 Starter Characters** (MC + 2 allies), **3 Starter Enemies** (Alien Swarmer, Alien Spitter, Rogue Security Bot), and **3 Starter Defenses** (Barricade, Shock Trap, Auto-Turret).
- [ ] **Step 3:** Build **Playable Night Defense Battle** on the 8×8 2.5D Hex Grid: visible **Speed Turn Timeline**, **Shared AP** movement (with 1–2 raised elevation tiles costing `2 AP`) & skills, basic enemy AI, defenses acting/blocking, and win/lose conditions.
- [ ] **Step 4:** Add a **Minimal Day Hub Screen** between nights (spend loot to place/upgrade a perimeter defense + complete 1–2 scarce Daily Store Orders -> start next Night).

### Later Milestones
- [ ] **Milestone 2:** Branching Route Exploration Map + procedural hex arenas (reusing the exact same combat engine) + Squad Splitting & Auto-Resolve + Intel Forecast + Bond Ranks + lightweight Store Counter Slots (2–3 slots + daily demand tag).
- [ ] **Milestone 3:** Content expansion (more characters, Alien/Bot/Bio-Mech enemies, skills, relationship vignettes) + Pixel Art & Audio polish + Web demo export (itch.io / Vercel).
- [ ] **Long-Term Parking Lot:** *Dicero*-style async semi-multiplayer (player-to-player trading via Store Counter Slots, co-op community goals, weekly seeded leaderboards).
