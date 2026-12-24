# The Ascend icon

Four shapes, each in six colours. The user picks both in Settings, Appearance. The default is the dome in black.

| Shape | Meaning |
|---|---|
| Dome (default) | The dome of a mosque: round, with a slight point, on its base |
| Crescent | The moon holding the sun: night and day, which set the times of prayer |
| Gateway | A mihrab arch with a lit doorway |
| Star | The eight-pointed star of the Quran pages, with an arch cut out |

| Colour | Background | Symbol | Accent |
|---|---|---|---|
| Graphite | `#16181D` | `#FFFFFF` | `#7FB0FF` |
| Black (default) | `#000000` | `#FFFFFF` | `#FFFFFF` |
| Cobalt | `#1D4ED8` | `#FFFFFF` | `#BFD4FF` |
| Navy | `#14213D` | `#FFFFFF` | `#7FB0FF` |
| Emerald | `#065F46` | `#FFFFFF` | `#A7F3D0` |
| White | `#FFFFFF` | `#14213D` | `#2563EB` |

- **Clear space:** keep at least a tenth of the icon's width free on every side of the symbol.
- **Smallest size:** 24 px.
- **Do not** stretch, rotate or outline it, mix the colours, or add shadows or rounded corners. The systems and stores add their own.
- **Files:** each SVG here is a master, with the background and the symbol in separate groups. `store` has the default icon for the App Store and Google Play, and its layers for Apple's Icon Composer.
- **Changes:** edit and run `tool/build_icons.ps1`, which makes every file here and in the Android and iOS projects. With `-Store star_cobalt` it makes the store files of another icon.
