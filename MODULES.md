# WinEx modules

A module adds a **background** (an animated wallpaper), a **widget** (a
small live panel on the desktop), or a **lock screen** (an animated full-screen
idle curtain or closing door) to WinEx without rebuilding the program.

A module is a folder of plain files: a short manifest, one shader file and
optionally a picture. It contains no program code. The shader runs on the
graphics card, where it can draw but cannot read files, use the network or
touch other programs. Beyond drawing, a module can ask for three things, all
written in plain sight in its manifest: to open a Windows Settings page or
an `https://` web page when its widget is Ctrl+clicked; to have WinEx
read named values from named sites for it, which happens only after the
user allows that module (see [Online data](#online-data)); and to be told
named things about the machine, such as how busy it is or how full a
drive is, which WinEx gathers only while the module is on the desktop and
which never leave the machine (see
[What a module reads of the machine](#what-a-module-reads-of-the-machine)).

- [Quick start](#quick-start)
- [Where modules live](#where-modules-live)
- [The manifest: module.txt](#the-manifest-moduletxt)
- [Writing a background](#writing-a-background)
- [Writing a widget](#writing-a-widget)
- [Writing a lock screen](#writing-a-lock-screen)
- [Text on widgets](#text-on-widgets)
- [Clicks](#clicks)
- [Options the user can change](#options-the-user-can-change)
- [What a shader can use](#what-a-shader-can-use)
- [What a module reads of the machine](#what-a-module-reads-of-the-machine)
- [The wx_ library](#the-wx_-library)
- [Placing widgets](#placing-widgets)
- [Sharing: .winex packages](#sharing-winex-packages)
- [Collections](#collections)
- [Commands](#commands)
- [Online data](#online-data)
- [Devices on your own network](#devices-on-your-own-network)
- [Signing in to a device](#signing-in-to-a-device)
- [Suites and things to pick from](#suites-and-things-to-pick-from)
- [Several of one widget](#several-of-one-widget)
- [Narrowing a list, and clips](#narrowing-a-list-and-clips)
- [Live video](#live-video)
- [A layer across the desktop](#a-layer-across-the-desktop)
- [Limits and rules](#limits-and-rules)

## Quick start

```powershell
winex --fetch                       # gets the widgets and wallpapers from their collections
winex --widget clock on             # a clock appears on the desktop
winex --effect embers               # a module as the background

winex --new-module widget mything   # a working widget to start from
winex --widget mything on
```

`--new-module` prints the path of the shader file it created. Open it in
any editor and save: the desktop redraws within a fraction of a second.
If the shader has a mistake, the previous picture stays (a widget is
hidden) and the compiler's message is written to
`%APPDATA%\WinEx\effect-error.txt`, with line numbers that match your file.

To look at a module without touching the desktop:

```powershell
winex --render clock clock.bmp                  # a widget, at twice its size
winex --render embers embers.bmp 1920 1080 30   # a background, 30 seconds in
```

Previews use a fixed time (10:08:36) and fixed readings, so they are
repeatable.

Installed modules appear in WinEx's **Settings** (from the tray icon, or
`winex --library`): a grid of previews on the **Background**, **Widgets**
and **Lock screen** pages. Click a background or a lock screen to use it, a
widget to switch it on or off, and right-click a module to open its folder.

## Where modules live

```
%APPDATA%\WinEx\modules\
    clock\
        module.txt      the manifest
        clock.hlsl      the shader
    embers\
        module.txt
        embers.hlsl
```

The folder name is the module's **id**: 1 to 40 characters from `a-z`,
`0-9`, `-` and `_`. It cannot be the name of a built-in background
(`winex`, `image`), a retired built-in background (`ember`, `aurora`,
`tide`, `nebula`, `grid` — kept reserved for compatibility with older
WinEx versions), or one of `same`,
`windows`, `none`.

No module is part of the program. The ones that go with it are kept in
three repositories of their own, of widgets, wallpapers and lock screens (see
[Collections](#collections)). That split is only for finding them:
installed modules all sit side by side in the folder above, and a
module's `kind` says which it is.

**Where a module came from.** A manifest says who made the module
(`author=`), and can say anything. Where it was installed *from* is what
WinEx saw, and WinEx keeps it itself, outside the module folders where no
module can write it: `%APPDATA%\WinEx\sources.txt`, one line a module.

```
clock=official:widgets
embers=official:wallpapers
their-clock=collection:https://example.com/widgets
mything=local
```

| Source | Is |
| --- | --- |
| `official:widgets`, `official:wallpapers`, `official:lockscreens` | Fetched from one of the three official collections: the three addresses WinEx is built with, and nothing else. |
| `collection:<address or folder>` | Fetched from any other collection, by the address or folder it was named with. A fork, another branch or a checkout of an official collection is another collection. |
| `local` | Installed by hand on this computer: `--install` of a package or a folder, **Install package** in Settings, or `--new-module`. |
| *(no line)* | Installed by a WinEx from before sources were kept. |

It decides three things, each described where it applies: a collection only
ever replaces the modules that came from it ([Collections](#collections)),
a suite is shared only by modules of one source
([Suites](#suites-and-things-to-pick-from)), and the user is told when a
module is not from the official collections. Such a module carries a mark
on its card (**Not official** or **Local**), its card names the
source before the author and description, and the question that lets it go
online or sign in says "Not from the official collections: *source*" above
what it asks for. `winex --modules` and `winex --online` say the same.
Nothing a module's files say changes any of this.

## The manifest: module.txt

One `key=value` per line. Lines starting with `#` are comments.

| Key | For | Meaning |
| --- | --- | --- |
| `format` | all | Manifest format: `1`; `2` for a module that uses `text`, `font` or `click`; `3` for one that uses `option`; `4` for one that uses `site`, `fetch`, `value`, `map`, `desktop` or a `text` option; `5` for one that uses `header`, a `device` or `secret` option, a `{device:key}` address or a `count` value; `6` for one that uses `image`, `pick` or `stream`; `7` for one that uses `signin`, `words` or a `time` value; `8` for one that plays a `stream`; `9` for one that uses `suite`, `shared` or `list`; `13` for one whose `alert` names a level; `14` for one with `{net:key?}` in an address; `15` for one with a `wake` line; `16` for one with a `spread` condition; `17` for one with a `marks` line; `18` for one with a `reading` line, a `list=key,sys:...` line, or `drives`, `network`, `disk` or `gpu` in its `reads` line; `19` for one with `audio` in its `reads` line; `20` for one with a `region` line; `21` for one with `media` in its `reads` line; `22` for one with a width on a `text` line; `23` for one with a `launch` line; `24` for one whose size follows its options (`size=...?...`, `scale`) or whose conditions compare (`?count>=6`); `25` for one with a `cores` line; `26` for one with a line of text that scrolls; `27` for one with a `history` line, a region that changes an option (`option:...`), a `quiet` option, `volume` in its `reads` line, a `zone` or `until` line, or a `zone` or `date` option; `28` for a background with `text=` or online access, or any module using `%` coordinates in `text=` (`50%,42%`, `:80%`); `29` for a `body=` JSON-query POST payload on `fetch=` (with `{now}`, `{ago:...}` and `X-CSRF-Token` forwarding), `!=` / word comparisons in `alert=`, and reserved `value=status`; `30` for rolling `history=net:<key>,<seconds>` graphs of online numeric values; `31` for one that switches the audio output, reads or opens the Recycle Bin (`bin`), has a power button (`power:...`), a focus timer (`timer`), the processor's temperature or fan (`cpu.temp`, `cpu.fan`), a `notes` option or text that wraps (`:wrap`); `32` for a lock screen (`kind=lockscreen`); `12` for one that uses `alert`; `11` for one that uses a scaled number (`number:1*1.8+32`) or alternative paths (`a|b`); `10` for one that uses `clip`, `where`, a path that chooses (`field=value`), or `?net:key`. A module with a higher number than the program knows is refused as "made for a newer WinEx". |
| `kind` | all | **Required.** `background`, `widget` or `lockscreen`. |
| `name` | all | Name shown in menus. Defaults to the id. |
| `author`, `version`, `description` | all | Shown by `winex --modules`. |
| `category` | all | A word or two (up to 20 letters) saying what kind of thing it is, such as `Time`, `System`, `Network` or `Nature`. Settings and the Store list the categories found, to filter by; modules without one are listed under Other. It travels in the package with the rest of the manifest. |
| `entry` | all | The shader file. Defaults to `module.hlsl`. |
| `launch` | widget | How many buttons the widget has for the user to fill with things to open, 1 to 12: `launch=6`. A number and nothing else. See [Buttons the user fills](#buttons-the-user-fills). |
| `picture` | all | A picture in the folder (`.png .jpg .jpeg .bmp .webp`) the shader can sample as `wallpaper`. |
| `size` | widget | The widget's own size, `WIDTHxHEIGHT`, in units of one pixel at 100% scaling. Defaults to `240x240`. With `?condition` after it, the size while that holds. See [A size that follows the options](#a-size-that-follows-the-options). |
| `scale` | widget | The option that makes the whole widget larger or smaller: `scale=icons,0.8,1,1.25`. See [A size that follows the options](#a-size-that-follows-the-options). |
| `anchor` | widget | Where it sits until the user moves it: `top-left`, `top`, `top-right`, `left`, `center`, `right`, `bottom-left`, `bottom`, `bottom-right`. Defaults to `top-right`. |
| `offset` | widget | Distance from the anchored edges, `X,Y`. Defaults to `32,32`. |
| `text` | all | A line of text drawn over the shader; up to 24. Backgrounds need `format=28`. See [Text on widgets](#text-on-widgets). |
| `font` | all | The font family for the module's text. Defaults to `Segoe UI Variable Display`. |
| `click` | widget | What Ctrl+click on the widget does. See [Clicks](#clicks). |
| `region` | widget | A place on the widget that acts on a plain click: a button. Up to 16. See [Regions](#regions-buttons-on-a-widget). |
| `option` | all | Something the user can change; up to 16. See [Options the user can change](#options-the-user-can-change). |
| `site`, `fetch`, `body`, `value`, `map`, `header`, `image`, `pick`, `stream`, `signin`, `words` | widget, background | What the module reads from the internet once the user allows it. Backgrounds need `format=28`; `body=` needs `format=29`. See [Online data](#online-data). |
| `reads` | all | What the module reads of the machine it is on: `reads=cpu,memory`. Nothing is gathered that no module on the desktop reads. See [What a module reads of the machine](#what-a-module-reads-of-the-machine). |
| `reading` | all | One reading of the machine by name, such as the room on a drive: `reading=free,drive.free,{opt:disk},412`; up to 24. See [Readings by name](#readings-by-name). |
| `desktop` | widget | `on` if the shader also draws across the whole desktop. See [A layer across the desktop](#a-layer-across-the-desktop). |

Keys this version does not know are ignored, so later formats can add to
the manifest without breaking older modules.

A complete widget manifest:

```
format=1
name=Clock
kind=widget
author=WinEx
version=1.0
description=An analogue clock with the time in digits underneath.
entry=clock.hlsl
size=260x300
anchor=top-right
offset=40,40
```

## Writing a background

The shader file defines one function, in HLSL:

```hlsl
float3 effect(float2 uv, float2 px)
{
    float2 p = px / resolution.y;                 // units of screen height
    float clouds = fbm(p * 2.5 + time * 0.03);
    return accent * clouds * clouds * 0.6;
}
```

- `px` is the pixel being drawn, `uv` the same point from 0 to 1, with
  (0, 0) at the top-left.
- The function returns the colour of that pixel as red, green, blue, each
  from 0 to 1.
- The glow under windows, the active-window light and the open/close
  effects are added on top afterwards; a background does not draw them.
- The canvas is the whole desktop when one background is stretched over
  all monitors, or a single monitor when that monitor has its own
  background. `resolution` is the size of that canvas.

## Writing a widget

```hlsl
float4 widget(float2 uv, float2 px)
{
    float2 centre = float2(0.5, 0.5);
    float soft = 1.5 / resolution.y;
    float4 color = float4(0, 0, 0, 0);
    color = wx_over(color, float3(0.03, 0.03, 0.04), wx_fill(wx_circle(uv, centre, 0.46), soft) * 0.75);
    color = wx_over(color, accent, wx_fill(wx_arc(uv, centre, 0.40, clock.z / 60.0) - 0.012, soft));
    return color;
}
```

- The function returns a colour and, in the fourth value, how solid that
  pixel is: 0 lets the desktop show through, 1 covers it.
- `resolution` is the widget's size in pixels and `mouse` is measured from
  the widget's top-left corner, so `mouse / resolution` is where the
  cursor is on the widget (outside 0 to 1 when it is elsewhere).
- Widgets are drawn on the desktop layer: above the background, below the
  desktop icons and below all windows.
- `wx_hover()` is 1 while the mouse is over the widget, for a highlight.
- `uv` stretches with the widget's shape. For round things in a widget
  that is not square, work in `px / resolution.y` (or `.x`) as the clock
  and meters examples do.

## Writing a lock screen

A lock screen module (`format=32`, `kind=lockscreen`) draws a full-screen
idle curtain or locking door above all windows when the machine is idle or
the user clicks **Lock screen** / **Preview**.

Its shader defines:

```hlsl
float4 lockscreen(float2 uv, float2 px)
```

returning **straight RGBA** (`rgb` colour, `a` coverage `0..1`). WinEx's
epilogue premultiplies the output and composites text over the closed
doors once they seal (`smoothstep(0.66, 0.98, wx_curtain_progress) *
smoothstep(0.75, 0.98, a)`). Leave a calm, dark region slightly below the
focal centre (`p.y` around `0.02..0.41`, `abs(p.x) < 0.25`) so the clock,
the date and the faint prompt under them (at `p.y` 0.37) read clearly: no
bright line of the design should cross it.

### Curtain inputs and coordinate frame

| Input / Helper | Meaning |
| --- | --- |
| `wx_curtain_progress` | `0.0` when fully open, `1.0` when sealed shut. |
| `wx_curtain_seal` | `0.0..1.0` luminous flash peaking as the curtain seals. |
| `wx_curtain_single` | `1.0` for unified single-anchor display (`auto`, `left`, `center`, `right`), `0.0` for per-monitor repeat (`each`). |
| `wx_curtain_locking` | `1.0` when sealing to call `LockWorkStation`, `0.0` for ambient idle or preview. |
| `wx_curtain_frame(px, p, aa, span_L, span_R)` | Maps `px` into the chosen focal coordinate frame (origin at the seam/anchor centre, units of monitor height) and outputs `aa` (pixel size) and horizontal distances `span_L`, `span_R` to the left and right edges. Always use this so every lock screen automatically honours the user's multi-monitor placement setting. |

### Text and manifest rules

- If a lock screen omits `text=` lines, WinEx draws its built-in 12/24-hour
  clock, date, and subtle wake/sealing prompt centered on the focal anchor
  (or repeated per monitor in `each` mode), honouring the user's `12h`/`24h`
  preference.
- Custom `option=`, `picture=`, `text=`, `font=`, and local reads
  (`reads=cpu,memory,battery,audio,pointer`) are allowed.
- Lock screens **cannot** go online (`site=`, `fetch=`, etc.), use `alert=`,
  `region=`, `launch=`, `desktop=`, `scale=`, conditional `size=`, or
  `reads=windows` (monitor rectangles occupy `windows[]` in lockscreen
  shaders).
- Create a starter with `winex --new-module lockscreen <id>` and render a
  frame at any closing stage with `winex --render <id|folder> out.bmp 1280 720 4 progress=0.65`.

## Text on widgets

A shader draws shapes. Words and numbers are declared in the manifest and
drawn by WinEx with the system's fonts, on top of the shader's picture:

```
text=x,y,size,align,weight,colour,template
```

| Part | Meaning |
| --- | --- |
| `x`, `y` | Where the text goes, in the widget's own units (the ones `size` uses), or on a background in units of canvas height divided by 1080 (`height / 1080`). With `format=28`, `x`, `y` and `:width` may end in `%` for a share of the canvas width or height (`50%,42%`, `center:80%:scroll`). `y` is the top of the line; `x` is its left edge, middle or right edge, according to `align`. |
| `size` | The font size, in the same units. |
| `align` | `left`, `center` or `right`. With `:width` after it the line is held to that width: `left:390`. See [A width for a line](#a-width-for-a-line). |
| `weight` | `light`, `regular`, `semibold` or `bold`. |
| `colour` | `accent` or `highlight` (the user's colours), `white`, `dim` (soft white), `#RRGGBB`, or `option:<key>` for the colour of one of the module's [options](#options-the-user-can-change). Add `?<key>` to show the line only while that toggle is on (or that choice is past its first entry): `white?seconds`; `?!<key>` shows it while it is not. More under [Conditions](#conditions). |
| `template` | Everything after the sixth comma, commas included. |

Placeholders in the template are replaced as the readings change:

| Placeholder | Becomes |
| --- | --- |
| `{hh}` `{h}` | The hour: `00` to `23`, or `1` to `12`. |
| `{mm}` `{ss}` | Minutes and seconds, two digits. |
| `{ampm}` | `AM` or `PM`. |
| `{weekday}` `{wkd}` | `Wednesday`, `Wed`. |
| `{day}` `{dd}` | Day of the month: `7`, `07`. |
| `{month}` `{monthname}` `{mon}` | `6`, `June`, `Jun`. |
| `{year}` | `2026`. |
| `{cpu}` `{mem}` | Processor and memory use, `0` to `100`. Need `reads=cpu`, `reads=memory`. |
| `{battery}` | Battery charge `0` to `100`, or `--` without a battery. Needs `reads=battery`. |
| `{opt:key}` | What the module's option `key` is set to. |
| `{net:key}` `{net:status}` | What the module read online. See [Online data](#online-data). |
| `{version}` | The running WinEx version (for example `0.8.4`). |

Anything else in braces is shown as written. Names are in English. The
`date` example is a widget whose shader draws only the card behind three
lines of text:

```
format=2
size=220x220
text=110,22,17,center,semibold,accent,{weekday}
text=110,44,104,center,light,highlight,{day}
text=110,172,17,center,regular,dim,{monthname} {year}
```

Text is redrawn only when what it says changes, so a clock with seconds
costs one small redraw a second and a date costs one a day.

### A width for a line

A line is one line: it does not wrap, and left to itself it runs on to
the edge of the widget. A line whose words are not yours to choose (a
title that is playing, a name read online) can be held to a width, in
the widget's units, after its alignment:

```
format=22
text=20,14,14,left:390,semibold,white,{sys:title}
text=20,36,12,left:390:fade,regular,dim,{sys:artist}
```

| Written | A line too long for its width |
| --- | --- |
| `left:390` | Ends with `…` after the last letter that fits. |
| `left:390:fade` | Fades out over its last stretch, with no `…`. |
| `left:390:scroll` | Scrolls: see [below](#long-lines-that-scroll). |
| `left:390:option:key` | Whichever of these the user chose. |

The width is the room the line has, measured from its `x` the way it is
aligned: to the right of `x` for `left` (`left:390` at x 20 stops at
410), to the left of `x` for `right`, and half to each side of `x` for
`center`. Nothing of the line is drawn outside that room. A line cut
with `…` stays aligned as it is; a line that fades starts at the left
edge of its room whatever its alignment, so that its beginning is what
is read.

A line that fits is drawn exactly as it would be without a width, and a
line without one is as it always was. It needs `format=22`: WinEx 0.4.0
and earlier cannot read such a line and refuse the module as made for
a newer WinEx.

### Long lines that scroll

```
format=26
option=long,choice,Long titles,scroll,scroll|dots
text=20,14,14,left:390:option:long,semibold,white,{sys:title}
text=20,36,12,left:390:scroll,regular,dim,{sys:artist}
```

A line that ends in `:scroll` and is too long for its width rests at its
start for 4 seconds, moves left at 30 units a second, and comes round
again after a gap of 40 units, to rest once more. A longer line takes
longer; it does not go faster. Its edges are soft where it comes in and
where it leaves, and nothing of it is drawn outside its room. Whatever
its alignment it starts at the left edge of the room. A line that fits
stands still, aligned as it is, exactly as without the suffix.

- **It starts again when it says something else**, and only then. A line
  drawn again with the same words, or beside another line that changed,
  carries on where it was. Each line scrolls by itself.
- **With `:option:key` the user chooses** how the line ends: `key` is a
  `choice` option of the module, with names out of `scroll`, `dots` (the
  `…`) and `fade`.
- **When Windows' animation effects are off** (Settings, Accessibility,
  Visual effects), nothing scrolls: the line fades out as with `:fade`.
- **In pictures** (Settings, the Store, `--render`) it is at rest.
  `winex --render <module> out.bmp scroll=6.5` draws it as it is 6.5
  seconds after it first showed.
- The words are drawn once and then only moved, so a line that scrolls
  costs next to nothing more than one that is still. A line too long for
  the graphics card (16,384 pixels) fades out instead.
- It needs `format=26`: WinEx 0.6.1 and earlier cannot read such a line,
  and refuse the module as made for a newer WinEx.

## Conditions

A `text` line, a `region` and a `size` can each wait on a condition,
written after a `?`. A condition is one or more parts:

| Part | Holds while |
| --- | --- |
| `names` | The toggle `names` is on, or the choice `names` is past its first name. `!names` for the opposite. |
| `net:key`, `sys:key`, `alerts:1` | That value has been read. `!` for the opposite. |
| `launch:2`, `launch:2.name` | The widget's second button is filled; it has a name. |
| `count=8`, `icons=large` | The option is set to that: a choice's name, a slider's number, a text. Words are compared whatever their case. `!=` for anything else. |
| `count>=6`, `glass<0.5` | The option's value is a number and stands so: `>=`, `<=`, `>`, `<`. A choice whose names are numbers (`4\|6\|8\|12`) compares as numbers. |
| `launch>=3` | At least three of the widget's buttons are filled; with any of the comparisons. |
| `net:temp>=18`, `sys:title=Night Ferry` | A value that was read, compared in the same way. |

Parts joined by `&` must all hold. Groups parted by `|` are alternatives:
`count=4&icons=small|launch>=9` holds while either group does. Something
that is not there (an option the module does not have, a value not read)
equals nothing, so `=` and the order comparisons fail on it and `!=`
holds.

The comparisons and `|` need `format=24`. Everything else is as it was
in every format.

## Clicks

```
click=settings:dateandtime
```

| Value | Ctrl+click on the widget |
| --- | --- |
| `personalize` | Opens WinEx's Settings. |
| `library` | Opens Settings on the Widgets page. |
| `options` | Opens the module's own options window. |
| `settings:<page>` | Opens a page of Windows Settings (`ms-settings:<page>`), such as `dateandtime`, `powersleep`, `display` or `about`. |
| `https://...` | Opens that web page in the browser. Only `https://` addresses are accepted. |

A plain click on a widget does nothing, so a stray click on the desktop
cannot open a window; the action needs Ctrl held down. (The one
exception is a [region](#regions-buttons-on-a-widget) the module
declared, below.) A module cannot start a program or open a file. A
widget without `click` ignores Ctrl+click too, and a click on a desktop
icon lying over a widget goes to the icon.

### Regions: buttons on a widget

A `region` line names a rectangle on the widget and what a **plain**
click there does:

```
format=20
reads=pointer
region=gear,270,8,22,22,options
region=more,0,60,300,40,library?!quiet
```

`region=key,x,y,width,height,action`:

| Part | Meaning |
| --- | --- |
| `key` | The module's name for it: up to 24 lower-case letters, digits and `_`, starting with a letter. |
| `x,y,width,height` | Where it is, in the units of the widget's `size=` (as a `text=` line is placed), from the top left corner. It grows and shrinks with the widget. |
| `action` | What the click does: one of the actions below, and nothing else. |
| `?condition` | After the action, for a region that is not always there: the same conditions as a line of text (`?option`, `?!option`, `?sys:key`, `?net:key`, several joined by `&`; all of them under [Conditions](#conditions)). While it does not hold there is no region: a click goes to what lies under it. |

| Action | A click on the region |
| --- | --- |
| `personalize` | Opens WinEx's Settings. |
| `library` | Opens Settings on the Widgets page. |
| `options` | Opens the module's own options window. |
| `media:toggle`, `media:next`, `media:previous` | Plays or pauses what is playing, or skips on or back: for a module that reads `media` and that the user has allowed. `format=21`. See [What is playing](#what-is-playing). |
| `volume:slide`, `volume:mute`, `volume:up`, `volume:down` | Changes how loud Windows plays: for a module that reads `volume`. `format=27`. See [The volume](#the-volume). |
| `launch:1` to `launch:12` | Opens what the user put in that button of the widget, or the widget's options while the button is empty: for a widget with a `launch` line. `format=23`. See [Buttons the user fills](#buttons-the-user-fills). |
| `option:key=name` and others | Changes one of the widget's own options: a tab, a page, a toggle, a slider. `format=27`. See [Regions that change an option](#regions-that-change-an-option). |

An action is always something WinEx itself does. A region cannot open an
address or a Settings page, start a program, or press a key. (`launch:3`
opens what the user put in the widget's third button; the module says
which button the place is, never what is in it.) A kind of action that
has several is written `kind:what`, as `media:next` is.

- **Up to 16** regions a widget. Where two overlap, the later line wins.
- **A plain click**, with no key held: pressed and let go of on the
  region without moving off. With Ctrl it is the widget's `click=`
  instead, with Alt the widget is moved, and Shift+right-click opens its
  options, all as on the rest of the widget.
- **The rest of the widget is as before**: a plain click there does
  nothing.
- **Icons come first.** Widgets lie behind the desktop icons, so a click
  on an icon that lies over a region is the icon's.
- **Draw it yourself.** A region draws nothing. The shader draws the
  button, and can tell how the mouse stands to it: `hit_<key>` is 1
  while the mouse is over the region, 2 while its button is held down
  there, and 0 otherwise. That needs `reads=pointer`, as `wx_hover()`
  does; without it `hit_<key>` stays 0 and the click works all the same.

```hlsl
float on_gear = step(270.0, p.x) * step(p.x, 292.0) * step(8.0, p.y) * step(p.y, 30.0);
color = lerp(color, accent, on_gear * (0.25 + 0.25 * hit_gear));
```

Backgrounds have no regions.

### Regions that change an option

A region can change one of the widget's own options, so that a widget can
have tabs, pages and toggles, and a slider that is dragged:

```
format=27
reads=pointer
option=page,choice,Page,now,now|day|week,quiet
option=seconds,toggle,Second hand,on
option=show,several,Show,people|cars,people|cars|animals
option=glass,slider,Glass,0.7,0,1
region=tab1,10,10,60,20,option:page=now
region=tab2,75,10,60,20,option:page=day
region=on,270,10,20,20,option:page:next
region=hand,10,100,40,20,option:seconds:toggle
region=cars,60,100,40,20,option:show:toggle=cars
region=glass,10,130,200,12,option:glass:slide
text=20,40,14,left,regular,white?page=day,{sys:today}
```

| Action | For a | What it does |
| --- | --- | --- |
| `option:key=name` | `choice` | A click sets it to that name. |
| `option:key:next`, `option:key:previous` | `choice` | A click goes to the next or the previous name, round and round. The wheel works on both: down is next. |
| `option:key:toggle` | `toggle` | A click turns it on or off. |
| `option:key:toggle=name` | `several` | A click turns that name on or off. |
| `option:key:slide` | `slider` | Pressed, it goes to that place, and then follows the mouse until the button is let go of, along the longer side of the region: from left to right, or from the bottom to the top. The wheel works on it too. |
| `option:key:up`, `option:key:down` | `slider` | A click is a step of a fiftieth of its range. The wheel works on both. |

What follows an option follows at once, in the same frame: `opt_<key>` in
the shader, `{opt:key}`, `?page=day` on a line of text or a region, and
[a size that follows the options](#a-size-that-follows-the-options).

`opt_<key>_since` is how many seconds ago an option last changed, for a
shader that fades or slides from one page to the next. It is very large
(a million) while the option has not changed since the widget was put up,
and always with Windows' animation effects off, so that a shader written
as below is still for those who want it so. (Every option but a colour has
it, also in a background, where it is always large.)

```hlsl
float in_view = smoothstep(0.0, 0.25, opt_page_since); // 0 to 1 after a change
```

- **`quiet`** as the last part of a `toggle`, `slider`, `choice` or
  `several` leaves the option out of the options window, for a page that
  is only ever turned on the widget. A region has to change it.
- **Only the widget's own options.** A second copy of the widget has its
  own, and so its own page. An option shared with a suite is refused.
- **Never what is typed**, a device, a key or a colour: `text`, `device`,
  `secret` and `colour` options are refused.
- **Nothing asked online changes by it.** An option that any line about
  going online names (`fetch`, `header`, `where`, `pick` and so on) is
  refused: another name there is another question. What is *shown* of the
  values read may depend on it, by conditions on the lines of text.
- **Saved** where the options window saves, so that it is as it was after
  a restart. While a slider is dragged it is saved once, at the end.
- **When in doubt it is Windows' press.** A press on a slider, and the
  wheel over a region, are kept from the desktop only when WinEx knows
  that no icon lies there, no key is held and no menu is open. Else the
  press goes to Windows, and a plain click still sets the slider.
- With `reads=pointer`, `hit_<key>` of a slider is 2 for as long as it is
  held, also when the mouse has left the region.

### Buttons the user fills

A widget can have buttons that open things: a program, a file, a folder,
a shortcut, a web address. **What a button opens is chosen by the user,
never by the module.** A module says how many buttons it has and where
they are, and that is all it can say:

```
format=23
launch=6
region=b1,18,10,68,84,launch:1
region=b2,86,10,68,84,launch:2
text=52,72,11,center:64,regular,dim?launch:1,{launch:1}
```

`launch=6` is a count, 1 to 12. There is no line, here or anywhere in a
manifest, that names a target, suggests one, gives a button a name or
fills it to begin with: buttons start empty on every PC.

**Filling a button** is done by hand in the widget's options window
(Shift+right-click the widget, or a click on an empty button), which
has a row for each: *File* and *Folder* open the standard Windows
picker, and *Web* takes a typed address (`http://` or `https://` only).
A filled button's name can be clicked and changed to anything, or to
nothing (it starts as the name Explorer shows; a web button has its
address under *Web* and its name beside it). *Icon* picks a picture of
the user's own (png, jpg, bmp, ico, webp) to show in place of the icon
Windows has, and then reads *Auto*, which goes back to that icon. The
cross empties the button, and *Empty all* every button of the widget;
"Back to defaults" is for the options and leaves the buttons alone.
Nothing can be dropped onto a widget: widgets lie behind the desktop
icons, where Windows delivers no drops.

**A click** on a `launch:n` region opens what is in button n as a
double-click in Explorer would: handed to Windows with the verb *open*,
with no arguments, never elevated by WinEx. A second click on the same
button within the system's double-click time is ignored, so a
double-click opens one window. A button whose file is gone does
nothing. An empty one opens the options window, where it is filled.

**What the module is given** of its buttons, and all it is given:

| In | Name | Meaning |
| --- | --- | --- |
| text | `{launch:1}` to `{launch:12}` | The name the user gave the button; nothing for an empty one, or for one the user left without a name. |
| condition | `?launch:1` | Holds while button 1 is filled, whatever it is called and also with no name; `?!launch:1` while it is empty. On a text line or a region: `region=b2,78,8,64,76,launch:2?launch:1` is a second button that is there once the first is filled. |
| condition | `?launch:1.name` | Holds while button 1 has a name: for a line or a layout that depends on there being a label. |
| shader | `launch_slots` | How many buttons the manifest declares. |
| shader | `launch_filled(n)` | 1 while button n (from 1) is filled. |
| shader | `launch_broken(n)` | 1 while what button n opened is no longer there. |
| shader | `launch_icon(n, uv)` | The icon of button n, as a `float4` with its colour multiplied by its alpha; `uv` runs 0 to 1 across the place the icon is drawn in, and outside it the answer is 0. |
| shader | `launch_icons` | All the icons in one picture, each 128 by 128, side by side in the buttons' order: what `launch_icon()` samples. Large enough for a single button drawn at 96 units or so on a dense screen. |

The path and the address are not among them. They are not readings,
have no placeholder, and reach no text line, shader or online line; a
button's name is the user's own word and cannot be part of anything a
module asks online (the manifest is refused). The icon is the one
Explorer shows for the target, read from Windows when the button is
filled; a web address gets a globe WinEx draws (no favicon is fetched).
Where the user picked a picture of their own it is in the icon's place,
the whole of it fitted into the square; the module cannot tell which it
has, and is not told where the picture is. A picture that is gone or
cannot be read gives way to the icon again.

To draw button n's icon in a square of `side` units centred on `c`,
lay it over what is there:

```hlsl
float4 icon = launch_icon(n, (p - c) / side + 0.5);
col   = icon.rgb + col * (1.0 - icon.a);      // already multiplied by its alpha
alpha = icon.a + alpha * (1.0 - icon.a);
```

and draw an empty button yourself (a dashed square, a plus) where
`launch_filled(n)` is 0. Hover and pressed states come from the regions:
`hit_b1` is 1 under the mouse and 2 while pressed, with `reads=pointer`.

- **Where targets are kept**: in WinEx's own folder, per widget on the
  desktop (the second of two docks has its own). Never in the module's
  folder, a `.winex` package, or a collection.
- **When they are forgotten**: when the user empties them, when the
  module is removed, and when a module of the same id arrives from
  another source (as permissions are). An update from the same source
  keeps them, and so does switching the widget off: they are there when
  it is on again. A second widget of the module that is closed keeps
  its own too, and a second one opened later has them, as it has its
  place and its options.
- **Nothing is asked.** A module with buttons reads nothing of the PC,
  so there is no permission to give; its card (in Settings and in
  the Store, from the catalog) and its options window say "Has 6
  buttons you set to open things".
- **In pictures** (Settings, the Store, `--render`) the buttons are
  made-up ones: Notes, Files, Music, Web, Mail, Photos, with icons WinEx
  draws, and the last left empty where there are three or more.
- `winex --launch <widget>` lists a widget's buttons. No command sets
  one.
- WinEx 0.4.1 and earlier refuse a module with `format=23` as made for
  a newer WinEx.

## Options the user can change

A module cannot show a dialog of its own, because it holds no program
code. It declares what can be changed, and WinEx shows those options in
one shared **module options window**, remembers what the user picks, and
hands the values to the module's shader and text.

```
option=seconds,toggle,Second hand,on
option=glass,slider,Glass,0.72,0,1
option=rim,colour,Rim and second hand,accent
option=marks,choice,Hour marks,all,all|quarters|none
```

Each line is `key,type,label,default` and, for two of the types, more:

| Type | After the default | The shader gets `opt_<key>` as |
| --- | --- | --- |
| `toggle` | nothing. Default `on` or `off`. | a float: 1 or 0 |
| `slider` | `,least,most` | a float in that range |
| `colour` | nothing. Default `accent`, `highlight` or `#RRGGBB`. | a float3 |
| `choice` | `,first|second|...` (2 to 6 names). The default is one of them. | a float: the place of the choice, from 0 |
| `several` | `,first|second|...` (2 to 6 names), any number of them on at once. The default is the names that are on (`first|second`, or nothing). In a template its value reads `first:on|second:off`, which is what `where ... among` takes: `among,{opt:show}|*:off`. | a float: one bit per name that is on, the first the lowest |
| `text` | nothing. The default may be empty. Up to 60 characters, typed by the user. | a float: 1 when something is typed, else 0 |
| `device` | nothing, and the default must be empty. The address of a device on the user's own network. See [Devices on your own network](#devices-on-your-own-network). | a float: 1 when set, else 0 |
| `zone` | nothing. A time zone, picked from Windows' list by the user; the default is Windows' name for one (`Tokyo Standard Time`), or empty for the PC's own. See [Other time zones, and counting to a date](#other-time-zones-and-counting-to-a-date). | a float: 1 when one is picked, else 0 |
| `date` | nothing. A day with a time of day, picked from a calendar; the default is empty, or a month and a day that come every year (`12-25`, `12-25 18:00`). | a float: 1 when one is set, else 0 |
| `secret` | nothing, and the default must be empty. A key the user types or pastes; kept encrypted and never shown again. | a float: 1 when set, else 0 |

`,quiet` at the very end leaves an option out of the options window, for
one that is changed on the widget itself: see
[Regions that change an option](#regions-that-change-an-option).

A key is up to 24 lower-case letters, digits and `_`, starting with a
letter. In the shader every option is simply there under its name:

```hlsl
color = wx_over(color, opt_rim, wx_fill(seconds - 0.004, soft) * opt_seconds);
float shown = opt_marks < 0.5 ? 1.0 : (opt_marks < 1.5 ? quarter : 0.0);
```

A colour option left on `accent` or `highlight` keeps following the
user's colours. Text lines can use options too: see the `colour` part of
[Text on widgets](#text-on-widgets).

The window opens from the gear button on the module's card in
Settings, and from Ctrl+click on a widget that says `click=options`. Changes
are saved as they are made, in `%APPDATA%\WinEx\module-options.txt` (one
`id.key=value` per line), and the desktop follows at once without
rebuilding the shader. "Back to defaults" forgets the module's choices.

The collection's `clock` is the worked example: five options and
`click=options`.

## What a shader can use

Values, the same for backgrounds and widgets:

| Name | Type | Meaning |
| --- | --- | --- |
| `time` | `float` | Seconds since WinEx started. |
| `resolution` | `float2` | Size of the canvas (or widget) in pixels. |
| `wx_units` | `float4` | For a widget: its size in its own units as it is now (`xy`), and how many times as large its `scale=` line makes it (`z`). `resolution.x / wx_units.x` is the pixels of one unit. |
| `mouse` | `float2` | Cursor position in pixels, in the same space as `px`. Needs `reads=pointer`. |
| `accent` | `float3` | The user's main colour. |
| `highlight` | `float3` | The user's secondary colour. |
| `clock` | `float4` | Hours (0–24), minutes (0–60), seconds (0–60), each including its fraction so hands sweep; then the weekday, 0 = Sunday. Use `floor(clock.x)` for the whole hour. |
| `date` | `float4` | Year, month (1–12), day of the month, day of the year. |
| `stats` | `float4` | Processor use (0–1), memory use (0–1), battery charge (0–1, or -1 with no battery), 1 on mains power. Updated once a second. Needs `reads=cpu`, `memory`, `battery`: see [What a module reads of the machine](#what-a-module-reads-of-the-machine). |
| `windows[16]`, `window_count` | `float4[]`, `float` | Open windows as x, y, width, height in pixels, front to back. Needs `reads=windows`. |
| `focus_rect`, `focus_on`, `focus_time` | | The active window, whether there is one, and when it last changed. Needs `reads=windows`. |
| `wallpaper`, `wallpaper_sampler`, `wallpaper_size` | | The module's `picture` if it has one. Without one it is the picture of the built-in `image` background, which is plain black unless that background is in use. Sample with `wallpaper.Sample(wallpaper_sampler, uv)`. |

Using `accent` and `highlight` instead of fixed colours makes a module
follow the user's theme.

General helpers: `hash(float2)` (a random number per point), `noise(float2)`
(smooth noise), `fbm(float2)` (layered noise, good for clouds and smoke),
`sq(float)` (square), `rect_distance(px, rect)` and
`round_distance(px, rect, radius)` (distance to a window rectangle).

## Other time zones, and counting to a date

```
format=27
option=place,zone,First clock,Tokyo Standard Time
option=name,text,Its name,
option=when,date,Date,
option=what,text,What for,The trip
zone=a,{opt:place},{opt:name}
until=trip,{opt:when},12d 4h
text=20,20,11,left:120,regular,dim,{zone:a.name}
text=20,34,28,left,light,white,{zone:a.hh}:{zone:a.mm}
text=200,20,11,right,regular,dim,{zone:a.day} {zone:a.offset}
text=20,80,24,left,light,white?until:trip&!until:trip.past,{until:trip.days} days to {opt:what}
text=20,80,24,left,light,white?until:trip.past,{until:trip.days} days since {opt:what}
```

**`zone=key,{opt:place}`** is a clock of the zone the user picked with
that `zone` option; up to 6 a module. After another comma `{opt:name}`
names a `text` option with the user's own name for it. Leave that
option's default empty: until the user types one, `.name` is a well-known
place in whichever zone is picked, and the options window shows it.

**`until=key,{opt:when},12d 4h`** counts to the date of that `date`
option; up to 4 a module. The last part is what previews show, `-3d` for
a date that has passed.

| Text | What it is |
| --- | --- |
| `{zone:a}` | `19:08` |
| `{zone:a.hh}`, `.h`, `.mm`, `.ss`, `.ampm`, `.weekday` | As `{hh}` and the rest, there. |
| `{zone:a.day}` | `today`, `tomorrow` or `yesterday`, as seen from here. |
| `{zone:a.offset}` | How far ahead of the clock here: `+9h`, `-3h 30m`, `+0h`. |
| `{zone:a.name}`, `{zone:a.zone}` | What the user calls it; what Windows calls it. |
| `{until:trip}` | `12d 4h`, `4h 12m`, `12m`, `42s` |
| `{until:trip.days}`, `.hh`, `.mm`, `.ss` | Whole days, and the hours, minutes and seconds over. |
| `{until:trip.weekday}`, `{until:trip.date}` | Of the date itself: `Friday`, `25 December 2026`. |

| Shader | What it is |
| --- | --- |
| `zone_a` | As `clock`: hours, minutes, seconds, each with its fraction, and the weekday (0 is Sunday). |
| `zone_a_more` | Hours ahead of here, days ahead of here (-1, 0, 1), 1 in summer time, 1 when the zone is known. |
| `until_trip` | Whole days, the share of a day over (0 to 1), 1 once the date is past, 1 when one is set. |

- **Conditions**: `?until:trip` while a date is set, `?until:trip.past`,
  `?until:trip.days<=7`, `?zone:a` while the zone is known. An alert can
  wait on `until:trip.past` and `until:trip.days<=1` too.
- **Past the date it counts up**, and `.past` holds. A date that comes
  every year stays past until that day is over, by the clock here, and
  then counts to the next. The 29th of February is the 28th in years
  without one.
- **A day is 24 hours.** `1` is a day or more and less than two, to the
  moment itself. The hour that summer time adds or takes is accounted
  for.
- **Between two zones there can be two days**, for an hour or two a day
  over the date line: then `.day` is `in 2 days` or `2 days ago`.
- **Windows knows the zones**: its list, its rules for each year, and
  what Windows Update corrects of them. One that it does not have (any
  more) shows `--`.
- **No `reads=`**: like the time and the date, every module may have
  these.
- **They stay here.** `{zone:...}`, `{until:...}` and options that are a
  zone or a date cannot be part of anything a module asks online: they
  say where the user has people, and what is coming up.
- **Previews** show 10:08:36 on Wednesday 17 June 2026, as they do for
  the clock, in universal time, so that a picture is the same on every
  PC. `winex --render ... until=-3d` draws the countdowns as they are
  three days after, `until=none` with no date set.

## What a module reads of the machine

WinEx gathers nothing about the machine unless a background or a widget
that is **on the desktop** says it reads it. A module says so in its
manifest:

```
reads=cpu,memory
```

| Name | What it is | Where the module gets it |
| --- | --- | --- |
| `cpu` | How busy the processor is, and each of its cores. | `stats.x`, `{cpu}`, [readings](#readings-by-name), [`wx_core(i)`](#every-processor-core) |
| `memory` | How much of the memory is in use. | `stats.y`, `{mem}` |
| `battery` | The battery's charge, and whether the machine is on mains. | `stats.z`, `stats.w`, `{battery}` |
| `windows` | Where the open windows are, and which is active. Their places only: no titles, no names of programs. | `windows`, `window_count`, `focus_rect`, `focus_on`, `focus_time` |
| `pointer` | Where the mouse is. | `mouse`, `wx_hover()` |
| `drives` | How much room the drives have. | [readings](#readings-by-name) |
| `network` | How fast the network adapters send and receive. Not what, and not to whom. | [readings](#readings-by-name) |
| `disk` | How much the disks read and write a second, and how busy they are. Not which files, and not by which program. | [readings](#readings-by-name) |
| `gpu` | How busy the graphics card is, how much of its memory is in use, and how warm it is. | [readings](#readings-by-name) |
| `audio` | How loud the sound playing on the computer is, by pitch. Not the sound itself. The user is asked before a module reads it. | [the sound](#the-sound) |
| `media` | What is playing on the computer, in any app: its title, artist, album, cover and app, whether it plays, and how far in it is; and its buttons can play, pause and skip it. The user is asked before a module reads it. | [what is playing](#what-is-playing) |
| `volume` | How loud Windows plays, whether it is muted, and the name of what it plays through; and its regions can change the first two. The card says "Shows and changes the volume". | [the volume](#the-volume) |

Names are parted by commas; several `reads=` lines add up. A name that is
not in the table is refused, so a module is never left believing it reads
something it does not. The time and the date (`clock`, `date`, `time`,
`{hh}` and the rest) are not part of this: every module has them.

- **Gathering starts and stops with the desktop.** A reading is taken
  while at least one module that names it is on the desktop: a widget
  that is switched on, a background that is in use. It stops when the
  last one leaves. A module that is installed and not in use counts for
  nothing.
- **What is not read is empty.** With no module reading it, `stats` is
  0, 0, -1 (no battery), 1; `window_count` is 0; and `mouse` is far off
  every canvas, so `wx_hover()` is 0. A module that draws with one of
  these and does not name it sees the same, unless another module on the
  desktop happens to read it: name what you use.
- **From format 18 on the line is the whole of it.** A module of format
  18 or higher reads what its `reads=` line says, and nothing if it has
  none.
- **A module without the line**, of format 17 or lower, is looked through
  instead: it reads what its shader and its text name, and notes in the
  shader do not count. Of `stats` it is the parts taken that count:
  `stats.x` is `cpu`, `stats.y` is `memory`, `stats.z` and `stats.w` are
  `battery`. Where `stats` is used whole (handed to a function, kept
  under another name) it counts as all three. That is how modules from before the line go on working. A
  module **with** the line reads what the line says and nothing more.
  The line needs no newer `format`: a WinEx from before it passes the
  line over and gives the module everything, as it always did.
- **`winex --modules`** says under each module what it reads, whether
  that was declared or looked up, and warns about anything its shader or
  text names that its `reads=` line leaves out, going by the same parts
  of `stats`.
- **The user sees it.** A module's card in Settings and in the Store
  says `Reads: processor, memory`, and so does its options window. A
  collection's catalog carries it, so it is known before the module is
  got.
- **WinEx's own.** The effects around windows (the glow, the trails, the
  highlight of the active window) are WinEx's, not a module's: for them
  WinEx follows where windows are while their strength, in Settings,
  is above nothing. Likewise it asks where the mouse is while you move a
  widget.

### Readings by name

`stats` holds three numbers and no more. Everything else of the machine
is asked for one reading at a time, each under a name of the module's
choosing:

```
format=18
reads=drives,network
option=disk,text,Drive,
list=disk,sys:drives
reading=free,drive.free,{opt:disk},412
reading=down,network.down,,2.4
text=20,40,40,left,light,highlight,{sys:free.n}
text=280,58,14,right,regular,dim,{sys:free.u} free
text=20,112,13,left,regular,dim?sys:down,down {sys:down}
```

`reading=key,what,which,sample`:

| Part | Meaning |
| --- | --- |
| `key` | The module's name for it: up to 24 lower-case letters, digits and `_`, starting with a letter. |
| `what` | One of the readings in the table below. Its source has to be in the module's `reads=` line. |
| `which` | Which drive, adapter or core, where there are several (see below). Empty for the usual one. |
| `sample` | What previews show: a number in the reading's unit, or the words for a name. Up to 40 letters are kept; for what is playing up to 80, as much as the real thing is told in. |

| `what` | Source | Unit | As text | `which` |
| --- | --- | --- | --- | --- |
| `cpu.load` | `cpu` | % | `37` | |
| `cpu.core` | `cpu` | % | `37` | The core's number, from 1 (of the first 64). To draw them all, see [Every processor core](#every-processor-core). |
| `cpu.cores` | `cpu` | count | `8` | |
| `memory.used`, `memory.free`, `memory.total` | `memory` | GB | `12 GB` | |
| `memory.load` | `memory` | % | `62` | |
| `memory.commit` | `memory` | GB | `30 GB` (what programs have asked for, out of what Windows can give) | |
| `battery.charge` | `battery` | % | `80`; not known without a battery | |
| `battery.left` | `battery` | hours | `2:14`; not known on mains or while Windows has no estimate | |
| `battery.mains` | `battery` | 1 or 0 | `mains` or `battery` | |
| `uptime` | none needed | hours | `3d 4h`, `4h 12m`, `12m` | |
| `drive.free`, `drive.used`, `drive.total` | `drives` | GB | `412 GB`, `1.8 TB` | A drive. |
| `drive.load` | `drives` | % | `16` (how full) | A drive. |
| `drive.name` | `drives` | | `C:` | A drive. |
| `drives` | `drives` | count | `3` (the fixed drives) | |
| `network.down`, `network.up` | `network` | MB/s | `2.4 MB/s`, `310 KB/s` | An adapter. |
| `network.name` | `network` | | `Wi-Fi` | An adapter. |
| `disk.read`, `disk.write` | `disk` | MB/s | `16 MB/s` | A disk. |
| `disk.busy` | `disk` | % | `12` (the share of the time it is at work) | A disk. |
| `gpu.load` | `gpu` | % | `24` (its busiest kind of work, as Task Manager shows it) | A card. |
| `gpu.memory` | `gpu` | GB | `2.8 GB` (of the card's own memory, in use) | A card. |
| `gpu.total` | `gpu` | GB | `16 GB` (the card's own memory in all); not known for a card with none of its own. Since WinEx 0.2.1: an earlier one refuses a module that names it. | A card. |
| `gpu.name` | `gpu` | | `NVIDIA GeForce RTX 5080` (up to 40 letters) | A card. |
| `gpu.temp` | `gpu` | °C | `54°`; not known where the card's driver does not tell Windows | A card. |

How long the machine has been on (`uptime`) is time, like the clock: it
needs no source and is not gathered by anything.

**Which one.** A drive is its letter (`D` or `D:`), or a number: `2` is
the second fixed drive, in the order of their letters. Nothing is the
drive Windows is on. An adapter is its name as Windows shows it
(`Wi-Fi`), or a number in the order of the names. Nothing is the adapter
the internet goes by. A disk is the letter of a drive on it, or the
number Windows gives the disk (from 0, as Disk Management has it);
nothing is all disks together. A graphics card is a number: `1`, or
nothing, is the card with the most memory of its own, `2` the next. A
drive (and with it a disk) or an adapter can be left to the user: `{opt:key}` names
a `text` option of the module, and a `list` line makes that option a
drop-down WinEx fills:

```
option=disk,text,Drive,
list=disk,sys:drives
option=card,text,Adapter,
list=card,sys:adapters
```

`sys:drives` offers the letters of the fixed, removable and network
drives; `sys:adapters` the adapters that are up. The first entry of
either stands for the usual one. To show several, declare one reading
for each place (`drive.free,1`, `drive.free,2`, ...) and let the lines
of those that are not there hide themselves with `?sys:key`.

**In text.** `{sys:key}` is the reading as the table shows it. The number
alone is `{sys:key.n}` and the unit alone `{sys:key.u}`, for setting one
large and the other small. A reading that is not known (yet, or because
there is no such drive) reads `--`, and a line whose colour ends in
`?sys:key` shows only while it is known (`?!sys:key`: while it is not).

**In the shader.** Each reading is a `float4` under the name `sys_<key>`:

| Part | Holds |
| --- | --- |
| `.x` | The value in the reading's unit: %, GB, MB/s, a count, hours, °C. |
| `.y` | Its share of the whole, 0 to 1: of 100%, of the drive, of the memory, of the graphics card's own memory, of 100 °C. For a speed, of the fastest it has been of late (a network's never under 100 KB/s, a disk's never under 1 MB/s), so a bar has something to be full at. |
| `.z` | The whole, in the same unit. |
| `.w` | 1 once the reading is known, else 0 (and the rest 0). |

```hlsl
float full = step(uv.x, 1.0 - sys_free.y) * sys_free.w;
```

**No temperatures but the graphics card's.** The processor's and the
disks' cannot be read without a driver of WinEx's own or without
running as administrator, and WinEx has and does neither.

**How it is gathered.** Once a second, a drive every fifteen seconds and
the graphics cards every other second, on a thread of WinEx's own that runs only while a module on
the desktop has a reading; only the sources those readings are of are
gathered, and only the drives they name are asked. A drive that does
not answer (a network drive that is away) leaves its own reading at
`--` and holds up nothing else. Readings are shown as `--`, not as an
old value, once a drive has not answered for a minute and a half.

**What stays on the machine.** A reading can be drawn and written on
the widget, and that is all. It cannot be put into an address, a header
or a condition of anything the module asks [online](#online-data): a
manifest that has `{sys:...}` in such a line is refused.

### Every processor core

A reading is one core, and a module can have 24 readings: too few for a
bar for each core of many a processor. A `cores=` line gives the shader
all of them at once, up to 64, and uses up no reading. It is for widgets
and backgrounds alike, and it needs `format=25` and `reads=cpu`.

```
format=25
reads=cpu
cores=62,18,44,9,81,27,35,12
```

The numbers are what previews show: how busy each core is, in %, 1 to 64
of them. How many you write is how many cores a preview has; on the
desktop it is the cores of the machine, whatever the line says.

| In the shader | Type | Holds |
| --- | --- | --- |
| `wx_core(i)` | `float` | How busy core `i` is, 0 to 1. Counted from `0` (the reading `cpu.core,1` is `wx_core(0)`). 0 for a core that is not there. |
| `wx_core_count()` | `float` | How many cores there are, up to 64. 0 until they are known, for a moment after the module is put on the desktop. |

```hlsl
float count = max(wx_core_count(), 1.0);
float bar = floor(uv.x * count);                       // which core this is
float full = step(1.0 - wx_core(bar), uv.y);           // filled from the bottom
float gap = step(0.15, frac(uv.x * count));            // room between bars
```

- **Asked for by the line, not by the shader.** The cores are looked at
  only while a module with the line, or with a `cpu.core` reading, is on
  the desktop. One that reads `cpu` for the load alone costs no look at
  them. A shader that calls `wx_core` without the line gets 0, and
  `winex --modules` warns of it.
- **A core here is a logical processor**, as Task Manager counts them. On
  a machine with more than 64, Windows keeps them in groups, and WinEx is
  told of one group only: at most 64, and `wx_core_count()` is how many
  are in that group, not in the machine.
- **They stay in the shader.** There is no `{...}` for them, so they can
  be part of no text and of nothing a module asks [online](#online-data).
- WinEx 0.6.0 refuses a module with `format=25` as made for a newer
  WinEx.

### The last few minutes

A module can have WinEx remember some of its readings, for a graph:

```
format=27
reads=network
reading=down,network.down,,2.4
reading=up,network.up,,0.31
history=down,120
history=up,120
```

`history=key,seconds` or `history=key,seconds,sample`:
With `format=30`, `key` may also be `net:<value>` for a numeric online
value (`history=net:rx,180`, defining `past_rx` in the shader): it is
recorded whenever its fetch refreshes (with gap/hold windows scaled to
the fetch interval and gaps recorded whenever the module is not live).

| Part | Meaning |
| --- | --- |
| `key` | One of the module's readings: a number that goes up and down. Not a name, what is playing, or how long the machine has been on. |
| `seconds` | How long it is remembered: 10 to 600. |
| `sample` | What previews show, 2 to 60 numbers with `\|` between them, oldest first, in the unit of `sys_<key>.x`. Left out, WinEx makes up a curve that ends at the reading's sample, the same one every time. |

A module can have up to 4. The shader reads them by `past_<key>`:

| In the shader | Holds |
| --- | --- |
| `wx_past(past_down, x)` | What the reading was, in the unit of `sys_down.x`: `x` is 0 at the oldest and 1 at the newest, smooth in between. |
| `wx_past_known(past_down, x)` | 1 where that is known, 0 where it is not. `wx_past` gives 0 there, so ask this to tell it from a real 0. |
| `wx_past_high(past_down)` | The highest value in the time shown, for a graph that scales itself. It glides to a new one. 0 while nothing is known. |
| `wx_past_seconds(past_down)` | How many seconds it goes back. |
| `wx_graph(color, q, box, past_down, range, tens, paint, soft)` | `color` with a filled line graph laid over it: `box` is left, top, width and height in the units of `q`, `range` the values at its foot and its top. With `tens` at 0 the scale is even; at 1 it has a step for each tenfold, and both ends must be above 0. It draws nothing where nothing is known. |
| `wx_graph_share(value, low, high, tens)` | How far up such a graph a value is, 0 to 1. |

```hlsl
// Scales itself, and stays low while there is next to nothing:
float2 range = float2(0.0, max(0.1, wx_past_high(past_down) * 1.05));
color = wx_graph(color, q, float4(20, 60, 260, 40), past_down, range, 0.0, accent, soft);
// The same speed always as high: 10 KB/s to 1 GB/s.
color = wx_graph(color, q, box, past_down, float2(0.01, 1000.0), 1.0, accent, soft);
// A percentage:
color = wx_graph(color, q, box, past_load, float2(0.0, 100.0), 0.0, accent, soft);
```

- **Remembered only while asked for.** A reading is remembered while a
  module on the desktop has the line for it, and forgotten when the last
  such module goes. Two that ask for the same reading of the same drive
  or adapter share one history, as long as the longer asks.
- **In memory only.** It is never written to a file, a restart begins
  empty, and there is no `{...}` for it, so it can be part of no text and
  of nothing a module asks [online](#online-data).
- **A gap is a gap.** Where the machine slept, or a reading was not there
  for a while, nothing is known, and no line is drawn across.
- **It goes on through a change of settings** and while a full-screen
  window hides the desktop. Choosing another adapter or drive starts that
  one's history anew.
- **It moves smoothly**, so its right edge is a little over 2 seconds
  behind the present (3 for more than 300 seconds): both ends of the
  piece that comes in are known by then. With Windows' animation effects
  off it moves by whole steps, once a second or every two.
- The points are a second apart, or two for more than 300 seconds, where
  each is the middle of both.
- `winex --render <module> out.bmp history=started` draws a module as it
  is a while after a start, `history=slept` with a gap in the middle.
- WinEx 0.6.2 refuses a module with `format=27` as made for a newer
  WinEx.

### The sound

A module that names `audio` in its `reads=` line is told how loud the
sound playing on the computer is, by pitch: what a visualizer draws from.
It is for widgets and backgrounds alike, and it needs `format=19`.

```
format=19
reads=audio
```

**The user is asked first.** When such a module is put on the desktop,
WinEx asks whether it may read the sound, and keeps the answer
either way. Until the answer is yes, and whenever it is no, the module
is on the desktop all the same and everything below is 0: draw something
that looks right in silence. The answer is for the module (every widget
of it), is shown and changed in the module's options window, and is
forgotten when the module is removed or replaced by one from somewhere
else. `winex --sound` lists the answers.

**In the shader:**

| Name | Type | Holds |
| --- | --- | --- |
| `wx_band(i)` | `float` | How loud band `i` is, 0 to 1. There are 64 bands, `0` the lowest pitch (40 Hz) and `63` the highest (16 kHz), each a like step higher than the one before, as the ear hears pitch. |
| `wx_spectrum(x)` | `float` | The same along a line: `x` = 0 is the lowest pitch and 1 the highest, smooth from one band to the next. For any number of bars, or a curve. |
| `sound.x` | `float` | How loud it is overall, 0 to 1. |
| `sound.y`, `sound.z`, `sound.w` | `float` | The bass (up to 250 Hz), the middle, and the treble (from 4 kHz), 0 to 1 each. |
| `sound_peak` | `float` | The loudest moment of late as it really is: 1 is as loud as sound can be. It jumps up and sinks back over about a second. |
| `sound_on` | `float` | 1 while the sound is being listened to for this module, else 0: not allowed, or no output to listen to. Silence alone is `sound_on` 1 with everything else 0. |

`sound`, `sound_peak` and `sound_on` exist only in the shader of a
module that reads `audio`; `wx_band` and `wx_spectrum` are there for
every module and give 0 to one that does not.

- **They are ready to draw.** Every level rises at once with the sound
  and falls back over about a quarter of a second, so a bar drawn
  straight from `wx_band` moves as a bar should. A module needs no
  memory of the frame before, and has none.
- **They follow the music, not the volume.** The bands, `sound.x` and
  the bass, middle and treble are told against how loud the sound has
  been over the last seconds, so music played quietly moves a module as
  much as music played loud. Only `sound_peak` is the true loudness.
  Very faint sound (the hiss of an idle device) is not made up for.
- **New about sixty times a second** while sound plays.
- **Not in text.** There is no `{...}` for the sound in a `text=` line:
  text is written once a second, which is no use for sound.
- **Pictures show made-up levels.** The module's card in Settings and
  the Store, and `winex --render`, draw it with a made-up spectrum that
  moves with `time`; nothing is listened to for a picture.

**What is listened to, and what is not.** The sound as it goes to the
default output of Windows (speakers or headphones; when the user picks
another, WinEx follows). Not the microphone. It is listened to only
while a module that reads `audio` and was allowed to is on the desktop,
and let go of when the last one leaves. It is turned into the levels
above at once, on a thread of its own, and only those levels leave that
thread: the sound itself is never kept, written anywhere or handed to a
module, and there is no waveform. Like every reading of the machine, the
levels cannot be part of anything a module asks [online](#online-data).

A working module, `soundbars`. Its `module.txt`:

```
format=19
name=Sound bars
kind=widget
author=Example
version=1.0
description=The sound that plays, as bars by pitch.
category=Sound
size=360x160
reads=audio
option=bars,slider,Bars,32,8,64
option=tint,colour,Colour,accent
```

and its `module.hlsl`:

```hlsl
// Bars for the sound that plays: low pitches on the left, high on the
// right. `reads=audio` in module.txt is what gives a shader `sound` and
// the bands; until the user allows the module, all of it is 0.

float4 widget(float2 uv, float2 px)
{
    float3 color = float3(0.04, 0.04, 0.05);

    // Which bar this pixel is in, and where across it.
    float count = max(opt_bars, 1.0);
    float bar = floor(uv.x * count);
    float across = frac(uv.x * count);

    // How loud the sound is at that bar's pitch, 0..1.
    float loud = wx_spectrum((bar + 0.5) / count);

    // The bar stands on the bottom edge, with a gap to the next.
    float height = 0.06 + 0.86 * loud;
    float lit = step(1.0 - uv.y, height) * step(0.15, across) * step(across, 0.85);

    // Brighter towards the top, and a little with the bass.
    float3 tint = lerp(opt_tint, highlight, saturate(1.0 - uv.y));
    color = lerp(color, tint * (0.75 + 0.5 * sound.y), lit);

    // Dim while nothing is listened to for this widget.
    color *= lerp(0.45, 1.0, sound_on);
    return float4(color, 0.92);
}
```

### What is playing

A module that names `media` in its `reads=` line is told what is playing
on the computer, and its [regions](#regions-buttons-on-a-widget) can
play, pause and skip it: a now-playing widget. It needs `format=21`.

```
format=21
reads=media,pointer
picture=cover.jpg
reading=title,media.title,,Night Ferry
reading=artist,media.artist,,The Lanterns
reading=sub,media.subtitle,,
reading=at,media.position,,83
reading=of,media.length,,217
reading=toggle,media.cantoggle,,yes
reading=next,media.cannext,,yes
reading=prev,media.canprevious,,yes
text=122,14,17,left,semibold,white?sys:title,{sys:title}
text=122,38,13,left,regular,dim?sys:artist,{sys:artist}
text=122,38,13,left,regular,dim?sys:sub&!sys:artist,{sys:sub}
text=122,14,15,left,regular,dim?!sys:title,Nothing is playing
text=326,88,11,right,regular,dim?sys:of,{sys:at} / {sys:of}
region=back,122,82,28,28,media:previous?sys:prev
region=play,156,82,28,28,media:toggle?sys:toggle
region=skip,190,82,28,28,media:next?sys:next
```

It is what Windows itself says is playing: the same that the volume
flyout and the lock screen show, from any app that tells Windows (music
players, browsers, video players). Where several apps play, it is the
one Windows calls current.

**The user is asked first**, as for [the sound](#the-sound), and in
words of its own: the module would learn what the user listens to and
watches, in any app, and could play, pause and skip it. One question
covers the reading and the buttons. Until the answer is yes, and
whenever it is no, the module is on the desktop all the same, nothing
below is known and its buttons do nothing: draw something that looks
right with nothing playing. The answer is for the module, is shown and
changed in its options window, and is forgotten when the module is
removed or replaced by one from somewhere else. `winex --media` lists
the answers. A module that reads `audio` as well is asked each in turn.

**Readings.** What plays is asked for as [readings by
name](#readings-by-name), and used as they are: `{sys:key}` in a line of
text, `?sys:key` to show a line or have a region only while it is known,
`sys_<key>` in the shader.

| Reading | Unit in the shader | As text | Known |
| --- | --- | --- | --- |
| `media.title` | | `Night Ferry` (up to 80 letters, then cut with `…`) | While something is there to play. |
| `media.artist` | | `The Lanterns` | Where the app says. Where it names only whose album it is, that. |
| `media.subtitle` | | A second line some apps give; of a video, often what it is from. | Where the app says. |
| `media.albumartist` | | Whose album it is, where the app says so apart from the artist. | Where the app says. |
| `media.album` | | `Harbour Lights` | Where the app says. |
| `media.app` | | The name of the app that plays it, as the Start menu has it. | While something is there. |
| `media.state` | 1 playing, 0 paused | `playing` or `paused` | While something is there. |
| `media.playing` | 1 | `playing` | Only while it plays: `?sys:key` of it shows a line only then. |
| `media.paused` | 1 | `paused` | Only while it is paused or stopped. |
| `media.type` | 1 music, 2 video, 3 image | `music`, `video` or `image` | Where the app says what kind of thing it plays. |
| `media.music`, `media.video` | 1 | `music`, `video` | Only while it is of that kind: `?sys:key` shows a line only for music, or only for video. |
| `media.cantoggle`, `media.cannext`, `media.canprevious` | 1 | `yes` | Only while the app will take that button. See Buttons below. |
| `media.position` | seconds | `1:23`, `1:02:05` | Where the app says how long it is. In the shader `.y` is its share of the length, `.z` the length. |
| `media.length` | seconds | `3:37` | Where the app says. |

**Apps differ in what they tell.** A music player mostly gives a title,
an artist, an album and a length. A video player may give a title alone,
or the name of the show as the subtitle, the artist or the album, and
often no length. Every reading is known only where the app gave it, so
make each line wait on its own reading (`?sys:artist`, and
`?sys:sub&!sys:artist` for a line that stands in the same place: the
artist of a song, or what an episode is from). A video player may give a
timeline of all noughts while it plays, which is no timeline. An app
that gives no length gives no position either: `media.position` and
`media.length` are then not known (not known and nought), a line that
waits on either hides, `sys_<key>.w` is 0 and `media_progress` is 0.
Hide the bar by the length's `.w`. `winex --media now` lists everything
Windows says of every app that plays, to see what one gives.

None takes a "which one". With nothing playing (no app has anything, or
what it has has no title) none of them is known: every `?sys:` line
hides, every region that waits on one is gone, and `sys_<key>.w` is 0.
Readings come when Windows says something changed, not by asking over
and over; how far in it is, between two such tellings, is worked out
from the clock, so `{sys:at}` moves once a second and the bar below
every frame.

**In the shader**, for a module that reads `media` only:

| Name | Type | Holds |
| --- | --- | --- |
| `media_on` | `float` | 1 while something is there to play, else 0. |
| `media_playing` | `float` | 1 while it plays, 0 paused. |
| `media_progress` | `float` | How far in it is, 0 to 1, moving smoothly; 0 where the app does not say. For a progress bar. |
| `media_cover` | `float` | 1 while what plays has a cover picture. |
| `cover`, `cover_sampler`, `cover_size` | `Texture2D`, `SamplerState`, `float2` | The cover, to sample: `cover.Sample(cover_sampler, uv)`. Its longest side is at most 512 pixels; `cover_size` is its size, to crop it square. |

**The cover** comes where a module's picture does (`cover` is another
name for `wallpaper`). While there is none (`media_cover` 0: nothing
plays, the app gave no picture, or the user said no) `cover` is the
module's own `picture=` file if it has one, and otherwise not worth
sampling: draw a tile of your own by `media_cover`. A module that reads
`media` cannot fetch a picture online as well (`image=`).

**Buttons.** Three actions for `region=` lines, each needing
`reads=media`:

| Action | A click on the region |
| --- | --- |
| `media:toggle` | Plays if it is paused, pauses if it plays. |
| `media:next` | Skips to the next one. |
| `media:previous` | Skips to the previous one (in most apps, first back to the start of this one). |

They are asked of the same app the readings are of, through Windows, as
the media keys of a keyboard would; no key is pressed. An app may not
take one (a radio stream has no next): then nothing happens. There is no
seeking and no volume.

Many apps do not take every button: a video player often has no next and
no previous. `media.cantoggle`, `media.cannext` and `media.canprevious`
are known only while the app says it will take that one. Declare a
reading of each and end the region with it (`media:next?sys:next`), so
that the button is there only when a click on it would do something, and
draw it faint by `sys_next.w` when it is not. (`hit_<key>` stays 0 on a
region that is not there.) Draw play or pause by `media_playing`.

**In previews** (`--render`, Settings, the Store's pictures) nothing
is read: each reading shows its sample, the bar stands at 38% (a
position's share is 38% whatever its sample: pick samples that agree,
like `83` of `217`), `media_playing` and `media_on` are 1, and the
module's own `picture=` stands in for the cover with `media_cover` 1.
To see how a line [held to a width](#a-width-for-a-line) ends, give its
reading a sample longer than the line has room for.
**Use invented names and a picture of your own making**: no real artist,
song, album or cover.

**It never goes online.** Nothing of what plays can be put in an
address, a header or anything else a module asks online: such a line is
refused when the module is read. A module that reads `media` may still
go online for something else.

**What it costs.** Nothing while no module that reads `media` is on the
desktop: there is no thread and WinEx does not ask Windows about media
at all. With one that is allowed, a thread waits for Windows to say that
something changed, and reads again then. It lets go when the last such
module is taken off the desktop or refused.

A whole widget (the manifest above goes with it):

```hlsl
float bar_(float2 p, float2 centre, float2 half_size)
{
    return wx_fill(wx_box(p, centre, half_size, 0.5), 1.0);
}

float4 widget(float2 uv, float2 px)
{
    float2 p = uv * float2(340.0, 120.0);
    float3 color = float3(0.05, 0.05, 0.06);

    // The cover, cropped to a square; a plain tile while there is none.
    float2 c = (p - float2(10.0, 10.0)) / 100.0;
    float2 fit = cover_size / max(min(cover_size.x, cover_size.y), 1.0);
    float3 art = cover.Sample(cover_sampler, (c - 0.5) / fit + 0.5).rgb;
    float box = wx_fill(wx_box(p, float2(60.0, 60.0), float2(50.0, 50.0), 8.0), 1.0);
    color = lerp(color, lerp(float3(0.10, 0.10, 0.12), art, media_cover), box);

    // How far in it is, where the app says how long it is.
    float track = bar_(p, float2(224.0, 72.0), float2(102.0, 1.5));
    color = lerp(color, accent, track * step(p.x, 122.0 + 204.0 * media_progress) * sys_of.w);

    // The play button: lit under the mouse, more when pressed, and only
    // while the app will take it.
    float disc = wx_fill(wx_circle(p, float2(170.0, 96.0), 13.0), 1.0);
    color = lerp(color, accent, disc * (0.10 + 0.15 * hit_play) * sys_toggle.w);
    return float4(color, 0.94);
}
```

### The volume

A module that names `volume` in its `reads=` line knows how loud Windows
plays, and a widget can have regions that change it: the same volume as
that of the taskbar.

```
format=27
kind=widget
size=280x80
reads=volume,pointer
reading=level,volume.level,,40
reading=muted,volume.muted,,no
reading=device,volume.device,,Speakers
region=bar,20,50,200,14,volume:slide
region=mute,240,44,26,26,volume:mute
text=20,18,11,left,regular,dim,{sys:device}
text=266,14,16,right,light,white?!sys:muted,{sys:level.n}
text=266,14,16,right,light,dim?sys:muted,muted
```

| Reading | `.x` | Text |
| --- | --- | --- |
| `volume.level` | 0 to 100, and its share of that in `.y` | `40`, unit `%` |
| `volume.muted` | 1 while muted, else 0 | `yes`, or nothing: for `?sys:muted` and `?!sys:muted` |
| `volume.device` | 0 | The name of what Windows plays through. |

`.w` is 0 with nothing to play through, as it is for every reading that
is not known. `history=level,60` works on the level.

| Action | What it does |
| --- | --- |
| `volume:slide` | Pressed, the volume goes straight to that place, and then follows the mouse until the button is let go of, along the longer side of the region: from left to right, or from the bottom to the top. The wheel works on it too. |
| `volume:mute` | A click mutes, or ends that. |
| `volume:up`, `volume:down` | A click is a step of 2%. The wheel works on both. |

- **Only by the user's hand.** A click, a drag or the wheel on a region
  is the one way to the volume. A shader has none, and a manifest cannot
  name a level: there is no `volume=80`.
- **Turned up while muted**, it is heard again, as with the keys of a
  keyboard.
- **It follows Windows** to other headphones or speakers. A drag that is
  going on then ends, so that a level meant for the one is never set on
  the other.
- **While it is held** `hit_<key>` is 2 (with `reads=pointer`), also when
  the mouse has left the region.
- A press goes to Windows when in doubt, as told in
  [Regions that change an option](#regions-that-change-an-option).
- **What it costs.** Windows says when the volume changes; WinEx does not
  ask over and over, and nothing at all happens while no module that
  reads `volume` is on the desktop.

## The wx_ library

Drawing helpers for shapes, clock faces and numbers. A shape is described
by a **distance**: how far a point is from it, negative inside. Turn a
distance into coverage (0 to 1) with `wx_fill` or `wx_stroke`, and stack
colours with `wx_over`.

| Function | Gives |
| --- | --- |
| `wx_fill(d, soft)` | Coverage of a shape, its edge smoothed over `soft`. Use about 1.5 pixels: `1.5 / resolution.y` when working in units of height. |
| `wx_stroke(d, width, soft)` | Coverage of an outline `width` wide on the shape's edge. |
| `wx_glow(d, reach)` | A glow fading with distance outside the shape. |
| `wx_circle(p, centre, radius)` | Distance to a circle. |
| `wx_box(p, centre, half_size, radius)` | Distance to a box with rounded corners. |
| `wx_segment(p, a, b)` | Distance to the line from `a` to `b`. Subtract a thickness to give it width: `wx_fill(wx_segment(p, a, b) - 0.01, soft)`. |
| `wx_turn(p, centre)` | How far round the clock `p` is: 0 at twelve, 0.25 at three, clockwise to 1. |
| `wx_hand(centre, turn, length)` | The point at `turn` round the clock, `length` from the centre. A clock hand is `wx_segment(p, centre, wx_hand(centre, clock.y / 60.0, 0.3))`. |
| `wx_arc(p, centre, radius, amount)` | Distance to an arc from twelve o'clock clockwise for `amount` of a turn: a progress ring. |
| `wx_digit(p, digit)` | Distance to one seven-stroke digit in a cell 1 wide and 2 tall. |
| `wx_number(p, origin, height, value, digits)` | Distance to a whole number with leading zeros (at most 8 digits), `origin` its top-left corner. |
| `wx_number_width(height, digits)` | How wide `wx_number` draws, for centring. |
| `wx_over(under, color, coverage)` | `color` laid over `under` with the given coverage. Start from `float4(0, 0, 0, 0)` in a widget. |
| `wx_graph(...)`, `wx_past(...)` | A graph of the last few minutes: see [there](#the-last-few-minutes). |
| `wx_hover()` | 1 while the mouse is over the widget, otherwise 0. |

Constants: `WX_PI`, `WX_TAU`.

Every library name starts with `wx_` or `WX_`. Do not start your own
function names that way, so future additions cannot clash with them.

## A size that follows the options

A widget's size can depend on what its options are set to and on how
many of its buttons are filled. Two lines do it, and they are made for
two things: how large the icons are, and how many buttons show.

**How large: `scale=`.** One option makes the whole widget larger or
smaller: its size, every `text` and `region` measure, and the shader's
unit, all at once. Nothing else in the module changes.

```
option=icons,choice,Icon size,medium,small|medium|large
scale=icons,0.8,1,1.25
```

A number for each name of the choice, 0.25 to 4. `scale=zoom` alone,
for a slider option, uses the slider's value. The user's own Alt+wheel
size is on top of it.

**What shape: `size=` with a condition.** Besides its plain `size=`, a
widget can have up to 24 sizes that wait on a [condition](#conditions).
The first one that holds is its size; the plain one when none does.

```
option=count,choice,Buttons,6,4|6|8|12
size=444x104
size=308x104?count=4
size=580x104?count=8
size=852x104?count=12
region=b7,426,10,68,84,launch:7?count>=8
text=460,72,11,center:64,regular,dim?names&launch:7.name&count>=8,{launch:7}
```

`text` and `region` lines stay where they are written, measured from
the top left corner in the same units, so a layout that grows to the
right or downwards needs each line once, with the condition from which
it is there. A layout that moves things needs a line for each place.
`size=300x92?launch<=4` sizes a widget by how many of its buttons are
filled.

**The shader** is told the size it now has: `wx_units.xy` is the
widget's size in its own units, so

```hlsl
float unit = resolution.x / wx_units.x;     // pixels of one unit
float2 p = px / unit;                       // this point in units
float card = box(p - wx_units.xy * 0.5, wx_units.xy * 0.5, 18.0);
```

draws a frame that hugs whatever size holds.

**Where it stays.** A widget whose size changes stays where its anchor
holds it, as when the screen changes: one in the left third of the
screen keeps its left edge, one in the right third its right edge, one
in the middle third its middle; and the same up and down. A dock at the
bottom middle grows to both sides; a side dock against the right edge
grows away from it. (The anchor is the manifest's until the user drags
the widget, and then the part of the screen it was left in.)

In pictures (Settings, the Store) a widget has the size its options
give it as they come, with made-up buttons. WinEx 0.5.0 and earlier
refuse a module with `format=24` as made for a newer WinEx.

## Placing widgets

A widget starts where its manifest says. On the desktop, hold **Alt** and
drag a widget to move it, or hold **Alt** and turn the mouse wheel over
it to make it larger or smaller. A dragged widget remembers the part of
the screen it was left in (a corner, an edge or the middle), so it stays
there when the resolution changes.

The same from the command line:

```powershell
winex --widget clock place bottom-right 40 40          # anchor, then offset
winex --widget clock place top-left 20 20 1.5          # ... and 1.5 times the size
winex --widget clock place top 0 30 1 2                # ... on the second monitor
```

Offsets push the widget away from the anchored edges, into the screen.
Monitors are counted from 1, left to right. Sizes and offsets scale with
the monitor's display scaling, and widgets stay clear of the taskbar.

Placements are kept in `%APPDATA%\WinEx\widgets.txt`, one
`id=anchor,x,y,scale,monitor` per line; the running program follows edits
to that file. Which widgets are shown is the `widgets` setting
(`winex --set widgets clock,meters`); later ones are drawn on top.

## Sharing: .winex packages

```powershell
winex --pack clock                 # writes clock.winex
winex --install clock.winex        # on another machine
winex --install clock.winex --replace
winex --install D:\work\mything    # a folder installs the same way
```

A package is a single text file, readable in any editor before you install
it:

```
WinEx module package 1
id: clock
--- file: clock.hlsl
float4 widget(float2 uv, float2 px)
...
--- file: module.txt
format=1
...
--- file: face.png (base64)
iVBORw0KGgoAAAANSUhEUgAA...
--- end
```

- Line 1 names the format and its version; line 2 gives the module id.
- Each `--- file: name` line starts a file; text files follow as they are,
  pictures as base64.
- `--- end` must be the last line, so a package cut short in transit is
  refused instead of half-installed. An update never deletes before
  the new folder stands: the old one is moved aside, the new one moved in,
  and if the folder is in use the update is refused and the old module
  left whole. What a cut-off install leaves behind is cleared up the next
  time WinEx starts.
- A text file inside a module cannot have a line starting with `--- `.

Installing checks everything before writing anything, writes to a
temporary folder and moves it into place in one step.

A module installed this way is a **local** one, whoever its manifest says
made it: it is marked **Local** on its card, and no collection will
replace it afterwards. Installing over a module that is already there
takes `--replace`, as before; if the one replaced came from somewhere
else (a collection), the new module starts with nothing that was kept
under that id: not the options set for it, not its online approval, not
the devices trusted for it.

## Commands

| Command | Does |
| --- | --- |
| `winex --modules` | Lists installed modules, their state and folders, where each was installed from, and what is wrong with broken ones. |
| `winex --fetch [address\|folder]` | Gets the modules that are missing from the three official collections (widgets, wallpapers, lockscreens), or from one named, and updates the ones that came from that same collection. One whose files are not all [the ones listed](#old-and-mixed-files) yet is left as it is and said to be not ready. A module that came from anywhere else is left as it is and listed as skipped, with why. Settings offers the same as a button. |
| `winex --index <folder>` | Writes the `index.txt` and `catalog.txt` of a collection from the modules in it, and draws the previews that are missing. |
| `winex --library` | Opens Settings on the Widgets page. |
| `winex --new-module <background\|widget\|lockscreen> <id>` | Creates a working module to edit. |
| `winex --install <folder\|file.winex> [--replace]` | Installs a module. |
| `winex --pack <id\|folder> [out.winex]` | Packs a module into one file. |
| `winex --widget <id> on\|off` | Shows or hides a widget. |
| `winex --widget <id> place <anchor> [x y] [scale] [monitor]` | Moves a widget. |
| `winex --effect <id>` | Uses a background module (or a built-in background). |
| `winex --set effect_2 <id>` | Uses it on the second monitor only. |
| `winex --render <id\|folder> <out.bmp> [width height seconds]` | Draws one frame to a file. A module can be named by its folder, without installing it. What it reads online is shown by its samples. With `scroll=6.5`, text that scrolls is as it is after so many seconds; with `history=started` or `history=slept`, graphs are as after a start or a sleep; with `until=-3d` or `until=none`, countdowns are as three days after the date, or with none set; with `progress=0.65`, a lock screen is drawn mid-close. |
| `winex --online [allow\|revoke\|fetch <id>]` | Lists the modules that go online, or allows one, takes that back, or asks its sites now. |
| `winex --sound [allow\|refuse\|forget <id>]` | Lists the modules that read how loud the sound is and whether each may, or gives or forgets the answer for one. |
| `winex --media [allow\|refuse\|forget <id>]` | The same for the modules that read what is playing. |
| `winex --launch <widget>` | Lists the widget's buttons and what the user put in them. They are set in the widget's options window only. |
| `winex --media now` | Lists everything Windows says of every app that has something to play: title, subtitle, artist, album artist, album, kind, status, timeline, which buttons it takes, and which one is current. It only looks. |
| `winex --online trust\|forget <id> <device>` | Trusts the certificate of the device a module's option points at, or forgets it. |

To remove a module, use the bin on its card in the Store (it
asks first: its options, its online approval, whether it may read the
sound and the devices it trusted are cleared with it), or switch it off and delete its folder.

## Collections

A collection is a folder of module folders with an `index.txt` and a
`catalog.txt` beside them, kept somewhere WinEx can read it: in practice
a repository.

```
widgets\
  index.txt
  catalog.txt
  previews\
    clock.jpg
    weather.jpg
  clock\
    module.txt
    clock.hlsl
  weather\
    ...
```

WinEx looks in three official collections, named by the settings
`widgets_source`, `wallpapers_source`, and `lockscreens_source`. Each is an
`https://` address the files sit under, a folder on this computer (a
checkout of the repository), or `none`.

### Looking through a collection: the Store

The **Store** page of Settings shows what the collections hold before any of
it is installed: for each module its picture, name, version, author and
description, from the collection's [catalog](#the-catalog-and-the-previews).
Only that is fetched; a module's own files are not, and no shader of it
runs, until you get it.

- **Get** installs one module, **Update** its newer version, the bin
  removes it. **Get the whole Store** does what `winex --fetch` does, once
  you have said yes to how many that is.
- Type to search (name, id, author, category, description; every word
  has to be found), or pick a category. Twenty-one cards show at first
  and more as you scroll, and only the pictures of the cards that show
  are fetched.
- A module is offered as an **update** when the collection's version is
  greater than the installed one, number by number (`1.12` over `1.4`).
  WinEx looks for that once a day in the collections you have (setting
  `store_check`, on by default; the switch is in the Store's footer) and
  says how many there are on the Store page and in the tray menu. Nothing
  is installed by it.
- The cards come in three groups, each by name from A to Z: first
  what has a newer version waiting, then what is not installed, then
  what is. A box in the row sorts them by name from Z to A instead, or by
  when they were last updated, newest or oldest first (setting
  `store_sort`: `name`, `name_desc`, `newest` or `oldest`); by date, only
  what has a newer version waiting is kept apart, at the top. A module you get or update keeps its place while you look,
  and is in its new group the next time the list is made (a search, a
  choice in a box, coming back to the Store).
- One row at the top narrows the list: a box for the kind
  (**Widgets**, **Backgrounds**, **Lockscreens** or **Everything**), a box
  for the category (each with how many modules it has), a box for what to
  show, and the search. The Store shows one kind at a time, as the
  other pages do. It opens on the kind last chosen in the box
  (setting `store_kind`: `widgets`, `backgrounds`, `lockscreens` or `all`; widgets at
  first). The categories, the counts, the search and what is newer are
  all of the kind that shows; newer versions waiting in the other kinds
  are said on the closed box (`All · 1 update · 2 in Backgrounds`), and
  the Store page's badge counts them all. **Get the whole Store** in the
  footer gets every kind, whichever shows. A box opens on a list; click a line, or use the arrows and
  Enter; Esc closes it.
- What to show is **All**, **Not installed** or **Updates**. Not
  installed leaves out what you have already, so that only what you
  could get is listed; a module with a newer version waiting still
  shows, and a module you get leaves the list once it is installed. It
  is kept as the setting `store_hide_installed` (off by default).
  Updates lists only what has a newer version; how many there are is
  said on the closed box and beside Store in the list of pages.
- Each time you come to the Store (Settings opened on it, or its page
  chosen) the collections are read again in the background, though not
  sooner than 45 seconds after the last time. The list you had stays
  until the answer is there and then changes in place, where you were:
  new modules appear, versions and Update buttons follow, withdrawn
  modules go. The status bar says `Looking for what is new…` and then
  what changed (`3 new in the Store.`), or nothing if nothing did. This
  happens with `store_check` off too: coming to the Store is asking.
  A collection read before is only asked whether its `index.txt` and
  `catalog.txt` changed (`If-None-Match`), and a picture is fetched
  again only for a module that is new or whose version or preview mark
  in the catalog is another.
- A host may hand out a file for a while after it changed.
  `raw.githubusercontent.com`, where the official collections are, does
  so for about five minutes: what was just pushed there can take that
  long to show. A module is never installed from such leftovers: see
  [Old and mixed files](#old-and-mixed-files). Its button then says
  **Not yet** for five minutes, and the status bar what stays as it is.
- The same is said where you look at what you have: on the Background,
  Widgets and Lock screen pages a module with a newer version shows `1.3 → 1.4` and
  an **Update** button, and the list of pages counts them. The newer version is
  always the one of the collection the module came from: a module from a
  collection you added is never offered the official one's, and one
  installed by hand is offered none. These pages ask the collections
  nothing per card; they go by what was last read of them (by the daily
  look, or when Settings opened, which reads them in the background
  unless `store_check` is off).
- Removing a module takes it off the desktop, deletes its folder and
  clears what was kept for it: its options, whether it may go online,
  and the devices it trusted. What it shared with a suite stays for the
  suite's other modules.

**The Store is the three official collections**, at their own addresses,
and nothing else. Any other collection is added with **Add a
collection** (an `https://` address or a folder; the setting is
`collections`, entries parted by `|`) and is looked through as itself:
its own entry beside the official one (a third box in the Store's row,
**Official** and each added one, there only once there is something to
choose between), marked **unofficial**, every card marked
**Not official**. That goes for a folder on your own computer too, and
for `widgets_source`, `wallpapers_source` or `lockscreens_source` pointed anywhere but the
official address: to try out a checkout of a collection, add its folder.
A collection without a catalog can still be looked through, by id,
version and author, without pictures.

```powershell
winex --fetch                              # from all three collections
winex --fetch D:\work\widgets              # from one, named on the spot
winex --set widgets_source D:\work\widgets # work from your own checkout
```

Fetching installs the modules that are missing here and updates the ones
that came from that same collection, when the collection's `version` of
one is another than the installed one, and not an older one (an index
that lists an older version is most likely an old index: to take a
version back, publish the earlier files under a higher number). A module that was installed from
anywhere else is left alone, whatever its `author`. Nothing is fetched
until you ask: with the command, with **Get the whole Store**, or
one module at a time in the Store. **Get modules** on the other pages of
Settings leads there, and **Remove unused** beside it takes off what is
neither on the desktop, a background nor the chosen lock screen. (What
you made or installed by hand stays, since it could not be got again.)

What is fetched is checked exactly as a package is before it is
installed, and holds the same: text and pictures, no program code.

### Old and mixed files

A host may hand out a file for some minutes after it changed, and each
file has its own minutes. So just after a collection was updated, its new
index can come with old module files, or with one new and one old. Before
WinEx installs or replaces anything, every file of the module has to be
the one the index names:

- by its mark, where the [index](#the-index) has marks;
- by the version, in every collection: the `version=` of the fetched
  `module.txt` has to be the one in the index (`1.2` and `1.2.0` are the
  same). In a collection without marks that is all there is to go by, so
  there an old shader beside a new `module.txt` is not noticed;
- and one that was picked in the Store has to be of the version shown
  there, or a newer one.

If a file is not, nothing is changed: an installed version stays and
keeps working, a new module is not there at all. That is not a failure,
and is said apart from one:

```
> winex --fetch
clock: not ready yet, 1.3 stays. Its collection is still being updated: try again in a few minutes.
week: not ready yet, nothing was installed. Its collection is still being updated: try again in a few minutes.
1 updated, 60 up to date, 2 not ready yet. Try again in a few minutes.
```

It goes the other way as well: with an old index and newer files, a
module that is not installed yet has to wait, and one that is installed
as the old index lists it is up to date and nothing is fetched.

On `raw.githubusercontent.com` WinEx first asks for a late file once more
under the branch's long name (`refs/heads/main` for `main`), of which the
host keeps its own copy. A query in the address or a `no-cache` header
makes no difference there. If that is old too, waiting is what helps.

This is about files being current and nothing else: the marks come from
the same place as the files. A folder on this computer is read as it is,
without any of it.

### Whose module it is

Every module is installed as from the collection it was fetched from (see
[Where modules live](#where-modules-live)), and **a collection only ever
replaces modules that came from it**. This goes by the source WinEx kept,
never by what an index or a manifest says: a collection that lists the id
of a module from another source, with the same `author` or any other,
does not get to replace it.

```
> winex --fetch https://example.com/widgets
installed their-clock (Their clock, widget)
clock: skipped, it is installed from the official widgets collection
```

- A skipped module is left exactly as it is and is named with the reason,
  on the command line and in the footer of the page. Skipping is not a
  failure: the rest of the collection is installed.
- The **official collections** are the three addresses WinEx is built with.
  Naming one of those addresses is fetching the official collection.
  Anything else is another collection, including a collection a setting
  points at: a fork, another branch, or a checkout of an official one in a
  folder. Its modules are marked **Not official** and named by that
  address or folder.
- It goes both ways: the official collections do not replace a module that
  came from another collection or was installed by hand, even under an id
  of their own. To get the official one, remove the module's folder and
  fetch again.
- The three official collections are three sources as well: none replaces
  a module of another.
- An id that passes to another source starts with nothing. If a module's
  folder was removed and a different source then installs a module under
  the same id, what was kept for that id (its options, its online
  approval, the devices trusted for it) is dropped first.
- To work on a module of a collection you host, fetch it into a WinEx that
  does not have the official one of that id, or install your copy over it
  by hand: `winex --install <folder> --replace`, which makes it a local
  module.

**Modules from before sources were kept** have no source. The official
collections take such a module over on the next fetch, with nothing for
the user to do: if it is theirs by the old rule (the same `author`), it is
fetched and installed anew once, whatever its version, and is an official
module from then on. Its options, its online approval and its trusted
devices are kept. No other collection can take it over: it is skipped
("installed before WinEx kept where modules come from"). Until then it is
treated as it always was: no mark, and it shares its suite with the
official modules.

### The index

A program reading over HTTPS cannot list a folder, so `index.txt` says
what there is: a header, then one line a module, its fields parted by
tabs.

```
WinEx module index 1
clock	1.3	WinEx	clock.hlsl	module.txt
#files	clock	9f2c51d0a4b3e877	07b1e6c2d95f3a48
```

That is the id, the `version` and `author` of its manifest, and its
files. The line under it has the **mark** of each of those files, in the
same order: the first 16 hex digits of its SHA-256, by which WinEx sees
whether it was handed [the file that is meant](#old-and-mixed-files). In
a text file CR LF counts as LF, so that a checkout on Windows gives the
marks of what the site hands out; pictures are taken as they are. A line
with a `#` is a note to a WinEx from before the marks. An index without
them, or a line of them that does not have one for each file, is as good
as it was. WinEx writes it all, along with the catalog and the previews below:

```powershell
winex --index D:\work\widgets
```

It refuses while any module in the folder is broken, and says which.
Write it anew whenever anything of a module changes, and publish it
together with that: a file that is not the one the index names cannot be
installed. A module whose version in the index has not changed is not
fetched again. A folder is read as it is, index or not.

The index is what installing goes by, and its format does not change:
a WinEx from before the catalog or the marks reads the same collection.

To add a module to a collection, put its folder in, raise its `version`
when you change it later, run `winex --index`, and publish what it
wrote: `index.txt`, `catalog.txt` and the `previews` folder.

### The catalog and the previews

The catalog is how a module is shown to someone who has not got it yet:
`catalog.txt`, a header and one line a module, its fields parted by
tabs.

```
WinEx module catalog 1
clock	1.3	widget	WinEx	Time	-	1.3:b06948dc31ca772d	Clock	An analogue clock with the time in digits underneath.	-
```

| Field | What it is |
|---|---|
| id, version | As in the index. |
| kind | `widget`, `background` or `lockscreen`. |
| author, category | From the manifest. |
| online | `online` if the module reads from the internet, else `-`. |
| preview | Whose picture `previews\<id>.jpg` is (below). |
| name, description | From the manifest. |
| reads | What the module reads of the machine, as its `reads=` line has it (`cpu,memory`), or `-`. A catalog from before this field reads as `-`, and a name a reader does not know is passed over. |
| buttons | How many buttons the module has for the user to fill (its `launch=` line), for a module that has any; a module without has no such field, so its line is as it was before. A WinEx from before this field passes it over. |

A reader passes over fields after these. A collection without a catalog
can still be looked through, by id, version and author, without
pictures.

**The version has to be one that can be compared**: one to three
numbers with dots between (`2`, `1.4`, `1.18.3`), each compared in turn,
a missing one counting as 0. A module whose `version=` is anything else
(`1.0-beta`) can still be installed by hand, but a catalog line with it
is passed over, and `--index` says so.

**The previews** are small JPEGs, `previews\<id>.jpg`, at most 352 by
196 pixels as `--index` draws them (a widget in its own shape). It draws
a module as it comes: with the options at their defaults, WinEx's own
colours, and, for a module that reads from the internet, the `sample=`
values of its manifest. Nothing is fetched, and nothing of the computer
it runs on shows. For the largest official collection that comes to about
550 KB, catalog and all.

You can make a picture yourself instead: put your own `<id>.jpg` in
`previews`. `--index` never draws over it. It tells its own pictures
from yours by the catalog: when it draws one, it writes the module's
version and the first 16 hex digits of the picture's SHA-256 into the
preview field. Next time,

- a module with no picture gets one drawn;
- a picture whose hash is the one in the catalog is one it drew: it is
  kept while the module's version is the same, and drawn again when the
  version has changed;
- any other picture is yours (you made it, or changed one it drew, or
  the catalog was not there), and is kept and marked `own`.

To have a picture drawn again, delete it. A module that cannot be drawn
is listed without one.

WinEx takes what a collection says as it takes anything from a host. A
preview is fetched only from `previews/<id>.jpg` under the collection's
own address, and is not shown if it is over 256 KB or says it is more
than 2048 pixels a side. No shader of a module is run until the module
is installed.

## Online data

WinEx itself goes online for one thing: the modules of its
[collections](#collections), when you ask for them. A **widget** module
can ask to read from the internet: its manifest names the sites, the
requests and the values it wants,
and WinEx makes those requests for it once the user has allowed that
module. A module still holds no code, so it cannot reach the network by
itself, and what it gets back is a handful of numbers and short texts.

```
format=4
site=api.example.com
option=city,text,City,
fetch=now,30m,https://api.example.com/v1/now?city={opt:city}
value=temp,now,current.temperature,number:0,18
value=sky,now,current.summary,text,Cloudy
text=20,20,40,left,light,highlight,{net:temp}°
text=20,70,14,left,regular,dim,{net:sky}{net:status}
```

| Line | Form | Meaning |
| --- | --- | --- |
| `site` | `site=host` | A site the module may read; up to 4. A public host name only: no addresses, ports, single-word or local names. |
| `fetch` | `fetch=name,every,url` | A request; up to 4. `every` is how often, at least `60s`: `90s`, `30m`, `6h`, `7d`. The address is `https://` on one of the module's sites. |
| `value` | `value=key,fetch,path,shape,sample` | Something read from a fetch's JSON answer; up to 8. `path` walks it with dots, list places counted from 0: `results.0.name`. `shape` is `number:N` (N decimals when shown as text, and when sent on) or `text` (cut to 80 characters). `sample` is what previews show. |
| `map` | `map=key,from,0:Clear\|1:Cloudy\|*:Other` | Words for a whole number read by the value `from`; up to 4. `*` is for any other number. |

An address can carry `{opt:key}` (what one of the module's options is set
to) and `{net:key}` (a value read before, which is how one fetch feeds the
next: look a place up, then ask about its coordinates). Both are escaped
before they are sent. A fetch whose slots are not all known yet waits; one
that needs an option the user has left empty reports "Needs setting up".

**What the user sees.** A module that names sites has a globe on its card
in Settings. Switching the module on, or clicking the globe,
asks "Let *name* go online?" and lists each site, how often it is asked and
which options are sent to it. Nothing is asked of any site before the
answer is Allow. "Don't allow" is remembered too, so the question is not
repeated. Clicking the lit globe takes the permission back and forgets
what was read. The **Online access** button on the Widgets page lists
every module that names sites as allowed, denied or not asked, and each
answer can be switched or removed there. `winex --online` lists
the modules that go online; `winex --online allow|revoke|fetch <id>` does
the same from a command line. A module that is not from the official
collections says so in the question, above what it asks for: "Not from
the official collections: *source*" (see
[Where modules live](#where-modules-live)).

**What the permission is for.** It is for whom the module reaches *and*
what it asks of them. An update is asked about again if it changes any
of:

- the sites it names, the devices it asks, or whether it signs in, plays
  a stream, listens to a feed or joins a suite;
- the address of any `fetch`, `image` or `clip`, in any part: the path,
  the query, the options and values put into it;
- any `header`: its target, its name or its value;
- the `signin` path or any field it posts;
- the `stream` address, or the path of a `wake` or `marks` feed;
- where a value comes from (its fetch and its path) if that value is put
  into an address with `{net:key}`.

It is not asked about again for what changes nothing that leaves the
computer: how often something is asked (`every`), values that are only
shown, `map` and `words`, text lines, samples, the shader, or the order of
the lines. A permission given by an earlier WinEx, which kept only the
sites, holds for the module as it is when this WinEx first sees it, and
covers all of the above from then on. Editing those lines of an installed
module of your own asks again too: `winex --online allow <id>`.

**In text lines:** `{net:key}` for a value or a map, and `{net:status}`,
which is empty while the reading is live and otherwise says why not: `Not
allowed online`, `Needs setting up`, `Waiting for an answer`, `No answer`.
A number that is not known reads `--`; a text reads as nothing.
`{opt:key}` is what an option is set to.

**In the shader:** `net_<key>` is a value's number (0 for a text),
`net_has_<key>` is 1 once it is known, and `net_state` is 0 not allowed,
1 waiting, 2 live, 3 failed, 4 needs setting up, 5 device not trusted yet, 6 sign-in failed. Draw something sensible
before the values arrive.

**What WinEx will and will not do for a module:**

- HTTPS GET by default, or read-only JSON-query POST when a `fetch=` has a `body=fetch_name,<json>` line (`format=29`, up to 1000 characters; supports `{now}` and `{ago:<N><s|m|h|d>}` Unix-millisecond literals up to `365d`, plus JSON-escaped `{opt:key}` and `{net:key}`, never `{secret:...}`; forwards the sign-in `X-CSRF-Token` / `X-Updated-CSRF-Token` header on signed-in device POST queries). Without following redirects. `body=` changes re-prompt online approval. `value=status` is rejected, and `value=state` does not shadow the built-in `net_state` shader define.
- No cookies and no sign-in. A header is sent only if the manifest
  declares it (see [Devices on your own network](#devices-on-your-own-network)).
- A key or password never goes to a site. A `header` for a site cannot
  hold `{secret:key}`; a manifest that has one is refused ("a key or
  password can only go to a device on the user's network"). A site that
  needs a key cannot be read by a module for now.
- What a device on the user's network said never goes to a site. A fetch
  to a site cannot hold `{net:key}` for a value that was read from a
  `{device:key}` fetch; a manifest that has one is refused ("what a device
  says cannot go to a site"). Values read from a site can go on to a site,
  and values read from a device can go back to a device.
- An answer of at most 1 MB, read as JSON. An address of at most 800
  characters.
- At least two seconds between requests to one site, and never more often
  than the module's `every`. A fetch whose address has not changed is not
  repeated early.
- What was read is kept in `%APPDATA%\WinEx\online-cache\<id>.txt` and the
  permissions in `%APPDATA%\WinEx\online.txt`.
- Not checked: a public name that resolves to an address inside your own
  network. A site sees the computer's IP address, as with any request.
- Backgrounds can also use `text=` and online access from `format=28` on, using the same approval prompt, globe button, Access tab, `winex --online` commands, and security rules as widgets. On backgrounds, text is drawn underneath window glow and alerts.

The collection's `weather` widget is the worked example: two sites, a place
looked up once a week, the weather twice an hour, a `map` from weather
codes to words, and the credit its source asks for as a `text=` line. If a
service asks for a credit, carry it on the widget.

## Devices on your own network

A site is a public name, and a module cannot name anything on the user's
network. A module that reads a router, a camera recorder or a NAS says so
differently: it declares a **device option**, and the user types the
address.

```
format=5
option=console,device,Console address,
option=key,secret,API key,
header=console,X-API-KEY,{secret:key}
fetch=sites,1h,https://{device:console}/proxy/network/integration/v1/sites?limit=1
value=site,sites,data.0.id,text,default
fetch=devs,60s,https://{device:console}/proxy/network/integration/v1/sites/{net:site}/devices?limit=200
value=devices,devs,totalCount,number:0,12
value=up,devs,data,count:state=ONLINE,11
```

| Piece | Meaning |
| --- | --- |
| `option=key,device,Label,` | An address the user types: a private IPv4 address (`192.168.1.1`, `10.0.0.2:8443`) or a local name (`unifi`, `nas.local`). Nothing public is accepted here, and the module cannot supply a default. |
| `option=key,secret,Label,` | A key or token the user types or pastes. It is encrypted for the Windows user (DPAPI) before it is stored, is never shown again, never reaches a text line or the shader, and cannot be put in an address. |
| `https://{device:key}/...` | A fetch that asks the device. `{device:key}` can only stand where the host is. |
| `header=target,Name,value` | A header sent with every request to `target`, which is a declared site or a device option's key; up to 4. The value can hold `{opt:key}`, and for a device `{secret:key}`: a secret cannot be sent to a site. Headers that steer a request (`Host`, `Cookie`, `Connection` and the like) are refused. |
| `value=key,fetch,path,count` | How many items the list at `path` has. `count:field=value` counts only the items whose `field` is that text, number, `true` or `false`. A path of `$` is the whole answer, for one that is a list itself. |

| `pick=key,fetch,path,field,option,take[,sample]` | One item out of the list at `path`, chosen by the user: the item whose `field` is what the text option `option` says (case ignored), or, if the option is a number, the item at that place; with the option empty, the first. The value is that item's `take` field, as text. A name that matches nothing leaves the value empty. |
| `marks=option,wss://{device:key}/path,list,box,scale[,life[,key[,clock]]]` | While the toggle `option` is on (`on` for always), listens to a feed (a WebSocket) of the device the module signs in to that says where things are in its picture. Each message is searched for JSON holding a list at `list`; each thing in it has four numbers at `box` (left, top, width, height, out of `scale`). They reach the shader as `wx_marks[8]` (each 0..1 of the picture, width 0 for none) for as long as the thing's `life` field says in milliseconds (1.5 seconds without one); `key` is the field that tells one thing from another; `clock` is where a message says what time it is about on the clock of the module's `stream` (as the stream's sender reports give it, in milliseconds), and with it the picture is held back by the measured fraction of a second the marks come late, so that they lie on what they mark. The path may hold `{net:key}` for a value the module read (a camera's id). Nothing is ever sent, and nothing but the places is kept. One per module; the user agrees to it apart (`listens to it`). |
| `marksfor=field,option[,kind\|kind]` | After a `marks` line: `field` of each thing says what kind it is (`objectType`). With a `several` option, a kind the user switched off is left out, and kinds the option does not name are always shown. With a `choice` option and the kinds listed, a choice that is one of them shows that kind alone, and any other choice (`any`) shows all. |
| `wake=fetch\|fetch,wss://{device:key}/path,text` | Listens to a feed (a WebSocket) of the device the module signs in to, with that session. Whenever a message on it holds `text` (as plain bytes: `"modelKey":"event"`), the named fetches (up to 4) are asked at once instead of at their next turn, at most about three times a second. Nothing is ever sent on the feed and what it says is not kept or shown to the module: it only says *look now*. One per module; the user agrees to it apart (`listens to it`), so adding it to a module asks again. |
| `image=name,every,url` | A fetch whose answer is a picture (JPEG, PNG and what else Windows decodes; up to 6 MB). One per module. From a device it may be asked as often as every 2 seconds (`5s`); from a site, every 60 seconds at most. |

**A fetched picture** reaches the shader as `wallpaper` (with
`wallpaper_size`), and `net_picture` is 1 while there is one. It is
decoded in memory, scaled to at most 1600 pixels on its longer side, and
never written to disk; it is dropped as soon as a fetch fails or the
module is no longer allowed, so an old picture never passes for a current
one. In previews (`--render`, Settings, and the pictures `--index`
draws for the Store) a module's own `picture=` file stands in for it:
`net_picture` is 1 and text lines that ask `?net:picture` show, as with
a fetched one. On the desktop the stand-in is never shown as if it were
fetched. Use a picture that shows nothing real. The collection's `unifi-camera` widget is the worked example.

**A video stream** is played with `stream=`: see [Live video](#live-video).

**Read-only.** Every request WinEx makes for a module is a GET. There is
no way for a module to send a change to a device.

**It stays on the network.** A module can read a device and a site, but
nothing it reads from the device can be put into a request to the site,
and the device's key or password cannot be sent to the site (see
[Online data](#online-data)). What a device says reaches the widget's
text and shader, and requests back to a device.

**Trust.** Devices sign their own certificates, so the usual check says
nothing. Instead, after allowing the module, the user opens **Online
access**, presses **Trust** on the device's row, and is shown the address
and the SHA-256 fingerprint of the certificate found there. From then on
WinEx connects, looks at the certificate before anything is sent, and
closes the connection unless it is that same one: a different machine at
that address never receives the key. Reading the certificate for the
Trust step sends no request either. A new address, or a device that
replaces its certificate, has to be trusted again. Until then
`{net:status}` reads `Device not trusted yet` and `net_state` is 5.

`winex --online trust <id> <device>` and `forget <id> <device>` do the
same from a command line.

The collection's `unifi-network` and `unifi-protect` widgets are the worked
examples. A key made from a view-only account on the device keeps things
read-only on the device's side as well.

## Signing in to a device

Some of what a device knows is behind a sign-in, not a key. A module can
declare one, and the user agrees to it apart from everything else.

```
format=7
option=console,device,Console address,
option=user,text,Local account,
option=pass,secret,Password,
signin=console,/api/auth/login,username={opt:user};password={secret:pass};rememberMe=false
fetch=ev,60s,https://{device:console}/proxy/protect/api/events?orderDirection=DESC&limit=10
value=type,ev,0.type,text,motion
value=when,ev,0.start,time
words=kind,type,motion:Motion|ring:Doorbell|*:Event
```

| Piece | Meaning |
| --- | --- |
| `signin=device,/path,name=value;name=value` | Before the module's fetches, WinEx posts these fields as JSON to that path on the device (a device option's key). A value is `true`, `false`, or text with `{opt:key}` (a text option) and `{secret:key}`. One per module, to a device only. |
| `value=key,fetch,path,time` | A moment (seconds or milliseconds since 1970) shown as the local time of day, `14:32`, with the weekday if it was not today. |
| `words=key,value,said:Shown\|said:Shown\|*:Other` | Words for a text value, as `map` gives words for a number. Maps and words together: 4. |

**What the user is asked.** A module with `signin` gets its own question,
"Let it sign in to your device?", which says that it will act as the
account given. An earlier Allow for the same module without `signin` does
not cover it. It is off until answered and is taken back from Online
access like any other.

**The session.** The cookies the device answers with are held in memory
for that module, sent back to that device only, and gone when WinEx stops
or the permission is taken back. The password is a `secret` option:
encrypted on disk, decrypted only to build the sign-in, never shown, and
sent only after the device has shown the certificate the user trusted.

**Care with the account.** A sign-in the device refuses is not repeated
for 30 minutes unless the account or password is changed, so a typing
mistake does not lock the account out. A session the device stops
honouring is renewed, no sooner than two minutes after it was made.

**Still only reading.** Apart from the sign-in itself, every request is a
GET. Signed in, a module can read whatever that account can, so the
account should be one made for this, with only the rights it needs.

`{net:status}` reads `Sign-in failed` and `net_state` is 6 while it has
not gone through. The collection's `unifi-events` widget is the worked example.

## Suites and things to pick from

Modules that talk to the same system should not each ask for its address
and sign-in.

```
format=9
suite=unifi-protect,UniFi Protect
shared=console,user,pass
list=camera,cams,$,name
```

- **`suite=id,Name`** names the family the module belongs to, and
  **`shared=key,key`** the options it shares with it. A shared option is
  kept once for the suite (`@suite.key` in `module-options.txt`), and so is
  the trust in a shared device's certificate: entered once, every module
  of the suite has it. The options window marks such an option "shared by
  Name widgets". "Back to defaults" leaves shared options alone.
- **What the user is asked.** Using what was entered for a suite is named
  in the question and is part of what is agreed to, since a module that
  joins a suite reads its sign-in. A module that was already allowed and
  set up by itself keeps its approval: it only brings its own values.
- **A suite is one per source.** Modules share a suite only with modules
  that were installed from the same source (see
  [Where modules live](#where-modules-live)). The three official collections
  count as one source here, and modules from before sources were kept go
  with them. A module from another collection, or a local one, that names
  the suite of an official module gets a suite of that name of its own
  source: none of the address, key, password or certificate trust entered
  for the official modules reaches it, and its user enters and trusts
  them for it separately. Modules of one third-party collection share a
  suite among themselves the same way, and so do local modules. Nothing in
  the manifest changes; in `module-options.txt` such a suite is kept as
  `@suite~source.key`.
- **`list=option,fetch,path.to.list,field`** lets a text option be picked:
  once the fetch has answered, the options window shows the option as a
  drop-down of that field of every item (up to 24 names). Until then it is
  typed, with a Pick button beside it.
- **Find.** Every `device` option has a Find button. It looks over this
  computer's own network (the 254 addresses beside its own) for devices
  that answer on port 443 and lists each address with the name its
  certificate carries. Each is only greeted with a TLS handshake; nothing
  is asked of any of them, and the one chosen still has to be trusted.

## Several of one widget

A widget can be on the desktop up to six times: the `+` on its card in
Settings adds another. Each one has its own place, size and options
(the second UniFi Live can show another camera) and reads for itself;
what was allowed, what a suite shares and which devices are trusted
belong to the module and hold for all of them. In settings the further
ones are written `id~2` to `id~6` (`widgets=clock,unifi-live,unifi-live~2`),
and that is also the name their options are kept under.

Shift+right-click a widget on the desktop for its own window: an
**Options** tab, and for a module that goes online an **Access** tab to
allow, deny or forget that, and to trust or forget its devices. "Remove
from desktop" there takes that one widget away. `winex --options <id>`
opens the same window.

## Narrowing a list, and clips

```
format=10
list=camera,cams,$,name,Any camera
value=camid,cams,name={opt:camera}.id,text
pick=alias,cams,$,name,camera,channels.name={opt:quality}.rtspAlias

fetch=ev,60s,https://{device:console}/proxy/protect/api/events?orderDirection=DESC&limit=100
where=ev,$,end,set
where=ev,$,camera,is,{net:camid}
where=ev,$,type+smartDetectTypes,has,{opt:show}
where=ev,$,start,within,{opt:recent}
value=id,ev,0.id,text
clip=clip,60s,https://{device:console}/proxy/protect/api/video/export?camera={net:cam}&start={net:start}&end={net:end}
text=200,128,12,center,regular,dim?!net:id,Waiting for activity
```

- **A path can choose.** In the path of a `value`, a `list` or the field
  a `pick` takes, a step `field=value` steps into the first item of a list
  whose `field` is that value (letter case aside), and `{opt:key}` or
  `{net:key}` stands for what the user chose or the module read. A path
  that cannot be filled in gives nothing.
- **`where=fetch,path.to.list,field,op,value`** drops the items of a list
  that do not fit, before anything is read from it; up to 16 a module.
  `is` is the same text; `has` the text, or a list that holds it; `not` a
  text that is there and another; `maybe` that text or not there at all (the opposite of `not`, for leaving things out); `set` there at all; `unset` missing or null; `among` one of several names, each with a switch (`person:{opt:person}|vehicle:{opt:vehicle}|*:{opt:other}`: an item stays if a name it carries is `on`, and one that carries none goes by `*`); `spread` (no value) turns an item that holds a list at the field into one item for each thing in that list, newest first, with the thing as its `each` (`0.each.type`): one event that several things were seen in becomes a row for each; `within` a moment
  (since 1970, in seconds or thousandths) no longer ago than so many
  minutes. Fields joined by `+` fit if any does. A condition whose field
  or value cannot be filled in, or whose value is `any`, is left out: that
  is how "any camera" works. In a module with `where` lines, a fetch whose
  address needs a value that did not come is simply skipped.
- **`list=...,Name for none`** adds a first entry to the drop-down that
  chooses nothing.
- **`clip=name,every,url`** is `image=` for a short video file (MP4, up to
  32 MB): it is fetched once for each address, held in memory, and
  played in a loop by Windows' own reader and decoders, each picture
  reaching the shader as `wallpaper` with `net_picture` 1. A module may
  have one `image=` or `clip=`, and a `stream=` beside it: while the
  stream's address can be made (the values in its path were read) the
  stream is what shows, and the picture or clip otherwise. That is how
  `unifi-clips` shows a camera live during an event and the event's clip
  after it.
- **`plays=3`** or **`plays={opt:key}`** has a clip played that many
  times and then put away (`net_picture` 0) until another comes; without
  it, or with a value that is no number, it loops for good.
- **`?net:key`** on a text line shows it while that value has been read,
  and `?!net:key` while it has not. `?net:picture` is
  whether there is a picture to show. Conditions joined by `&` must all
  hold (`?net:id&!net:livecam`).
- **`number:N*A+B`** multiplies a number by A and adds B before it is
  shown or sent on: `number:1*1.8+32` is Celsius in Fahrenheit.
- **Paths joined by `|`** are tried in turn, and the first that leads to
  something is used: `0.smartDetectTypes.0|0.type`, or
  `name={opt:sensor}.name|0.name` for "the one chosen, else the first".
- A value read from one fetch may name a value of a later one in its path
  (`id={net:c0}.name`); it settles a moment later, when the first fetch
  is asked again.
- A module may read up to 64 values (the first 32 reach its shader; the rest are for its text), from up to 8 fetches, with up to 12
  maps and words and 24 text lines. A device on
  the user's own network may be asked as often as every 2 seconds
  (`fetch=now,2s,https://{device:...`); a site every 60 at most.
- Modules of one suite that sign in to the same device with the same
  account share one session, kept in memory. If the device answers that
  there were too many sign-ins (429), WinEx waits five minutes before the
  next. In an address, `{net:key?}` may be missing: the query parameter it is the value of (`&cameras={net:camid?}`) is then left out, so the device narrows the list when something is chosen and sends everything when not.

`winex --online shape <id> <fetch>` prints what an answer is made of
(fields, kinds, the first item of each list; nothing that looks like a
key, pass or address), and `winex --online watch <id> <seconds>` plays a
module's clip or stream for a moment. The collection's `unifi-clips` widget is
the worked example.

## Live video

A widget can play a camera's video stream from a device on the user's
network.

```
format=8
fetch=cams,10m,https://{device:console}/proxy/protect/api/cameras
pick=alias,cams,$,name,camera,channels.1.rtspAlias
stream=rtsps://{device:console}:7441/{net:alias}
```

`stream=rtsps://{device:key}:port/path` names a device option, the port
the device streams on, and a path that may hold `{net:key}` values the
module read. One per module, and not together with `image=`. While it
plays, each picture is the shader's `wallpaper` and `net_picture` is 1,
exactly as with a fetched picture.

- **What plays.** RTSP inside TLS, to a device that shows the certificate
  the user trusted; video only, H.264 or H.265, decoded by the decoders
  that come with Windows (H.265 needs the HEVC Video Extensions). Sound is
  not played.
- **When.** While the widget is on the desktop and allowed, and the
  values in the path are known. It reconnects ten seconds after a stream
  ends.
- **What the user is asked.** Playing a stream is named in the question
  ("plays a video stream") and is its own thing to agree to, like a
  sign-in.
- **Kept out of files.** The values the path is made of are a pass to the
  stream: they are held in memory and never written to the cache or shown.
- **Only watching.** WinEx sets up and ends its own viewing session. It
  does not switch a camera's stream on; where the device has none, there
  is nothing to play.

`winex --online probe <id>` asks the device what the stream is without
playing it; `winex --online watch <id> <seconds> [file.bmp]` plays it for
a few seconds and says how many pictures came. The collection's `unifi-live`
widget is the worked example.

## Alerts

A widget can say when something it shows needs attention, and in which
colour. While that holds, WinEx tells the widget's shader, and sends a
pulse in that colour out across the desktop from where the widget stands.

```text
alert=name,colour,every,condition
alert=name,level,colour,every,condition

alert=leak,urgent,red,30s,net:leak
alert=temperature,amber,60s,net:ton=1&net:temp>=net:thi|net:ton=1&net:temp<=net:tlo
alert=busy,option:tint,once,opt:watch=1&net:load>0.9
```

- **name**: up to 20 letters, digits or `_`. With the widget's id it is
  what the alert is known by (the log says `alert: unifi-sensor leak began`).
- **level**: how serious it is: `info`, `warning` (what it is when left
  out) or `urgent`. This is all a module says about what its alert does.
  What a level looks and sounds like is the user's: in Settings, under
  Alerts, each level has its pulse strength, its sound (one of WinEx's
  own, or a file the user chose), its loudness and how often it repeats.
  A module cannot name a sound, set a volume or ask to be repeated more
  often than the user allows, and the user can move one widget's alerts a
  level up or down, or silence them.
- **colour**: `red`, `amber`, `yellow`, `green`, `blue`, `white`,
  `#RRGGBB`, `accent`, `highlight`, or `option:key` for one of the
  module's colour options.
- **every**: how often the pulse repeats while the alert lasts, from `10s`
  to `24h` (`s`, `m`, `h`); `once` pulses only as it begins;
  `once:net:key` once for each value of that key, as for each new event
  (`alert=doorbell,blue,once:net:id,net:ringing`).
- **condition**: terms joined by `&` (all of them), and such groups joined
  by `|` (any group). A term is `net:key` or `opt:key` (it has a value),
  the same after `!` (it has none), or two sides around `>=`, `<=`, `>`,
  `<`, `=` or `!=` (`format=29`), each side a name, a number, or (for `=`
  and `!=`, case-insensitive) a plain word. A comparison with a side that
  is not known does not hold, so a mark that is not set never alerts.

A module may declare up to 4 alerts; the first that holds is the one, and
gives the colour. Every name must be a value, map or words of the module,
or one of its options.

In the shader, `wx_alert.w` is 1 while an alert holds and `wx_alert.rgb`
is its colour:

```hlsl
float3 rim = lerp(opt_tint, wx_alert.rgb, wx_alert.w);
```

Any widget's text can list what is alerting on the desktop now:
`{alerts:1}` to `{alerts:6}` are lines like `UniFi Sensor · leak`,
`{alerts:count}` how many there are, and `?alerts:1` shows a line only
while there is at least one (`?!alerts:1` while there is none). In a
shader, `wx_alerts[0]` to `wx_alerts[5]` are the colours of the same
lines (`.rgb`, with `.w` 1 where there is one). The collection's Alerts widget
is made of nothing else.

A module only declares; the desktop decides. A widget pulses at most once
every 10 seconds and the whole desktop at most once every 1.5 seconds,
however many widgets are alerting; the pulse's brightness is capped; a
sound is never louder than its file and never longer than five seconds;
nothing is drawn while a full-screen app has the screen (and nothing is
heard, unless the user lets urgent alerts sound through); "Mute alerts"
in the menu silences them all; and in a widget's own window
(Shift+right-click, Access) its alerts can be moved a level or silenced,
which leaves the widget's own alert look as it is. Preview a pulse with
`winex --render <background> out.bmp 1280 720 10 640 360 alert`.

## A layer across the desktop

A widget module that says `desktop=on` draws twice: its card, and a layer
across the whole desktop, over the background and under every widget. The
same shader file defines both:

```hlsl
float4 widget(float2 uv, float2 px)  { ... }   // the card
float4 desktop(float2 uv, float2 px) { ... }   // the whole desktop
```

`desktop` returns a colour and how much of it to lay over the background
(alpha 0 leaves the background as it is). It has the module's options and
online values, and `resolution` is the desktop's. The layer is there while
the widget is switched on. `weather` uses it for rain, snow, fog and
storms. Draw one frame of it with
`winex --render <id> out.bmp 1920 1080 10 0 0 desktop`.

## Limits and rules

- A module holds at most 32 files and 16 MB in total.
- Where a module was installed from is kept by WinEx, not by the module.
  A collection replaces only modules that came from it, a suite is shared
  only within one source, and a module that is not from the official
  collections is marked as such wherever the user decides about it.
- An online permission covers what is asked as well as of whom; a secret
  goes only to a device; what a device says does not go to a site.
- Only `.txt`, `.hlsl`, `.md` and picture files are installed or packed.
  Anything else in the folder is left behind, and file names cannot
  contain folders.
- Shaders are compiled as Direct3D 11 pixel shaders (`ps_5_0`).
  `#include` is not available: a module's shader is one file.
- A module has one picture.
- What a module reads of the machine is named in its `reads=` line, is
  gathered only while the module is on the desktop, and cannot be sent
  anywhere. The sound is read only once the user has said yes, and only
  as levels. What is playing is read only once the user has said yes,
  and until then a module's play, pause and skip buttons do nothing.
- A click on a widget does only what WinEx itself can do: a module names
  an action from a list and cannot add to it.
- The volume changes only by the user's click, drag or wheel on a region,
  and an option only so or in WinEx's own window. An option that has a
  part in what is asked online cannot be changed by a region.
- What a widget's button opens is chosen by the user, by hand, in
  WinEx's own window. A module cannot name, suggest or read it.
- Widget text is one font per widget, without wrapping, and its
  placeholders are in English.
- Widgets sit behind the desktop icons, so moving and resizing need Alt
  held, and an icon over a widget takes the click.
- A shader that is very heavy slows the desktop's frame rate, since it
  runs for every pixel on every frame. WinEx pauses drawing while a
  fullscreen app is running.
