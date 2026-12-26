# RackBerry

**A modular, 3D-printed 1U rack shelf for Raspberry Pi. No screws to assemble it, no supports to print it.**

Everything slides, clicks or pins together;
the only metal parts are the four bolts that hold it in the rack.

![The printed shelf](pictures/shelf.png)

- Fits a 19" rack, 1U: 482.6 x 43.7 mm front, 106 mm deep
- Holds four Raspberry Pis with the original PoE HAT (not PoE+), ports facing the front: Pi 4B or Pi 3B+
- Flat label area above each Pi for 12 mm label tape

**Designed for PoE.** Each Pi gets power and network through a single Ethernet cable at the front, using a PoE HAT
and a PoE switch or injector. That's why the shelf has no openings or cable routing for USB power. HDMI and audio
aren't reachable from the front either.

## Modular by design

The shelf is built from separate ears, panels and Pi mounts that slide together. Only the mount is
specific to a Pi model, so other models can be supported by adding a new mount.

| Raspberry Pi | Mount |
|---|---|
| Pi 4B + original PoE HAT | `mount_pi4.stl`, printed and in use |
| Pi 3B+ + original PoE HAT | `mount_pi3.stl`, printed and checked |
| Pi 5 | Not made yet |

The mounts are the same size and use the same joints, so Pi 4B and Pi 3B+ mounts can be mixed in one shelf.

![Pi 3B+ mount, front and back](pictures/mount_pi3.png)

With four Pi 4B boards (green) and PoE HATs (blue) fitted:

![Front view with the Pis fitted](pictures/front.png)

## What to print

| File | Quantity | What it is |
|---|---:|---|
| `ear_l.stl` | 1 | Left rack ear |
| `ear_r.stl` | 1 | Right rack ear |
| `mount_pi4.stl` | 4 | Mount for a Pi 4B with PoE HAT |
| `mount_pi3.stl` | up to 4 | Mount for a Pi 3B+ with PoE HAT |
| `filler.stl` | 3 | Raspberry panel between the mounts |
| `bar_l.stl` | 1 | Rear bar, left half |
| `bar_r.stl` | 1 | Rear bar, right half |
| `lockpin.stl` | 24 | Locks the front joints, 3 per joint |
| `pin.stl` | 16 | Holds the Pi and HAT, 4 per Pi |
| `washer.stl` | 4 | Goes under the rack bolt heads, 1 per bolt (M6) |

Use `mount_pi4.stl` or `mount_pi3.stl` for each slot; print four mounts in total, one per Pi.
The small pins are worth printing with a spare or two. Print **both** bar halves; they are different parts.
Each half is 245 mm long, so check that both show on the plate after slicing.

## Choosing a filament for the heat

A Raspberry Pi processor can reach 80-85 °C under heavy load. The board sits on pads, so the plastic doesn't touch the processor and stays cooler than that, but a closed rack can still get warm.

| Filament | Softens at about* | Recommendation |
|---|---:|---|
| PLA | 57 °C | **Not recommended**, it can slowly sag or warp |
| PETG | 69 °C | Good for normal use with some airflow; used for the shelf in the photo |
| ABS | 87 °C | Good for warm racks |
| ASA | 100 °C | **Best choice for warm or poorly ventilated racks** |
| PC | 117 °C | Most heat resistant, but harder to print; rarely needed |

*Heat deflection temperature at 0.45 MPa, Bambu Lab figures. Other brands vary. Stay well below these
temperatures, because parts under load start to bend there.

ABS, ASA and PC need an enclosed printer and good ventilation, and they shrink more than PETG. The joints have
only been tested in PETG, so print one mount and one filler first to check the fit.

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

## Changing the design

Open `source/rack1u_pi4.scad` in OpenSCAD. It opens showing the finished shelf. Keep
`helper_not-a-part.scad` beside it; that file only contains shared shapes and must not be printed.

To export a part, set `part` to one of: `ear_l`, `ear_r`, `mount_pi4`, `mount_pi3`, `filler`, `bar_l`, `bar_r`,
`lockpin`, `pin`, `washer`. Other names in the file are old experiments or fit checks.

## Licence

(c) 2026 Marios Demetriou. Licensed under [CC BY-NC-SA 4.0](LICENSE): you may share and adapt the design
for non-commercial use, as long as you give credit and share your changes under the same licence.

Raspberry Pi is a trademark of Raspberry Pi Ltd. This is an independent project, not affiliated with or
endorsed by them.
