# Prototype 01 — Game Ideas & Notebook

> A living notebook to capture sparks, organize design thoughts, and shape our first playable prototype. Nothing here is set in stone!

---

## 1. Raw Brain Dump (Sparks & "What Ifs")
*Drop any unfiltered ideas, cool moments, mechanics, or random thoughts here before worrying about where they fit.*

- **Origin Spark:** Standing in a supermarket fantasizing about surviving an apocalypse and figuring out how long the store's stock would last—*without* doing cliché zombies!
- **World Hook:** **Fortified Automated Mega-Mart** in a **Post-AI + Alien-Invaded** world!
- Blends the **Day/Night rhythm of *Persona*** (relationships, prepping, town life -> combat) with **grid-based Tactical RPG combat (*Disgaea* / compact *The Last Spell*)** and a **post-apocalyptic Store & Outpost hub**.
- **2D Pixel Art** aesthetic—bright, readable, scrappy/fun rather than bleak/muddy.

---

## 2. Inspirations & Player Taste Profile

### Favorite & Habitual Games
| Game | Habit / Role | Key Design Takeaways (Why It Works) |
| :--- | :--- | :--- |
| **Persona Series** | Avid JRPG favorite | Iconic **Day Prep / Relationships -> Combat** loop; social bonds directly power up squad abilities & combat synergies. |
| **Disgaea / Octopath Traveler / Ys** | Avid JRPG favorites | Grid tactical RPG positioning & fun tone (*Disgaea*); crisp strategic turn-based mechanics & pixel aesthetic (*Octopath*); snappy adventure pacing. |
| **The Last Spell** *(Key Structural Ref)* | Combat/Loop inspiration | **Day:** Reinforce town/gate layout & prep. **Night:** Turn-based tactical grid combat where your Day-built defenses physically matter on the map. |
| **StarCraft & Tower Dominion** | Enemy/World inspiration | Distinct alien swarm creatures (*Zerg / Artronids*) pushing against fortified choke points and tech defenses. |
| **League of Legends (ARAM)** | Almost daily habit | Fast jump-in sessions; adapting strategy to semi-random setups; tactical positioning & team synergy. |
| **Civilization Series (esp. Civ VI)** | Longtime favorite *(VI > V & VII)* | Spatial tile planning, adjacency bonuses, and interlocking resource decisions. |
| **Mini Metro** | Frequent stress reliever | Clean minimalist readability; gentle strategic escalation. |
| **Dicero** *(Mobile)* | Daily habit | Bite-sized sessions; pixel art; build synergies; **solo play with async/semi-multiplayer social layers**. |
| **Monster Hunter (mostly Wilds)** | Loved, less time now | Satisfying prep -> hunt -> loot -> upgrade loop *(respect the player's time!)*. |

### Your "Design DNA"
1. **Tactical turn-based strategy over reflexes:** Grid positioning, skills, synergies, and smart preparation.
2. **Spatial puzzles:** Layout/placement matters (reinforcing the outpost perimeter + tactical grid positioning).
3. **Meaningful Day/Night rhythm:** Prep, trade, and bond by Day; test your build and haul back loot by Night.
4. **Respecting time:** Compact, punchy sessions playable in 15–30 minutes.

---

## 3. World, Aesthetic & Setting (Locked In!)
* **The Premise (3-Sentence Setup):** Humanity automated its cities, mega-marts, and defense grids with AI—then an **Alien Swarm** invaded and shattered the network. Now the planet is overrun by both **alien creatures** (*StarCraft / Tower Dominion* style) and **haywire/corrupted AI robots**. You and a small crew hold out inside a **fortified Automated Mega-Mart**, repurposing its stock, drones, and security tech to survive, trade with wandering survivors, and reclaim the ruins.
* **Why This Mashup Works:**
  - **Supermarket / Mega-Mart Hub:** Instantly explains why your base has a Store, scarce supplies (Rations, Med-Gels, Power Cells, Scrap/Tech), security shutters, and automated turrets!
  - **Two Distinct Enemy Factions:** Fast/swarming **Alien Creatures** + armored/ranged **Rogue AI Bots** *(and later: corrupted Bio-Mech hybrids!)* give crisp tactical variety and clean pixel-art silhouettes.
  - **Tone:** Fun, scrappy, slightly quirky (*Persona / Disgaea* energy)—bright supermarket/neon-tech accents mixed with alien purples/greens, rather than grimdark mud.
* **Guardrail:** Keep lore lightweight at first! Let the visual vibe, character banter, and enemy types carry the world before writing heavy story scripts.

---

## 4. Market Research: Where This Sits

**Core positioning:** **"Compact *The Last Spell* meets *Persona*-style Post-Apoc Mega-Mart Hub (Aliens + Rogue AI)."**
- **The Last Spell:** Shares Day defense-building -> Night tactical grid combat, *but* is grimdark fantasy with 60+ enemy hordes, no storefront economy, no branching exploration, and minimal character bonds.
- **Darkest Dungeon / Into the Breach:** Great compact tactical runs, *but* lack the storefront resource trade-offs and outpost perimeter building.
- **Dustland Delivery / My Time at Sandrock / Moonlighter:** Post-apoc trading or cozy shopkeeping, *but* without grid-based tactical RPG combat.

---

## 5. The Core Concept (Direction B: 70% Tactical RPG / 30% Prep Hub)

* **THE STAR (~70% of playtime & dev focus) — Compact Tactical Grid RPG (Night):** Turn-based tactical grid battles (**~8×8 to 10×10** grid, **2–3 characters**, **3–8 enemies**) used for **both** defending your reinforced Mega-Mart perimeter and clearing encounters on branching wasteland expeditions.
* **THE STRATEGIC PREP HUB (~30% of playtime — Streamlined!) — Outpost, Store & Bonds (Day):** Crisp Commander View between nights:
  - **Intel Forecast:** Previews incoming waves (alien swarm / rogue bot raid) and bonus-loot exploration windows.
  - **Outpost & Perimeter Layout:** Compact grid around the Mega-Mart entrance/loading bay to place economy/crafting modules and defenses (barricades, shock traps, auto-turrets).
  - **Store Management (Strategic Resource Engine):**
    - *Milestone 1 Core (C + A):* **2–3 Daily Orders** from survivors/traders using **4–5 shared scarce resources** (e.g., *Rations, Med-Gels, Power Cells, Scrap*, + *Credits*)—every trade is a real *sell vs. keep* choice.
    - *Milestone 2 Layer (Lightweight B):* **2–3 expandable Store Counter Slots** + 1 daily Market Demand tag for surplus loot *(also doubles cleanly as a future async player-to-player trade stall)*.
  - **Squad Assignment & Bonds (*Persona*-lite):** Named characters (survivors + maybe a friendly reprogrammed store bot!) with distinct traits and skills. You assign Defend vs. Explore squads (**MC manually leads one; the other auto-resolves**). Pairings, orders, and quick Day interactions raise **Bonds**, unlocking combat passives and stronger auto-resolve odds.

---

## 6. Scope Keeper (Protecting Our First Game!)

### Staged Milestone Plan (Combat-First Vertical Slice!)
Since **Tactical Grid Combat** is the 70% Star, prove it feels fun *first*:
- [x] **Milestone 0 (Engine Setup):** Install Godot 4.7.2 (Standard / GDScript), scaffold `project.godot` (pixel-art crisp filtering + Compatibility renderer for Web/PC demos), and verify running the 8×8 test grid scene.
- [ ] **Milestone 1 (Tiny Playable Core):**
  - **1 Compact Tactical Grid Map (8×8 or 10×10):** Mega-Mart entrance perimeter defense with **3 starter characters** (MC + 2 allies, 1 trait & 2–3 skills each), **2–3 placeable defenses** (e.g., Barricade, Shock Trap, Auto-Turret), and **3 starter enemies** (e.g., 1 Alien Swarmer, 1 Alien Spitter, 1 Rogue Security Bot).
  - **Minimal Day Hub Screen:** Spend battle loot on placing/upgrading a defense tile + completing 1–2 Daily Store Orders -> start next Night.
- [ ] **Milestone 2 (Add Exploration, Squad Split & Bonds):**
  - Add the **Branching Route Map** + small procedural tactical arenas (reusing Milestone 1's exact combat engine).
  - Add **Squad Assignment + Auto-Resolve** + **Intel Forecast** + **Bond levels** giving combat/auto-resolve perks + lightweight **Store Counter Slots**.
- [ ] **Milestone 3 (Content & Pixel Art Polish):** More characters, Alien/Bot/Bio-Mech enemies, skills, outpost modules, relationship vignettes, audio, and pixel art polish.

### Parking Lot / Long-Term North Star Ideas
- **Semi-Multiplayer / Async Social Layer (*Dicero*-style):** Solo core game + future online hooks to co-op (player-to-player trading via Store Counter Slots, shared wasteland boss/supply goals), compete (weekly seeded expedition/defense leaderboards), and interact asynchronously.
- Larger character roster, deep multi-faction storylines, complex romance/quest trees.

---

## 7. Open Questions & Decisions
### Next Up (Milestone 1 Design Details)
- Define the exact **3 starter characters** (names, traits, 2–3 skills), **3 starter enemies**, and **3 starter defenses** once Godot is up and running.

### Decided So Far
- Personal indie project focused on learning by building.
- **Tech Stack:** **Godot 4 (Standard / GDScript)** with Compatibility renderer (ready for PC + Web/Vercel/itch.io demos) and crisp pixel-art scaling.
- **Version Control:** GitHub repo at `https://github.com/duclm1312/prototype-01`.
- **World & Theme:** **Fortified Automated Mega-Mart** in a **Post-AI + Alien-Invaded** apocalypse (*StarCraft / Tower Dominion* alien creatures + haywire/corrupted AI robots; bright, fun 2D Pixel Art tone).
- **Center of Gravity (Direction B):** **~70% Compact Turn-Based Tactical Grid RPG** (Night) + **~30% Streamlined Outpost, Store & Bonds Prep Hub** (Day).
- **Unified Combat Engine:** One tactical grid system (compact *The Last Spell* / *Disgaea* feel) powers both **Outpost Perimeter Defense** and **Branching Route Exploration** battles.
- **Intel + Squad Splitting:** Intel previews waves & bonus-loot windows; player freely assigns squads; **MC manually leads one squad while the other auto-resolves**.
- **Store Strategy:** Daily Orders & Reputation on 4–5 shared scarce resources first; lightweight 2–3 Counter Slots + daily demand added in Milestone 2.
- **Relationships (*Persona*-lite):** Bonds built via squad pairings and store/day choices directly buff combat & auto-resolve.
- **Long-term North Star:** Solo-first, structured to support *Dicero*-style **semi-multiplayer** later.
