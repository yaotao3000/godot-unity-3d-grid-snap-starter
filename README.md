# godot-unity-3d-grid-snap-starter

Build a corner on a 2 m grid, then turn a wall four times without moving its feet. One world unit equals one meter. Y points up. The scene uses three plain procedural meshes and a box pillar. All files here are covered by the [MIT license](LICENSE).

## Try it in Godot 4.7.1

Open `godot4/project.godot` and press **F5**. The starter shows an arch, a return wall, three posts and nine floor tiles. Point at a grid intersection to move the ghost.

| Input | Action |
| --- | --- |
| 1 / 2 / 3 / 4 | Wall / floor / arch / pillar |
| R | Turn 90° around Y |
| Left click | Place a green preview |
| Right click | Undo the last placement, including the example pieces |

Try finishing the open side. Choose **1**, press **R** once and point halfway between the two right-hand floor corners, at **(2, 0, 0)**. Place the wall, then choose **4** and cap the free end at **(2, 0, 2)**. A red ghost means another footprint blocks placement. Floors use a separate layer. The test uses rectangular bounds, so the opening in an arch still counts as occupied.

For a local startup check, run `godot --headless --path godot4 --quit-after 3` from this folder.

## Try it in Unity

Copy `unity/SmallHoursGridSnap3D.cs` anywhere under **Assets** outside an Editor folder. Add it to an empty GameObject at unit scale. Keep the parent unrotated and unscaled for this exercise. Make a Cube its child, set local scale to **(3.6, 3, 0.24)** and local position to **(0, 1.5, 0)**. This puts the parent origin at the bottom center.

Move the parent to **(3.3, 1, −2.2)**. Use **Snap to 2 m grid** from the component menu. Expect **(4, 0, −2)**. Choose **Turn 90 degrees on grid** four times. Its position should stay constant. Undo works in Edit Mode.

At runtime call `placer.Place(hit.point, step)` with a ground raycast hit and an integer turn count. The helper sets a world pose. Your game supplies input, preview and collision checks. The Godot fixtures live in `godot4/meshes/` if your Unity project already supports glTF. The cube exercise has no importer dependency.

## Why it fits

**1 · Plant the pivot.** With the mesh in its upright local orientation, compute the point

```text
base = ((x_min + x_max) / 2, y_min, (z_min + z_max) / 2)
new_vertex = old_vertex - base
```

This puts the bottom center at **(0, 0, 0)** and leaves **y_min = 0**. In an arch the origin can sit in empty space. A mid-height origin sinks half the wall when placed at Y = 0. An offset in X or Z makes its midpoint orbit as you turn. Rotate the centered root, leaving its position alone. Use the structural footprint for asymmetric decorations.

**2 · Snap the anchor.** Divide each horizontal coordinate by 2, round to a cell, then multiply by 2. A floor tile spans one cell. Our wall bay spans two. Increment a turn counter modulo four and calculate the angle from that count.

```gdscript
position = Vector3(snappedf(p.x, 2.0), 0.0, snappedf(p.z, 2.0))
rotation.y = deg_to_rad(step * 90)
```

```csharp
var point = new Vector3(Mathf.Round(pos.x / 2f) * 2f, 0f,
                        Mathf.Round(pos.z / 2f) * 2f);
var heading = Quaternion.Euler(0f, (step % 4) * 90f, 0f);
```

Exactly halfway between cells, Godot rounds toward positive infinity and Unity rounds to even. At +1 m they give +2 m and 0 m respectively. For a shared map, save integer cell indices or use `Mathf.Floor(x / 2f + 0.5f) * 2f` on both Unity axes to match Godot. The demo assumes a flat ground plane. Floor meshes start at −0.12 m so their tops meet Y = 0.

**3 · Give the corner one owner.** Two coplanar visible faces can tie in the depth buffer and flicker as the view changes. The example uses a 0.4 m square pillar at a grid point. Each 4 m bay leaves 0.2 m at each end, so the wall or arch mesh is 3.6 m wide. For a bay centered at X = 0, its ends are at ±1.8 and the pillar centers are at ±2. Repeat along Z for the perpendicular wall. Both runs stop against the same post.

Remove duplicate faces. Bevel exposed edges for highlights. For a thin decorative overlay, try **0.002 m** along the face normal, then test the farthest viewing distance. Depth precision varies with distance and camera settings. Keep structural anchors on the grid.

---

Crafted by Small Hours · https://small-hours-assets.vercel.app/

## Small Hours 0% AI 3D & Free Indie Game Assets

Explore our **100% procedural, 0% AI stylized 3D worlds** (clean 2 m modular snap grid, 2K PBR) and **15 playable browser demos**:

- **Free $0 3D Starter on Fab**: [Free Sci-Fi Space Station Starter (12 Modular 3D Assets)](https://www.fab.com/listings/3a322bdc-cebf-4e52-8cbf-374d85d9b03e)
- **Stylized 3D Worlds ($14.99–$16.99 on Fab)**: [Small Hours on Fab](https://www.fab.com/sellers/Small%20Hours) — [Medieval Dungeon & Tavern](https://small-hours-assets.vercel.app/medieval-dungeon-tavern) · [Gothic Cathedral & Manor](https://small-hours-assets.vercel.app/gothic-cathedral-manor) · [Pirate Harbor & Ships](https://small-hours-assets.vercel.app/pirate-harbor-ships) · [24 RPG Characters & Minis](https://small-hours-assets.vercel.app/rpg-characters-minis)
- **Technical Guides**:
  - [How to Snap 2m Modular 3D Assets in Godot 4 & Blender](https://small-hours-assets.vercel.app/guides/godot-4-modular-3d-grid-snapping)
  - [Importing Stylized 3D Modular Kits into Unity URP (2K PBR)](https://small-hours-assets.vercel.app/guides/unity-urp-glb-fbx-import-2k-pbr)
  - [Free 0% AI Stylized 3D Assets & Playable RPG UI Directory](https://small-hours-assets.vercel.app/guides/zero-ai-stylized-3d-game-assets-free)
- **Playable RPG UI & Icons (itch.io)**: [15 Free Browser Demos](https://small-hours-assets.vercel.app/playground) · [5-Pack Complete RPG & UI Bundle ($19.99, Save 64%)](https://itch.io/s/236918/small-hours-complete-rpg-ui-creator-bundle-5-packs)
