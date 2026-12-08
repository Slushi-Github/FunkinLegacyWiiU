# Modcharts (HScript)

A modchart is a small Haxe script that runs alongside a song and drives visual
effects (called **modifiers**) on the receptors/notes and on the HUD.

## Where the script lives

The script is loaded automatically from the song's data folder:

```text
assets/data/<song>/modchart.hx
```

For `Electronized` that is:

```text
assets/data/electronized/modchart.hx
```

And also for `Test`:

```text
assets/data/test/modchart.hx
```

If the file does not exist or is empty, the song simply plays
without a modchart.

---

## Minimal example

```haxe
prepareMod('drunk', 'DrunkModifier');
prepareMod('angle', 'AngleModifier');
prepareMod('alpha', 'AlphaModifier');

// beat 0: enable drunk
setMod(0, {drunk: 1.0});

// beat 4: rotate to 45 degrees over 2 beats
easeMod(4, 2, FlxEase.cubeOut, {angle: 45});

// beat 8: return to 0 degrees
easeMod(8, 2, FlxEase.cubeInOut, {angle: 0});

// beat 12: invisible
setMod(12, {alpha: 0.0});
```

The important idea: you do not manipulate sprites directly. You create a
modifier, give it a **tag**, and then tell the manager what value that tag
should have at a given beat. The manager recalculates the final transform of
every receptor/note on every update.

---

## How it works

1. `prepareMod(tag, 'ModifierClass')` creates an instance of a modifier and
   assigns it a **tag** (an alias you choose).
2. `setMod` and `easeMod` change the *main value* of the modifier referenced by
   that tag.
3. `setModSubValue` and `easeModSubValue` change the *sub-values* (extra
   parameters such as `speed`, `offset`, `desync`, ...).
4. All changes are scheduled in **beat space**; they run when the song reaches
   that beat.
5. On every frame the manager combines every active modifier that targets a
   given receptor and writes the result to the sprite.

### Tags

A tag is entirely yours: `'drunk'`, `'drunk2'`, `'myMod'`, etc. It exists so
you can have several modifiers of the same class with different settings and
control them independently.

```haxe
prepareMod('drunkA', 'DrunkXModifier');
prepareMod('drunkB', 'DrunkXModifier');

setMod(0, {drunkA: 1.0});
setModSubValue('drunkB', 0, {speed: 3.0});
easeMod(16, 4, FlxEase.quadOut, {drunkB: 1.0});
```

Tags must be unique per `prepareMod` call. `prepareMod` will **not** replace an
existing tag; if the tag already exists, the call is ignored. Remove it first
with `removeMod` if you need to recreate it.

### Targeting

By default a modifier affects both strum lines and all four columns. You can
restrict it:

```haxe
// Only the player's line (1), all columns
prepareMod('soloJugador', 'DrunkXModifier', 1);

// Only the player's left column (line 1, column 0)
prepareMod('soloIzquierda', 'DrunkXModifier', 1, 0);
```

- `strumLine`: `-1` = both lines, `0` = opponent, `1` = player.
- `strumIndex`: `-1` = all columns, `0..3` = a specific column.

### How values combine

When several modifiers affect the same receptor, the manager merges them like
this:

- **Position** (`x`, `y`, `z`), **angle** and **skew**: added together.
- **Scale** and **alpha**: multiplied together.
- **Speed**: multiplied together (only when a modifier actually provides a
  speed; otherwise the normal speed is kept).

The result is applied on top of the receptor's captured base transform, so the
engine's own tweens (for example the freeplay drop-in) still work until a
modifier touches that receptor.

### Time

All scheduling uses beats (`Float`, so `4.5` is valid). The current beat comes
from `Conductor`, which means:

- If the chart has BPM changes, beat positions still line up with the music.
- If you seek, the modchart is rebuilt for the new beat (see `CAN_CHEAT`
  below).
- Do not assume `beat` is an integer; using decimals is the normal way to
  start an ease slightly after a `setMod`.

---

## Functions available to the script

### `prepareMod(tag, className, ?strumLine, ?strumIndex)`

Creates a modifier.

| Argument | Type | Default | Description |
|---|---|---|---|
| `tag` | `String` | required | Alias used by `setMod`, `easeMod`, etc. |
| `className` | `String` | required | Modifier class name, e.g. `'DrunkModifier'`. |
| `strumLine` | `Int` | `-1` | `-1` = both lines, `0` = opponent, `1` = player. |
| `strumIndex` | `Int` | `-1` | `-1` = all columns, `0..3` = specific column. |

```haxe
prepareMod('drunk', 'DrunkModifier');
prepareMod('soloIzquierda', 'DrunkXModifier', 1, 0);
```

The class can be given either bare (`'DrunkModifier'`) or fully qualified
(`'modcharting.modifiers.modifiers.DrunkModifier'`). Bare names are resolved
automatically, and unknown names are logged and ignored.

---

### `setMod(beat, props)`

Sets the value of one or more modifiers at a beat. It is instant at that beat
(no interpolation).

| Argument | Type | Description |
|---|---|---|
| `beat` | `Float` | Beat where it applies. |
| `props` | `Dynamic` | Object with `{tag: value}`. |

```haxe
setMod(0, {drunk: 1.0});
setMod(8, {drunk: 0.0, angle: 45});
```

Note: the keys of `props` are **tags**, not class names.

---

### `easeMod(beat, duration, easeFunc, props)`

Interpolates one or more modifier values. The interpolation starts at `beat`
and lasts `duration` beats.

| Argument | Type | Description |
|---|---|---|
| `beat` | `Float` | Beat where the interpolation starts. |
| `duration` | `Float` | Duration in beats. |
| `easeFunc` | `Float -> Float` | Easing function. |
| `props` | `Dynamic` | Object with `{tag: finalValue}`. |

```haxe
easeMod(0, 4, FlxEase.quadOut, {drunk: 1.0});
easeMod(4, 2, FlxEase.cubeInOut, {drunk: 0.0});
```

Eases that are already running are advanced correctly if you seek past their
start.

Available easings: `FlxEase.linear`, `quadIn`, `quadOut`, `quadInOut`,
`cubeIn`, `cubeOut`, `cubeInOut`, `sineIn`, `sineOut`, `sineInOut`, `expoIn`,
`expoOut`, `expoInOut`, `circIn`, `circOut`, `circInOut`, `elasticIn`,
`elasticOut`, `elasticInOut`, `backIn`, `backOut`, `backInOut`, `bounceIn`,
`bounceOut`, `bounceInOut`, `smoothStepIn`, `smoothStepOut`,
`smoothStepInOut`.

---

### `setModSubValue(tag, beat, props)`

Sets the sub-values of a modifier (not its main value).

| Argument | Type | Description |
|---|---|---|
| `tag` | `String` | Tag of a prepared modifier. |
| `beat` | `Float` | Beat where it applies. |
| `props` | `Dynamic` | Object with `{subValue: value}`. |

```haxe
setModSubValue('drunk', 0, {speed: 2.0, offset: 0.5});
```

Sub-values control the shape of the effect, while the main value controls its
intensity. For example, a drunk modifier with `value = 1.0` is fully active,
and its `speed` sub-value controls how fast it oscillates.

---

### `easeModSubValue(tag, beat, duration, easeFunc, props)`

Interpolates sub-values of a modifier.

| Argument | Type | Description |
|---|---|---|
| `tag` | `String` | Modifier tag. |
| `beat` | `Float` | Beat where the interpolation starts. |
| `duration` | `Float` | Duration in beats. |
| `easeFunc` | `Float -> Float` | Easing. |
| `props` | `Dynamic` | Object with `{subValue: finalValue}`. |

```haxe
easeModSubValue('drunk', 0, 4, FlxEase.quadOut, {speed: 3.0});
```

---

### `removeMod(tag)`

Removes a prepared modifier; it stops being applied.

```haxe
removeMod('drunk');
```

This does not automatically cancel tweens that are already running; use
`clearScheduled()` if you also need to drop pending events.

---

### `clearScheduled()`

Deletes every scheduled event and change that has not run yet. It does not
remove prepared modifiers.

```haxe
clearScheduled();
```

This is useful when you want to reset the timeline without recreating the
modifiers.

---

### `addEvent(beat, callback)`

Runs a function at a beat. This is the escape hatch for anything the built-in
functions do not cover (spawning sprites, playing sounds, moving cameras, ...).

| Argument | Type | Description |
|---|---|---|
| `beat` | `Float` | Event beat. |
| `callback` | `Void -> Void` | Function to run. |

```haxe
addEvent(16, function() {
	trace('beat 16');
});
```

You can combine it with `FlxTween` for camera movement:

```haxe
addEvent(32, function() {
	FlxTween.tween(PlayState.instance.camGame, {y: -50}, 0.5, {ease: FlxEase.quadOut});
});
```

---

### `setNoteColors(beat, colors)`

Changes the **hue** of the notes at a beat. It is applied **instantly to every
note that already exists**: falling notes, notes that have not spawned yet, and
the receptors. Notes created afterwards inherit the same color automatically.

| Argument | Type | Description |
|---|---|---|
| `beat` | `Float` | Change beat. |
| `colors` | `Array<Float>` | One hue per column. `1.0` is the default color. |

```haxe
// Make every column the same hue
setNoteColors(32, [1.3, 1.3, 1.3, 1.3]);

// A different hue per column
setNoteColors(64, [1.2, 1.4, 0.8, 1.6]);

// Back to the default color
setNoteColors(96, [1.0, 1.0, 1.0, 1.0]);
```

`colors[0]` is left, `[1]` is down, `[2]` is up, `[3]` is right. The value is a
hue **offset**: `1.0` = normal, `1.3` = rotated by +0.3, `0.7` = rotated by
-0.3.

---

### `setNoteRGB(beat, r, g, b)`

Applies a real RGB tint to all notes and receptors instantly. It also affects
notes that have not spawned yet, and new notes inherit the tint.

```haxe
// All red
setNoteRGB(32, 255, 0, 0);

// Orange
setNoteRGB(64, 255, 128, 0);

// Back to normal
setNoteRGB(96, 255, 255, 255);
```

### `setNoteRGBLanes(beat, colors)`

Same, but one color per column. Order is left, down, up, right.

```haxe
setNoteRGBLanes(128, [
	0xFFFF0000, // left red
	0xFF00FF00, // down green
	0xFF0000FF, // up blue
	0xFFFFFF00  // right yellow
]);

// Back to normal
setNoteRGBLanes(160, [0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF]);
```

`0xFFFFFFFF` is white = no tint. RGB is **multiplied** with the arrow's
original graphic; it does not replace the drawing with a flat color.

Important: in RGB mode, `255, 255, 255` does **not** turn the arrows white; it
only means "no tint". For actual white, use `setNoteWhite`.

---

### `setNoteWhite(beat, amount)`

Pushes the arrows toward pure white. `0` = normal color, `1` = completely
white. It also affects new notes and the receptors.

```haxe
setNoteWhite(32, 1.0); // white
setNoteWhite(36, 0.0); // back to normal color
```

### `easeNoteWhite(beat, duration, easeFunc, target)`

Same, but animated. `duration` is in beats.

```haxe
setNoteWhite(32, 1.0);
easeNoteWhite(32.001, 1, FlxEase.quadOut, 0.0);
```

Pulse example:

```haxe
for (i in 0...16)
{
	var b = 32 + (i * 2);

	setNoteWhite(b, 1.0);
	easeNoteWhite(b + 0.001, 2, FlxEase.quadOut, 0.0);
}
```

---

### `setHUDMask(beat, active, duration)`

Mask/HUD effect. When `active` is `true`, the HUD fades out (except the notes),
`camHUD`'s background turns black, and a second game camera (`camGameMask`)
draws the world above the black, clipped with an OpenFL mask shaped like the
notes. The result: the world is only visible through the notes.

When `active` is `false`, everything comes back with the reverse transition.

`duration` is the transition duration in beats.

```haxe
// Enable at beat 64 with a 1-beat transition.
setHUDMask(64, true, 1.0);

// Disable at beat 129.
setHUDMask(129, false, 1.0);
```

Notes:

- Every HUD element is faded to alpha 0 with a tween, except `notes`.
- `camHUD.bgColor` is forced to black and its alpha goes from 0 to 1.
- New notes are also drawn in the mask camera automatically.
- When disabling, the mask is kept until the background fade finishes, to
  avoid a hard cut.
- When seeking, the mask is reset and rebuilt from the events up to the target
  beat (see `CAN_CHEAT`).

---

### Time queries

| Function | Return | Description |
|---|---|---|
| `getBeat()` | `Float` | Current beat. |
| `getStep()` | `Float` | Current step. |
| `getSongPosition()` | `Float` | Song position in milliseconds. |

```haxe
if (getBeat() >= 8) {
	// ...
}
```

---

### Global variables available to the script

| Variable | Description |
|---|---|
| `manager` | The `ModchartManager` instance. |
| `Conductor` | The `Conductor` class (BPM, crochet, stepCrochet, songPosition, ...). |
| `FlxG` | `flixel.FlxG`. |
| `FlxTween` | `flixel.tweens.FlxTween` for camera or other tweens. |
| `FlxEase` | Easing functions. |
| `song` | Song data (`PlayState.SONG`). |

---

### Extra manager functions

These can also be called from the script as `manager.function(...)`:

| Function | Arguments | Description |
|---|---|---|
| `getCurrentBeat()` | — | Current beat. |
| `getStrumLinesLength()` | — | Number of strum lines (normally 2). |
| `getStrumLength(strumLine)` | `Int` | Number of receptors in a line. |
| `getKeyCount(strumLine = 0)` | `Int` | Columns in a line. |
| `getStrumSpeed(strumLine = 0)` | `Int` | Base speed of the line. |
| `getSpeed(strumLine = 0, strumIndex = 0)` | `Int, Int` | Current speed multiplier. |
| `getStrum(strumLine, strumIndex)` | `Int, Int` | Receptor sprite. |
| `refreshBaselines()` | — | Re-captures the base transforms. |
| `scheduleEvent(beat, callback)` | `Float, Void->Void` | Same as `addEvent`. |
| `clear()` | — | Clears the manager. |
| `log(msg)` | `String` | Debug log. |

---

## Available modifiers

General notes:

- Values are accumulated per column.
- `x`, `y`, `z` are in pixels (approximately).
- `angle` and `skew` are in degrees.
- `scale` uses `1.0` as normal size.
- `alpha` uses `1.0` as normal opacity and `0.0` as invisible.
- `speed` is a speed multiplier (`1.0` = normal).

Main values are the first number you pass with `setMod`/`easeMod`; sub-values
are the extras you pass with `setModSubValue`/`easeModSubValue`.

### Direct values

| Class | Effect | Value |
|---|---|---|
| `XModifier` | Moves horizontally. | pixels |
| `YModifier` | Moves vertically. | pixels |
| `ZModifier` | Applies depth/perspective. | pixels |
| `AngleModifier` | Rotates receptors and notes. | degrees |
| `AlphaModifier` | Changes opacity. | `0.0` to `1.0` |
| `SpeedModifier` | Changes fall speed. | multiplier |

```haxe
prepareMod('x', 'XModifier');
prepareMod('y', 'YModifier');
prepareMod('z', 'ZModifier');
prepareMod('angle', 'AngleModifier');
prepareMod('alpha', 'AlphaModifier');
prepareMod('speed', 'SpeedModifier');

setMod(0, {x: 100, z: 200, angle: 15, alpha: 0.5, speed: 1.5});
```

---

### Drunk

| Class | Effect |
|---|---|
| `DrunkModifier` | Wobble in X, Y, Z and angle. |
| `DrunkXModifier` | Wobble in X only. |
| `TanDrunkXModifier` | Tangent variant in X. |

Sub-values: `speed` (default `1.0`), `offset` (default `0.2`).

```haxe
prepareMod('drunk', 'DrunkModifier');
prepareMod('drunkx', 'DrunkXModifier');
prepareMod('tandrunk', 'TanDrunkXModifier');

setMod(0, {drunk: 1.0});
setModSubValue('drunk', 0, {speed: 2.0, offset: 0.4});
easeMod(8, 4, FlxEase.quadOut, {drunk: 0.0});
```

---

### BeatX

| Class | Effect |
|---|---|
| `BeatXModifier` | Horizontal pulse synced to the beat. |

Sub-values: `speed` (`1.0`), `mult` (`1.0`), `offset` (`0.0`), `alternate`
(`1.0`), `fAccelTime` (`0.2`), `fTotalTime` (`0.5`).

```haxe
prepareMod('beat', 'BeatXModifier');
setMod(0, {beat: 1.0});
setModSubValue('beat', 0, {speed: 2.0, mult: 1.5, alternate: 1.0});
```

---

### ShakyNotes

| Class | Effect |
|---|---|
| `ShakyNotesModifier` | Vibration in X and Y. |

Sub-value: `speed` (`1.0`).

```haxe
prepareMod('shaky', 'ShakyNotesModifier');
setMod(0, {shaky: 1.0});
setModSubValue('shaky', 0, {speed: 2.0});
```

---

### TipsyZ

| Class | Effect |
|---|---|
| `TipsyZModifer` | Per-column depth wobble. |

Sub-values: `speed` (`1.0`), `desync` (`2.0`), `offset` (`0.0`), `timertype`
(`0.0`), `useAlt` (`0.0`).

`timertype`: `0` = song time, `1` = beats.
`useAlt`: `0` = sine, `1` = cosine.

```haxe
prepareMod('tipsy', 'TipsyZModifer');
setMod(0, {tipsy: 1.0});
setModSubValue('tipsy', 0, {speed: 2.0, desync: 3.0});
```

---

### TornadoX

| Class | Effect |
|---|---|
| `TornadoXModifier` | Spiral horizontal offset between columns. |

Sub-value: `speed` (`1.0`).

```haxe
prepareMod('tornado', 'TornadoXModifier');
setMod(0, {tornado: 1.0});
setModSubValue('tornado', 0, {speed: 2.0});
```

---

### Bumpy

| Class | Effect |
|---|---|
| `BumpyModifier` | Bumpy in Z. |
| `BumpyXModifier` | Bumpy in X. |
| `BumpyYModifier` | Bumpy in Y. |
| `BumpyAngleModifier` | Bumpy in angle. |
| `TanBumpyModifier` | Tangent bumpy in Z. |
| `TanBumpyXModifier` | Tangent bumpy in X. |
| `TanBumpyYModifier` | Tangent bumpy in Y. |
| `TanBumpyAngleModifier` | Tangent bumpy in angle. |

Sub-values: `speed` (`1.0`), `useAlt` (`0.0`), `oldMath` (`0.0`).

`useAlt`: `0` = sine, `1` = cosine.
`oldMath`: `0` = new math, `1` = old math.

```haxe
prepareMod('bumpy', 'BumpyXModifier');
setMod(0, {bumpy: 1.0});
setModSubValue('bumpy', 0, {speed: 1.5});
```

---

### Bounce

| Class | Effect |
|---|---|
| `BounceModifier` | Bounce in X. |
| `BounceXModifier` | Bounce in X. |
| `BounceYModifier` | Bounce in Y. |
| `BounceZModifier` | Bounce in Z. |
| `BounceAngleModifier` | Bounce in angle. |
| `TanBounceXModifier` | Tangent bounce in X. |
| `TanBounceYModifier` | Tangent bounce in Y. |
| `TanBounceZModifier` | Tangent bounce in Z. |
| `TanBounceAngleModifier` | Tangent bounce in angle. |

Sub-values: `speed` (`1.0`), `useAlt` (`0.0`).

```haxe
prepareMod('bounce', 'BounceYModifier');
setMod(0, {bounce: 1.0});
setModSubValue('bounce', 0, {speed: 2.0, useAlt: 1.0});
```

---

### Sine

| Class | Effect |
|---|---|
| `SineModifier` | Sine in X. |
| `SineXModifier` | Sine in X. |
| `SineYModifier` | Sine in Y. |
| `SineZModifier` | Sine in Z. |
| `SineAngleModifier` | Sine in angle. |

Sub-value: `speed` (`1.0`).

```haxe
prepareMod('sine', 'SineXModifier');
setMod(0, {sine: 1.0});
setModSubValue('sine', 0, {speed: 2.0});
```

---

### Digital

| Class | Effect |
|---|---|
| `DigitalModifier` | Digital in X. |
| `DigitalXModifier` | Digital in X. |
| `DigitalYModifier` | Digital in Y. |
| `DigitalZModifier` | Digital in Z. |
| `DigitalAngleModifier` | Digital in angle. |

Sub-values: `mult` (`1.0`), `steps` (`4.0`).

```haxe
prepareMod('digital', 'DigitalXModifier');
setMod(0, {digital: 1.0});
setModSubValue('digital', 0, {mult: 1.0, steps: 6.0});
```

---

### SawTooth

| Class | Effect |
|---|---|
| `SawToothModifier` | Sawtooth in X. |
| `SawToothXModifier` | Sawtooth in X. |
| `SawToothYModifier` | Sawtooth in Y. |
| `SawToothZModifier` | Sawtooth in Z. |
| `SawToothAngleModifier` | Sawtooth in angle. |

Sub-value: `mult` (`1.0`).

```haxe
prepareMod('saw', 'SawToothYModifier');
setMod(0, {saw: 1.0});
setModSubValue('saw', 0, {mult: 2.0});
```

---

### Square

| Class | Effect |
|---|---|
| `SquareModifier` | Square in X. |
| `SquareXModifier` | Square in X. |
| `SquareYModifier` | Square in Y. |
| `SquareZModifier` | Square in Z. |
| `SquareAngleModifier` | Square in angle. |

Sub-values: `mult` (`1.0`), `yoffset` (`0.0`), `xoffset` (`0.0`).

```haxe
prepareMod('square', 'SquareXModifier');
setMod(0, {square: 1.0});
setModSubValue('square', 0, {mult: 1.0, xoffset: 0.5});
```

---

### Wavy

| Class | Effect |
|---|---|
| `WavyModifier` | Wavy in X. |
| `WavyXModifier` | Wavy in X. |
| `WavyYModifier` | Wavy in Y. |
| `WavyZModifier` | Wavy in Z. |
| `WavyAngleModifier` | Wavy in angle. |
| `WavyScaleModifier` | Wavy in scale. |
| `WavyScaleXModifier` | Wavy in scale X. |
| `WavyScaleYModifier` | Wavy in scale Y. |
| `TanWavyXModifier` | Tangent wavy in X. |
| `TanWavyYModifier` | Tangent wavy in Y. |
| `TanWavyZModifier` | Tangent wavy in Z. |
| `TanWavyAngleModifier` | Tangent wavy in angle. |
| `TanWavyScaleModifier` | Tangent wavy in scale. |
| `TanWavyScaleXModifier` | Tangent wavy in scale X. |
| `TanWavyScaleYModifier` | Tangent wavy in scale Y. |

Sub-values: `speed` (`1.0`), `desync` (`0.2`), `time_add` (`0.0`),
`timertype` (`0.0`), `oldmath` (`0.0`), `useAlt` (`0.0`), `legacy` (`0.0`).

`timertype`: `0` = song time, `1` = beats.
`useAlt`: `0` = sine, `1` = cosine.

```haxe
prepareMod('wavy', 'WavyXModifier');
setMod(0, {wavy: 1.0});
setModSubValue('wavy', 0, {speed: 2.0, desync: 0.4});
```

---

### ZigZag

| Class | Effect |
|---|---|
| `ZigZagModifier` | ZigZag in X. |
| `ZigZagXModifier` | ZigZag in X. |
| `ZigZagYModifier` | ZigZag in Y. |
| `ZigZagZModifier` | ZigZag in Z. |
| `ZigZagAngleModifier` | ZigZag in angle. |
| `ZigZagScaleModifier` | ZigZag in scale. |
| `ZigZagScaleXModifier` | ZigZag in scale X. |
| `ZigZagScaleYModifier` | ZigZag in scale Y. |

Sub-value: `mult` (`1.0`).

```haxe
prepareMod('zigzag', 'ZigZagXModifier');
setMod(0, {zigzag: 1.0});
setModSubValue('zigzag', 0, {mult: 1.5});
```

---

### Spiral

| Class | Effect |
|---|---|
| `SpiralModifier` | Spiral in X. |
| `SpiralXModifier` | Spiral in X. |
| `SpiralYModifier` | Spiral in Y. |
| `SpiralZModifier` | Spiral in Z. |
| `SpiralAngleModifier` | Spiral in angle. |
| `SpiralScaleModifier` | Spiral in scale. |
| `SpiralScaleXModifier` | Spiral in scale X. |
| `SpiralScaleYModifier` | Spiral in scale Y. |

Sub-values: `offset` (`0.0`), `mult` (`0.05`), `force` (`0.0`), `useAlt`
(`0.0`).

```haxe
prepareMod('spiral', 'SpiralXModifier');
setMod(0, {spiral: 1.0});
setModSubValue('spiral', 0, {mult: 0.08, useAlt: 1.0});
```

---

### Flip / Invert

| Class | Effect |
|---|---|
| `FlipVertModifier` | Reverses the horizontal order of the columns. |
| `InvertModifier` | Swaps even/odd columns. |
| `VideoGamesModifier` | Reverses the middle columns. |
| `RealGamesModifier` | Reverses the outer columns. |
| `InvertSineModifier` | Swapping with oscillation. |
| `FlipSineModifier` | Flip with oscillation. |

No sub-values. The value controls intensity (`0` = normal, `1` = full effect).

```haxe
prepareMod('flip', 'FlipVertModifier');
setMod(0, {flip: 1.0});
easeMod(8, 2, FlxEase.cubeOut, {flip: 0.0});
```

---

### StrumLineRotate

| Class | Effect |
|---|---|
| `StrumLineRotateModifier` | Rotates the whole receptor line in 3D around its center. |

Sub-values: `x` (`0.0`), `y` (`0.0`), `z` (`90.0`). Values are in degrees.

```haxe
prepareMod('lineRotate', 'StrumLineRotateModifier');
setMod(0, {lineRotate: 1.0});
setModSubValue('lineRotate', 0, {x: 15.0, y: 0.0, z: 90.0});
easeModSubValue('lineRotate', 8, 4, FlxEase.quadInOut, {x: 0.0, y: 0.0, z: 90.0});
```

---

### Scale

| Class | Effect | Value |
|---|---|---|
| `ScaleModifier` | Overall scale. | `1.0` normal |
| `ScaleXModifier` | Horizontal scale. | `1.0` normal |
| `ScaleYModifier` | Vertical scale. | `1.0` normal |
| `MiniModifier` | Miniature. | `1.0` normal |
| `ShrinkModifier` | Shrinks over time. | intensity |
| `TinyModifier` | Shrinks until it disappears. | `0.0` normal, `1.0` invisible |
| `TinyXModifier` | Same, X only. | `0.0` normal, `1.0` invisible |
| `TinyYModifier` | Same, Y only. | `0.0` normal, `1.0` invisible |

```haxe
prepareMod('scale', 'ScaleModifier');
prepareMod('tiny', 'TinyModifier');

setMod(0, {scale: 1.5});
easeMod(8, 2, FlxEase.quadOut, {scale: 1.0});

setMod(12, {tiny: 0.5});
easeMod(16, 2, FlxEase.cubeOut, {tiny: 0.0});
```

---

### Skew

| Class | Effect |
|---|---|
| `SkewModifier` | Skew in X and Y with sub-values. |
| `SkewXModifier` | Horizontal skew. |
| `SkewYModifier` | Vertical skew. |

`SkewModifier` sub-values: `x` (`0.0`), `y` (`0.0`), `xDmod` (`0.0`),
`yDmod` (`0.0`). Values are in degrees.

```haxe
prepareMod('skew', 'SkewModifier');
prepareMod('skewx', 'SkewXModifier');

setMod(0, {skew: 1.0});
setModSubValue('skew', 0, {x: 20.0, y: 0.0});

easeMod(0, 2, FlxEase.quadOut, {skewx: 30.0});
```

---

## Full class list

```text
AlphaModifier
AngleModifier
BeatXModifier
BounceAngleModifier
BounceModifier
BounceXModifier
BounceYModifier
BounceZModifier
BumpyAngleModifier
BumpyModifier
BumpyXModifier
BumpyYModifier
DigitalAngleModifier
DigitalModifier
DigitalXModifier
DigitalYModifier
DigitalZModifier
DrunkModifier
DrunkXModifier
FlipSineModifier
FlipVertModifier
InvertModifier
InvertSineModifier
MiniModifier
RealGamesModifier
SawToothAngleModifier
SawToothModifier
SawToothXModifier
SawToothYModifier
SawToothZModifier
ScaleModifier
ScaleXModifier
ScaleYModifier
ShakyNotesModifier
ShrinkModifier
SineAngleModifier
SineModifier
SineXModifier
SineYModifier
SineZModifier
SkewModifier
SkewXModifier
SkewYModifier
SpeedModifier
SpiralAngleModifier
SpiralModifier
SpiralScaleModifier
SpiralScaleXModifier
SpiralScaleYModifier
SpiralXModifier
SpiralYModifier
SpiralZModifier
SquareAngleModifier
StrumLineRotateModifier
SquareModifier
SquareXModifier
SquareYModifier
SquareZModifier
TanBounceAngleModifier
TanBounceXModifier
TanBounceYModifier
TanBounceZModifier
TanBumpyAngleModifier
TanBumpyModifier
TanBumpyXModifier
TanBumpyYModifier
TanDrunkXModifier
TanWavyAngleModifier
TanWavyScaleModifier
TanWavyScaleXModifier
TanWavyScaleYModifier
TanWavyXModifier
TanWavyYModifier
TanWavyZModifier
TinyModifier
TinyXModifier
TinyYModifier
TipsyZModifer
TornadoXModifier
VideoGamesModifier
WavyAngleModifier
WavyModifier
WavyScaleModifier
WavyScaleXModifier
WavyScaleYModifier
WavyXModifier
WavyYModifier
WavyZModifier
XModifier
YModifier
ZModifier
ZigZagAngleModifier
ZigZagModifier
ZigZagScaleModifier
ZigZagScaleXModifier
ZigZagScaleYModifier
ZigZagXModifier
ZigZagYModifier
ZigZagZModifier
```

---

## Notes and gotchas

- `prepareMod` does not replace an existing tag; if the tag already exists, the
  call is ignored.
- `setMod` / `easeMod` / sub-value changes are scheduled by beat. To apply
  something immediately, use the current beat or `0`.
- `removeMod` does not automatically cancel tweens that already started; use
  `clearScheduled()` if you need to drop pending events.
- Scale and alpha modifiers combine multiplicatively.
- Position, angle and skew modifiers add together.
- `SpeedModifier` uses `1.0` as normal speed; `0.5` slows down and `2.0`
  speeds up.
- An alpha modifier only overrides a note's vanilla alpha while it is active;
  otherwise the engine's own fades (sustain fade, too-late fade) keep working.

### Seeking and `CAN_CHEAT`

With `CAN_CHEAT`, seeking backwards or forwards rebuilds the modchart state:

1. Every prepared modifier is reset to its initial value and default
   sub-values.
2. Note colors, RGB tints, white amount and the HUD mask are restored to their
   defaults.
3. Every scheduled event up to the target beat is replayed in order, so
   `setMod`/`easeMod` calls put the modifiers back in the state they should
   have at that beat.
4. Eases that started before the target beat are advanced to their correct
   mid-point value instead of being skipped.
5. Events after the target beat stay pending and fire normally when the song
   reaches them again.

In practice: after a seek, the modchart looks exactly as it would if you had
played from the beginning up to that point, and it keeps running normally from
there.
