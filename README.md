# RackBerry

**A modular, 3D-printed 1U rack shelf for Raspberry Pi. No screws to assemble it, no supports to print it.**

Everything slides, clicks or pins together;
the only metal parts are the four bolts that hold it in the rack.

![The printed shelf](pictures/shelf.png)

- Fits a 19" rack, 1U: 482.6 x 43.7 mm front, 106 mm deep
- Holds four Raspberry Pi 4B boards with the original PoE HAT (not PoE+), ports facing the front
- Flat label area above each Pi for 12 mm label tape

## Modular by design

The shelf is built from separate ears, panels and Pi mounts that slide together. Only the mount is
specific to a Pi model, so other models can be supported by adding a new mount.

| Raspberry Pi | Mount |
|---|---|
| Pi 4B + original PoE HAT | `mount_pi4.stl`, printed and in use |
| Pi 3B / 3B+ | Not made yet |
| Pi 5 | Not made yet |

With four Pi 4B boards (green) and PoE HATs (blue) fitted:

![Front view with the Pis fitted](pictures/front.png)

## What to print

| File | Quantity | What it is |
|---|---:|---|
| `ear_l.stl` | 1 | Left rack ear |
| `ear_r.stl` | 1 | Right rack ear |
| `mount_pi4.stl` | 4 | Mount for a Pi 4B with PoE HAT |
| `filler.stl` | 3 | Raspberry panel between the mounts |
| `bar_l.stl` | 1 | Rear bar, left half |
| `bar_r.stl` | 1 | Rear bar, right half |
| `lockpin.stl` | 24 | Locks the front joints, 3 per joint |
| `pin.stl` | 16 | Holds the Pi and HAT, 4 per Pi |
| `washer.stl` | 4 | Goes under the rack bolt heads, 1 per bolt (M6) |

The small pins are worth printing with a spare or two. Print **both** bar halves; they are different parts.
Each half is 245 mm long, so check that both show on the plate after slicing.

## Print settings

| Setting | Value |
|---|---|
| Printer | Bambu Lab P2S, 0.4 mm nozzle |
| Filament | PETG Basic, black |
| Profile | 0.20 mm Standard |
| Plate | Textured PEI |
| Brim | **None** |
| Supports | None |
| Orientation | As the files open; do not rotate onto another face |

Let the plate cool fully before removing parts. PETG grips textured PEI hard while warm.

## Assembly

![Exploded view from the back](pictures/exploded.png)

1. **Lay out the shelf**, left to right:
   ear, mount, filler, mount, filler, mount, filler, mount, ear.
2. **Join it.** Stand the ears and fillers on a flat surface and lower the mounts onto them from
   above. Both the front and rear joints slide together.
3. **Lock the front joints.** From behind the front panel, push 3 lock pins forward into each of the 8 joints.
4. **Fit each Pi.** Put the ports into the front openings, then lower the board onto its four pads.
   Plug in the HAT, then push 4 Pi pins down through the HAT, Pi and mount until they snap.
5. **Join the rear bar.** On a table, clear any loose strands from the joint, then slide the two
   halves straight together, without twisting, until they click.
6. **Fit the rear bar.** Press the joined bar down onto the ridge along the back.
7. **Bolt the ears to the rack** with four M6 bolts, a printed washer under each head, bevelled side
   facing out. The washers are plastic, so tighten gently.

![Back](pictures/back.png)

### Taking it apart

- **Rear bar:** lift the whole bar off the ridge. Leave the halves joined; the tongues are thin and
  can snap if the joint is pulled or twisted.
- **Pi pins:** squeeze the split tip under the floor and push it back up.
- **Shelf:** pull out the lock pins, then lift the mounts off the ears and fillers.

## Good to know

- There are no pins at the back. The bar holds it.
- The front openings are shaped for the Pi 4B. A Pi 3 has its ports in a different order.
- To make the rear bar joint tighter or looser, change `cy`, `cz`, `lg` (gaps) and `bh` (click bump) in
  the source file.
- The rack slots are 10 x 7 mm. The washers are 12 mm wide and 2 mm thick with a 6.4 mm hole; for M5
  bolts set `wsB=5.4` in the source file. Keep them under 12.7 mm wide or they stick out past the ear.

## Changing the design

Open `source/rack1u_pi4.scad` in OpenSCAD. It opens showing the finished shelf. Keep
`helper_not-a-part.scad` beside it; that file only contains shared shapes and must not be printed.

To export a part, set `part` to one of: `ear_l`, `ear_r`, `mount_pi4`, `filler`, `bar_l`, `bar_r`,
`lockpin`, `pin`, `washer`. Other names in the file are old experiments or fit checks.

## Licence

(c) 2026 Marios Demetriou. Licensed under [CC BY-NC-SA 4.0](LICENSE): you may share and adapt the design
for non-commercial use, as long as you give credit and share your changes under the same licence.

Raspberry Pi is a trademark of Raspberry Pi Ltd. This is an independent project, not affiliated with or
endorsed by them.
