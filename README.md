# Pipe Raycast Fix — Farming Simulator 25

[![Version](https://img.shields.io/badge/version-1.0.0.0-orange?style=for-the-badge&logo=github)](https://github.com/exekx/FS25_PipeRaycastFix)
[![FS25](https://img.shields.io/badge/FS25-Compatible-blue?style=for-the-badge&logo=farming-simulator)](https://www.farming-simulator.com/)
[![Multiplayer](https://img.shields.io/badge/Multiplayer-Supported-brightgreen?style=for-the-badge&logo=users)](https://github.com/exekx/FS25_PipeRaycastFix)
[![License](https://img.shields.io/badge/License-GPLv3-blue?style=for-the-badge&logo=gnu)](LICENSE)
[![Discord](https://img.shields.io/discord/1479017497209471036?color=7289da&label=Discord&logo=discord&style=for-the-badge)](https://discord.gg/Dc2CvZJqU4)

> **"Stop fighting stubborn unloading pipes — unload reliably into tall trailers and on any slope."**

---

## 📥 Official Download & Links

- 🌐 **More Mods by Author:** **[kingmods.net by exekx](https://www.kingmods.net/en/profile/exekx?tab=mods)**
- 💬 **Community & Support:** [Discord Server](https://discord.gg/Dc2CvZJqU4)
- 🐛 **Bugs & Suggestions:** [GitHub Issues](https://github.com/exekx/FS25_PipeRaycastFix/issues)
- 🌾 **Related Mod:** [Realistic Harvesting](https://github.com/exekx/FS25_RealisticHarvesting)

---

## 🔧 Part I: Mod Overview — What & Why?

### The Problem in Vanilla FS25
In Farming Simulator 25, combines, harvesters, and auger wagons detect a trailer beneath their unloading pipe using an invisible downward ray (**raycast**) that searches for the trailer's fill trigger (`exactFillRootNode`).

In base FS25, two things frequently break unloading:
1. **Low raycast origin:** The ray starts right at the spout tip. If the spout hangs slightly inside or **below** a tall trailer's rim, the ray starts *underneath* the fill trigger and misses it completely — refusing to start unloading.
2. **Tilted raycast direction:** When a vehicle or pipe tilts on a slope or uneven field, a local-space ray shoots off at an angle instead of straight down, losing detection of the trailer box.

### The Pipe Raycast Fix Solution
**Pipe Raycast Fix** hooks `Dischargeable.onPostLoad` and automatically fixes both issues once when each vehicle loads — no XML edits, no menus, no keybinds, and zero FPS overhead:
1. **Raises `dischargeNode.raycast.yOffset` to at least `1.5 m` above the spout** so the detection ray always enters tall trailers from above the rim.
2. **Compensates `dischargeNode.maxDistance`** by the exact same delta (`1.5 - curOffset`), so effective downward unloading reach is never reduced.
3. **Forces straight vertical world `-Y` raycast direction (`useWorldNegYDirection = true`)** so slopes, banks, and vehicle tilt never deflect detection away from the trailer.

![Without Mod vs With Mod Comparison](docs/images/03_comparison_without_vs_with_mod.png)
*Side-by-side comparison: left — vanilla FS25 refuses to unload when the spout hangs below the tall trailer rim; right — with Pipe Raycast Fix, unloading starts cleanly.*

| Without Mod (Vanilla FS25) | With Mod (Pipe Raycast Fix) |
|:---:|:---:|
| [<img src="docs/images/02_without_mod.png" width="440" alt="Without Mod — Unloading Blocked" />](docs/images/02_without_mod.png) | [<img src="docs/images/01_with_mod.png" width="440" alt="With Mod — Unloading Works" />](docs/images/01_with_mod.png) |
| *Spout sits below rim — raycast misses the fill trigger.* | *`yOffset ≥ 1.5 m` & vertical `-Y` raycast — unloading works.* |

---

### 🚜 Where & Why You Need It (Real Gameplay Examples)

1. **Auger wagons unloading into tall semi-trailers & grain trucks:** An auger wagon (such as the *Elmer's HaulMaster*) unloading into a tall high-sided tipper when the spout hangs slightly below the top rim — blocked in vanilla FS25, smooth with this mod.
2. **Older or smaller combines with modern high-sided trailers:** Makes lower unloading pipes reliably fill tall trailers (*Krampe*, *Annaburger*, *Lode King*, *Wilson*, and tall modded tippers).
3. **Slopes, hills, and uneven field edges:** Prevents unloading from cutting out when the combine or grain cart sits lower than the trailer or leans on a bank or ditch edge.
4. **Unloading on the go:** Eliminates frustrating stop-start interruptions when bouncing over uneven terrain while driving alongside a combine.
5. **Modded harvesters & multi-node pipes:** Automatically fixes vanilla, DLC, and modded combines, forage/root harvesters, and auger wagons (including multi-position pipes via `dischargeNodeMapping`) without manually editing a single XML file.

---

### 🌟 Key Feature Highlights (v1.0.0.0)

- **Raised Raycast Origin (`yOffset ≥ 1.5 m`):** Lifts low discharge raycast start offsets so tall trailer rims never block trigger detection.
- **Compensated Unloading Reach (`maxDistance`):** Extends `maxDistance` by the exact offset delta (`1.5 - curOffset`), preserving full effective depth below the spout.
- **Vertical World `-Y` Direction:** Forces `useWorldNegYDirection = true` so hills, banks, and tilted machines never deflect the detection ray away from the trailer.
- **Multi-Node Pipe Support:** Processes both `specPipe.dischargeNodeIndex` and every mapped index inside `specPipe.dischargeNodeMapping`.
- **Universal Vehicle Coverage:** Works automatically across vanilla, DLC, and modded vehicles equipped with `spec_pipe` and `spec_dischargeable`.
- **Zero Overhead & Zero Config:** Runs once per vehicle during post-load — no `update()` loop, no menus, no keybinds, and no savegame data written.
- **Full Multiplayer Support:** Works cleanly in both singleplayer and multiplayer (`<multiplayer supported="true" />`).

<img src="docs/images/icon_FS25_PipeRaycastFix.png" width="220" alt="Pipe Raycast Fix Icon" />

---

## ⚙️ Part II: How It Works (Technical Reference)

On `Dischargeable.onPostLoad`, `PipeRaycastFix.applyToVehicle(vehicle)` checks every discharge node referenced by `spec_pipe` and applies the following adjustments only when needed:

| Field / Hook | Behavior |
|:---|:---|
| **Hook Point** | `Utils.appendedFunction(Dischargeable.onPostLoad, PipeRaycastFix.applyToVehicle)` |
| **Target Specializations** | Requires both `vehicle.spec_pipe` and `vehicle.spec_dischargeable` |
| **Target Nodes** | `specPipe.dischargeNodeIndex` and all numeric entries in `specPipe.dischargeNodeMapping` |
| **`raycast.yOffset`** | Raised to `1.5` m (`PipeRaycastFix.MIN_Y_OFFSET`) if currently `< 1.5` |
| **`dischargeNode.maxDistance`** | Increased by `delta = 1.5 - curOffset` (base fallback `10`) whenever `yOffset` is raised |
| **`raycast.useWorldNegYDirection`** | Set to `true` if not already enabled |
| **Diagnostics Log** | Emits `Logging.devInfo` entry: `[PipeRaycastFix] Adjusted pipe raycast for '<vehicle>' (node=..., yOffset=..., maxDist=...)` |

> Nodes that already satisfy `yOffset >= 1.5` and `useWorldNegYDirection == true` are left untouched.

---

## 🔗 Part III: Compatibility, Multiplayer & Performance

- **Vanilla, DLC & Modded Vehicles:** Automatically covers combines, forage harvesters, root harvesters, auger wagons, and any custom vehicle using FS25's standard `Pipe` + `Dischargeable` specializations.
- **Multiplayer Ready:** Safe and deterministic across all clients and servers.
- **Save-Safe:** Writes nothing to your savegame XML; can be added or removed mid-save at any time.
- **Zero FPS Impact:** No per-frame callbacks or polling loops — executes solely once per vehicle load.

---

## ❓ Frequently Asked Questions (FAQ)

**Q: Does this fix unloading into tall modded grain trailers and tippers?**  
Yes. Raising `raycast.yOffset` to at least `1.5 m` ensures the raycast starts above the rim of tall trailers even when the spout itself hangs slightly inside or below the sides.

**Q: Does raising `yOffset` reduce how far below the spout a trailer can be detected?**  
No. Whenever `yOffset` is raised, `dischargeNode.maxDistance` is automatically increased by the exact same `delta`, preserving the original effective reach below the spout.

**Q: Why does unloading sometimes fail on slopes or uneven fields?**  
In vanilla FS25, a raycast without `useWorldNegYDirection = true` tilts with the vehicle or pipe, which can miss the trailer's fill trigger. Enabling vertical world `-Y` fixes that.

**Q: Do I need to configure anything or edit vehicle XML files?**  
No. Install the zip in your `mods` folder and activate it — every compatible vanilla, DLC, and modded vehicle is handled automatically on load.

**Q: Is it safe to add or remove on an existing savegame?**  
Yes. The mod does not persist any data into savegames.

**Q: Does it affect FPS or work in multiplayer?**  
It has zero runtime/FPS impact (runs only once per vehicle load) and fully supports multiplayer.

---

## 💾 Installation

1. Download `FS25_PipeRaycastFix.zip` from **[kingmods.net](https://www.kingmods.net/en/profile/exekx?tab=mods)**.
2. Place `FS25_PipeRaycastFix.zip` into your `mods` folder (`Documents/My Games/FarmingSimulator2025/mods/`).
3. Enable the mod in the FS25 Mod selection screen.

---

## 👥 Credits & Support

**Created by:** exekx

- 🌐 **Author Profile:** [kingmods.net](https://www.kingmods.net/en/profile/exekx?tab=mods)
- 💬 **Community & Support:** [Discord Server](https://discord.gg/Dc2CvZJqU4)
- 🐛 **Bugs & Suggestions:** [GitHub Issues](https://github.com/exekx/FS25_PipeRaycastFix/issues)

---

### ☕ Support Ongoing Development
If you find this fix helpful and want to support further FS25 modding:

[![Support me on Ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/exekx)

---

<div align="center">

**Made with ❤️ for the FS25 Community**

</div>
