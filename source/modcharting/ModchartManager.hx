package modcharting;

import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.tweens.FlxTween;
import modcharting.framework.ModifierTween;
import modcharting.modifiers.BaseModifier;
import Note;

/**
 * Data structure for a modifier that has been instantiated and assigned
 * to specific strum lines or indices.
 */
typedef PreparedModifier = {
	tag:String,
	strumLine:Int,
	strumIndex:Int,
	modifierName:String,
	instance:BaseModifier,
	defaultValue:Float,
	defaultSubValues:Map<String, Float>
}

/**
 * Represents a timed event to be executed at a specific song beat.
 */
typedef ScheduledEvent = {
	beat:Float,
	callback:Void->Void,
	executed:Bool
}

/**
 * Aggregated modifier values for a single note.
 */
private typedef ModAggregate = {
	x:Float,
	y:Float,
	z:Float,
	angle:Float,
	alpha:Float,
	scaleX:Float,
	scaleY:Float,
	skewX:Float,
	skewY:Float
}

/**
 * ModchartManager handles the registration, scheduling, and application
 * of visual modifiers to the strum lines and individual receptors.
 *
 * This is a source port of a simplified modchart manager adapted to
 * FunkinLegacy's needs.
 */
class ModchartManager extends FlxBasic
{
	/**
	 * Show log messages.
	 */
	public var showLogs:Bool = false;

	/**
	 * The focal length of the camera used for Z modifiers.
	 */
	public var focalLength:Float = 500;

	/**
	 * How much each sustain segment is pushed along the modifier math,
	 * measured in beats of distance from the receptor. 0 disables sustain
	 * deformation (the whole hold stays a rigid column).
	 */
	public var sustainDeform:Float = 1.0;

	/////////////////////////////////////////////////////

	public var lanes:Array<ModchartLane>;

	/**
	 * Group whose members are actually drawn (all receptors).
	 * It is sorted by Z while a Z modifier is active.
	 */
	public var receptorGroup:FlxTypedGroup<FlxSprite>;

	public var _eventsDirty:Bool = false;
	public var wasZActive:Bool = false;

	public var preparedMods:Map<String, PreparedModifier>;

	public var preparedModsList:Array<PreparedModifier>;
	public var activeModsList:Array<PreparedModifier>;

	public var activeTweens:Array<ModifierTween>;
	public var scheduledEvents:Array<ScheduledEvent>;

	public var originalStrums:Array<Array<FlxSprite>>;

	/**
	 * Called when a note color event runs. PlayState uses it to recolor
	 * every note currently alive (and the unspawned ones) at once.
	 */
	public var noteColorCallback:Array<Float>->Void;

	/**
	 * Called when a note RGB event runs. The array is one FlxColor per
	 * column; if it has a single entry, it applies to every column.
	 */
	public var noteRGBCallback:Array<Int>->Void;

	public var noteWhiteCallback:Float->Void;

	/** 0 = normal, 1 = white. */
	public var noteWhite:Float = 0;

	var noteWhiteTween:FlxTween;

	/**
	 * Called when the HUD mask effect is activated or deactivated.
	 * Parameters: active, duration in beats.
	 */
	public var hudMaskCallback:Bool->Float->Void;

	// Base values are captured lazily: the first time a modifier actually targets
	// a receptor. This avoids locking the freeplay drop-in tween / stale positions.
	public var strumBaseX:Array<Float>;
	public var strumBaseY:Array<Float>;
	public var strumBaseScaleX:Array<Float>;
	public var strumBaseScaleY:Array<Float>;
	public var strumBaseAngle:Array<Float>;
	public var strumBaseAlpha:Array<Float>;
	public var strumBaseCaptured:Array<Bool>;

	// Visual center of the receptor and the distance between its x/y and that
	// center at capture time (offset - origin). This lets us move/scale around
	// the center without touching the vanilla offset logic (confirm anim).
	public var strumBaseCenterX:Array<Float>;
	public var strumBaseCenterY:Array<Float>;
	public var strumBaseOffsetX:Array<Float>;
	public var strumBaseOffsetY:Array<Float>;

	public var strumCurrentZ:Array<Float>;
	public var strumCurrentSpeed:Array<Float>;

	// Raw per-column modifier results, used to move the falling notes with the
	// receptors. These are relative offsets, not final sprite values.
	public var strumCurrentX:Array<Float>;
	public var strumCurrentY:Array<Float>;
	public var strumCurrentAngle:Array<Float>;
	public var strumCurrentAlpha:Array<Float>;
	public var strumCurrentScaleX:Array<Float>;
	public var strumCurrentScaleY:Array<Float>;
	public var strumCurrentSkewX:Array<Float>;
	public var strumCurrentSkewY:Array<Float>;

	public var laneBaseSpeed:Array<Float>;

	/////////////////////////////////////////////////////

	/**
	 * Creates a new modchart manager.
	 *
	 * @param strls The strum lines (lane adapters) from the PlayState.
	 * @param receptors The group that contains every receptor sprite (optional).
	 */
	public function new(strls:Array<ModchartLane>, ?receptors:FlxTypedGroup<FlxSprite>)
	{
		super();

		lanes = strls == null ? [] : strls;
		receptorGroup = receptors;

		preparedMods = new Map();
		preparedModsList = [];
		activeModsList = [];
		activeTweens = [];
		scheduledEvents = [];

		originalStrums = [];

		strumBaseX = [];
		strumBaseY = [];
		strumBaseScaleX = [];
		strumBaseScaleY = [];
		strumBaseAngle = [];
		strumBaseAlpha = [];
		strumBaseCaptured = [];
		strumBaseCenterX = [];
		strumBaseCenterY = [];
		strumBaseOffsetX = [];
		strumBaseOffsetY = [];
		strumCurrentZ = [];
		strumCurrentSpeed = [];
		strumCurrentX = [];
		strumCurrentY = [];
		strumCurrentAngle = [];
		strumCurrentAlpha = [];
		strumCurrentScaleX = [];
		strumCurrentScaleY = [];
		strumCurrentSkewX = [];
		strumCurrentSkewY = [];
		laneBaseSpeed = [];

		wasZActive = false;

		for (slIndex in 0...getStrumLinesLength())
		{
			var lane = lanes[slIndex];
			laneBaseSpeed[slIndex] = lane.speed;

			originalStrums[slIndex] = [];
			for (sIndex in 0...getStrumLength(slIndex))
			{
				var strum = lane.strums.members[sIndex];
				originalStrums[slIndex][sIndex] = strum;

				var idx = getIndex(slIndex, sIndex);
				strumBaseX[idx] = 0;
				strumBaseY[idx] = 0;
				strumBaseScaleX[idx] = 1;
				strumBaseScaleY[idx] = 1;
				strumBaseAngle[idx] = 0;
				strumBaseAlpha[idx] = 1;
				strumBaseCaptured[idx] = false;
				strumBaseCenterX[idx] = 0;
				strumBaseCenterY[idx] = 0;
				strumBaseOffsetX[idx] = 0;
				strumBaseOffsetY[idx] = 0;
				strumCurrentZ[idx] = 0;
				strumCurrentSpeed[idx] = 1;
				strumCurrentX[idx] = 0;
				strumCurrentY[idx] = 0;
				strumCurrentAngle[idx] = 0;
				strumCurrentAlpha[idx] = 1;
				strumCurrentScaleX[idx] = 1;
				strumCurrentScaleY[idx] = 1;
				strumCurrentSkewX[idx] = 0;
				strumCurrentSkewY[idx] = 0;
			}
		}
	}

	// Public API ///////////////////////////////////////////////////

	/**
	 * Prepare a modifier to be used.
	 *
	 * @param tag The tag of the modifier.
	 * @param factory The factory function of the modifier.
	 * @param strumLine The strum line index of the modifier (-1 for all).
	 * @param strumIndex The strum index of the modifier (-1 for all).
	 */
	public function prepareMod(tag:String, factory:Void->BaseModifier, strumLine:Int = -1, strumIndex:Int = -1):Void
	{
		if (tag == null || tag == "" || factory == null)
			return;
		if (preparedMods.exists(tag))
			return;

		var instance = factory();
		if (instance == null)
			return;

		instance.manager = this;
		instance.strumLineIndex = strumLine;
		instance.strumIndex = strumIndex;

		var pm:PreparedModifier = {
			tag: tag,
			strumLine: strumLine,
			strumIndex: strumIndex,
			modifierName: instance.name,
			instance: instance,
			defaultValue: instance.value,
			defaultSubValues: instance.subValues.copy()
		};

		preparedMods.set(tag, pm);
		preparedModsList.push(pm);
	}

	/**
	 * Set the value of a modifier at a specific beat.
	 */
	public function setMod(beat:Float, props:Dynamic):Void
	{
		if (props == null)
			return;

		scheduleEvent(beat, function()
		{
			for (tag in Reflect.fields(props))
			{
				if (!preparedMods.exists(tag))
					continue;
				var val:Float = Reflect.field(props, tag);
				preparedMods.get(tag).instance.value = val;
				preparedMods.get(tag).instance.markDirty();
			}
		});

		log('setMod (multiple) scheduled at beat $beat');
	}

	/**
	 * Applies a note hue array immediately, including notes already on screen
	 * and notes waiting in the unspawned queue.
	 */
	public function setNoteColors(colors:Array<Float>):Void
	{
		if (noteColorCallback != null)
			noteColorCallback(colors);
	}

	/**
	 * Schedules a note color change for a specific beat.
	 */
	public function setNoteColorsAt(beat:Float, colors:Array<Float>):Void
	{
		if (colors == null)
			return;

		var copy = colors.copy();
		scheduleEvent(beat, function()
		{
			setNoteColors(copy);
		});
	}

	/**
	 * Applies an RGB tint immediately to every existing note and receptor.
	 */
	public function setNoteRGB(colors:Array<Int>):Void
	{
		if (noteRGBCallback != null)
			noteRGBCallback(colors);
	}

	/**
	 * Schedules an RGB tint change for a specific beat.
	 */
	public function setNoteRGBAt(beat:Float, colors:Array<Int>):Void
	{
		if (colors == null || colors.length == 0)
			return;

		var copy = colors.copy();
		scheduleEvent(beat, function()
		{
			setNoteRGB(copy);
		});
	}

	/**
	 * Aplica el nivel de blanco inmediatamente (0 = normal, 1 = blanco).
	 */
	public function setNoteWhite(amount:Float):Void
	{
		if (noteWhiteTween != null)
		{
			noteWhiteTween.cancel();
			noteWhiteTween = null;
		}

		applyNoteWhite(amount);
	}

	function applyNoteWhite(amount:Float):Void
	{
		noteWhite = amount;
		if (noteWhiteCallback != null)
			noteWhiteCallback(amount);
	}

	/**
	 * Programa un nivel de blanco para un beat.
	 */
	public function setNoteWhiteAt(beat:Float, amount:Float):Void
	{
		scheduleEvent(beat, function()
		{
			setNoteWhite(amount);
		});
	}

	/**
	 * Hace un ease del nivel de blanco desde el valor actual hasta target.
	 * durationBeats está en beats.
	 */
	public function easeNoteWhiteAt(beat:Float, durationBeats:Float, easeFunc:Float->Float, target:Float):Void
	{
		scheduleEvent(beat, function()
		{
			if (noteWhiteTween != null)
				noteWhiteTween.cancel();

			noteWhiteTween = FlxTween.num(noteWhite, target, (Conductor.crochet / 1000) * durationBeats, {ease: easeFunc},
				function(v:Float)
				{
					applyNoteWhite(v);
				});
		});
	}

	/**
	 * Schedules the HUD mask effect. active = true hides the HUD and turns
	 * notes into holes that reveal camGame; active = false restores it.
	 * durationBeats is the transition length in beats.
	 */
	public function setHUDMaskAt(beat:Float, active:Bool, durationBeats:Float = 1):Void
	{
		scheduleEvent(beat, function()
		{
			if (hudMaskCallback != null)
				hudMaskCallback(active, durationBeats);
		});
	}

	/**
	 * Ease the value of a modifier at a specific beat.
	 */
	public function easeMod(beat:Float, duration:Float, easeFunc:Float->Float, props:Dynamic):Void
	{
		if (props == null || duration < 0 || easeFunc == null)
			return;

		scheduleEvent(beat, function()
		{
			for (tag in Reflect.fields(props))
			{
				if (!preparedMods.exists(tag))
					continue;
				var mod = preparedMods.get(tag).instance;
				var toValue:Float = Reflect.field(props, tag);
				activeTweens.push(new ModifierTween(mod, "value", mod.value, toValue, duration, beat, easeFunc));
			}
		});

		log('easeMod (multiple) over $duration beats at beat $beat');
	}

	/**
	 * Set the value of a modifier sub value at a specific beat.
	 */
	public function setModSubValue(tag:String, beat:Float, props:Dynamic):Void
	{
		if (tag == null || tag == "" || props == null)
			return;

		scheduleEvent(beat, function()
		{
			if (!preparedMods.exists(tag))
				return;
			var mod = preparedMods.get(tag).instance;
			for (field in Reflect.fields(props))
			{
				if (!mod.hasSubValue(field))
					continue;
				mod.setSubValue(field, Reflect.field(props, field));
			}
			mod.markDirty();
		});

		log('Added sub value for [' + Reflect.fields(props).join(", ") + '] at beat $beat.');
	}

	/**
	 * Ease the value of a modifier sub value at a specific beat.
	 */
	public function easeModSubValue(tag:String, beat:Float, duration:Null<Float>, easeFunc:Float->Float, props:Dynamic):Void
	{
		if (tag == null || tag == "" || duration == null || duration < 0 || easeFunc == null || props == null)
			return;

		scheduleEvent(beat, function()
		{
			if (!preparedMods.exists(tag))
				return;
			var mod = preparedMods.get(tag).instance;
			for (field in Reflect.fields(props))
			{
				if (!mod.hasSubValue(field))
					continue;
				activeTweens.push(new ModifierTween(mod, field, mod.getSubValue(field), Reflect.field(props, field), duration, beat, easeFunc));
			}
			log('Added ease for sub value for [' + Reflect.fields(props).join(", ") + '] at beat $beat.');
		});
	}

	/**
	 * Remove a modifier.
	 */
	public function removeMod(tag:String):Void
	{
		var pm = preparedMods.get(tag);
		if (pm != null)
		{
			preparedModsList.remove(pm);
			activeModsList.remove(pm);
		}
		preparedMods.remove(tag);
	}

	/////////////////////////////////////////////////////

	public function log(msg:String):Void
	{
		if (!showLogs)
			return;
		trace('[ModchartManager] ' + msg);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (!active)
			return;

		if (_eventsDirty)
		{
			scheduledEvents.sort(sortEvents);
			_eventsDirty = false;
		}

		var beat = getCurrentBeat();

		var i = 0;
		while (i < scheduledEvents.length)
		{
			var ev = scheduledEvents[i];
			if (ev == null)
			{
				scheduledEvents.splice(i, 1);
				continue;
			}
			if (beat >= ev.beat)
			{
				if (!ev.executed)
				{
					if (ev.callback != null)
						ev.callback();
					ev.executed = true;
				}
				i++;
				continue;
			}
			break;
		}

		for (tween in activeTweens)
		{
			if (tween != null && tween.active)
				tween.update(beat);
		}

		var j = activeTweens.length - 1;
		while (j >= 0)
		{
			if (activeTweens[j] != null && activeTweens[j].finished)
				activeTweens.splice(j, 1);
			j--;
		}

		applyModifiers(beat);

		for (pm in preparedModsList)
		{
			if (pm != null && pm.instance != null)
				pm.instance.finishBeatUpdate(beat);
		}
	}

	override public function destroy():Void
	{
		clear();
		super.destroy();
	}

	public function applyModifiers(beat:Float):Void
	{
		activeModsList.resize(0);
		for (pm in preparedModsList)
		{
			if (pm != null && pm.instance != null && pm.instance.isActive())
				activeModsList.push(pm);
		}

		var anyZ = false;

		for (slIndex in 0...getStrumLinesLength())
		{
			var laneSpeed = 1.0;

			for (sIndex in 0...getStrumLength(slIndex))
			{
				var strum = getStrum(slIndex, sIndex);
				if (strum == null)
					continue;

				var idx = getIndex(slIndex, sIndex);

				var hasActiveMod = false;
				for (pm in activeModsList)
				{
					if (targetsStrum(pm, slIndex, sIndex))
					{
						hasActiveMod = true;
						break;
					}
				}

				// Nothing affects this receptor yet: leave it alone so other
				// engine tweens (freeplay drop-in) can still run normally.
				if (!hasActiveMod && !strumBaseCaptured[idx])
					continue;

				// Capture the base transform right before the first modifier
				// is applied to this receptor.
				if (!strumBaseCaptured[idx])
					captureBaseline(idx, strum);

				var rx:Float = 0;
				var ry:Float = 0;
				var rz:Float = 0;
				var rangle:Float = 0;
				var ralpha:Float = 1;
				var rscaleX:Float = 1;
				var rscaleY:Float = 1;
				var rskewX:Float = 0;
				var rskewY:Float = 0;
				var rspeed:Float = 1;
				var speedChanged:Bool = false;

				for (pm in activeModsList)
				{
					if (!targetsStrum(pm, slIndex, sIndex))
						continue;

					var r = pm.instance.calculate(beat, sIndex);
					if (r == null)
						continue;

					rx += r.x;
					ry += r.y;
					rz += r.z;
					rangle += r.angle;
					ralpha *= r.alpha;
					rscaleX *= r.scaleX;
					rscaleY *= r.scaleY;
					rskewX += r.skewX;
					rskewY += r.skewY;

					if (!Math.isNaN(r.speed))
					{
						rspeed *= r.speed;
						speedChanged = true;
					}
				}

				strumCurrentZ[idx] = rz;
				strumCurrentSpeed[idx] = speedChanged ? rspeed : 1;
				strumCurrentX[idx] = rx;
				strumCurrentY[idx] = ry;
				strumCurrentAngle[idx] = rangle;
				strumCurrentAlpha[idx] = ralpha;
				strumCurrentScaleX[idx] = rscaleX;
				strumCurrentScaleY[idx] = rscaleY;
				strumCurrentSkewX[idx] = rskewX;
				strumCurrentSkewY[idx] = rskewY;

				if (rz != 0)
					anyZ = true;

				var finalScaleX = strumBaseScaleX[idx] * rscaleX;
				var finalScaleY = strumBaseScaleY[idx] * rscaleY;

				// Work with the receptor's center from the start: both the
				// normal movement and the Z perspective move/scale around it.
				var centerX = strumBaseCenterX[idx] + rx;
				var centerY = strumBaseCenterY[idx] + ry;

				if (rz != 0)
				{
					var perspective:Float = focalLength / (focalLength + rz);
					centerX = FlxG.width * 0.5 + (centerX - FlxG.width * 0.5) * perspective;
					centerY = FlxG.height * 0.5 + (centerY - FlxG.height * 0.5) * perspective;
					finalScaleX *= perspective;
					finalScaleY *= perspective;
				}

				strum.angle = strumBaseAngle[idx] + rangle;
				strum.alpha = strumBaseAlpha[idx] * ralpha;
				strum.scale.set(finalScaleX, finalScaleY);

				if (Std.isOfType(strum, ModchartSprite))
				{
					var modchartStrum:ModchartSprite = cast strum;
					modchartStrum.skewX = rskewX;
					modchartStrum.skewY = rskewY;
				}

				// Place the receptor by its center. Do not call updateHitbox()
				// here: it rewrites offset/origin and would break the confirm
				// animation offsets that vanilla PlayState manages.
				strum.x = centerX + strumBaseOffsetX[idx];
				strum.y = centerY + strumBaseOffsetY[idx];

				if (sIndex == 0)
					laneSpeed = strumCurrentSpeed[idx];
			}

			lanes[slIndex].speed = laneSpeed;
		}

		if (anyZ || wasZActive)
		{
			sortReceptors();

			// Once every Z modifier is gone, sorting one more time restores
			// the original receptor order (ties are broken by original index).
			wasZActive = anyZ;
		}
	}

	function captureBaseline(idx:Int, strum:FlxSprite):Void
	{
		strumBaseX[idx] = strum.x;
		strumBaseY[idx] = strum.y;
		strumBaseScaleX[idx] = strum.scale.x;
		strumBaseScaleY[idx] = strum.scale.y;
		strumBaseAngle[idx] = strum.angle;
		strumBaseAlpha[idx] = strum.alpha;

		// screen center = x - offset + origin, so x = center + (offset - origin).
		// Keep that relation fixed and never rewrite offset/origin here: the
		// vanilla confirm animation changes them on purpose.
		strumBaseOffsetX[idx] = strum.offset.x - strum.origin.x;
		strumBaseOffsetY[idx] = strum.offset.y - strum.origin.y;
		strumBaseCenterX[idx] = strum.x - strumBaseOffsetX[idx];
		strumBaseCenterY[idx] = strum.y - strumBaseOffsetY[idx];
		strumBaseCaptured[idx] = true;
	}

	/**
	 * Forces all base transforms to be captured from the current receptor state.
	 * Useful if something else moved the strums before the first modifier.
	 */
	public function refreshBaselines():Void
	{
		for (slIndex in 0...getStrumLinesLength())
		{
			for (sIndex in 0...getStrumLength(slIndex))
			{
				var strum = getStrum(slIndex, sIndex);
				if (strum == null)
					continue;
				captureBaseline(getIndex(slIndex, sIndex), strum);
			}
		}
	}

	public function targetsStrum(pm:PreparedModifier, slIndex:Int, sIndex:Int):Bool
	{
		return (pm.strumLine == -1 || pm.strumLine == slIndex) && (pm.strumIndex == -1 || pm.strumIndex == sIndex);
	}

	public function getCurrentBeat():Float
	{
		if (Conductor.crochet > 0)
			return Conductor.songPosition / Conductor.crochet;
		return 0;
	}

	public function scheduleEvent(beat:Float, cb:Void->Void):Void
	{
		scheduledEvents.push({beat: beat, callback: cb, executed: false});
		_eventsDirty = true;
	}

	public function getStrum(strlIndex:Int, strumIndex:Int):FlxSprite
	{
		if (strlIndex < 0 || strlIndex >= originalStrums.length)
			return null;
		if (strumIndex < 0 || strumIndex >= originalStrums[strlIndex].length)
			return null;
		return originalStrums[strlIndex][strumIndex];
	}

	public function getStrumLinesLength():Int
	{
		return lanes == null ? 0 : lanes.length;
	}

	public function getStrumLength(strlIndex:Int):Int
	{
		if (lanes == null || strlIndex < 0 || strlIndex >= lanes.length)
			return 0;
		return lanes[strlIndex].getLength();
	}

	public function getKeyCount(strumLine:Int = 0):Int
	{
		return getStrumLength(strumLine);
	}

	public function getStrumSpeed(strumLine:Int = 0):Float
	{
		if (strumLine < 0 || strumLine >= laneBaseSpeed.length)
			return 1;
		return laneBaseSpeed[strumLine];
	}

	/**
	 * Current speed multiplier for one receptor.
	 *
	 * @param strumLine 0 = opponent, 1 = player (same order as the lanes array).
	 * @param strumIndex The column (Note.noteData / receptor ID).
	 */
	public function getSpeed(strumLine:Int = 0, strumIndex:Int = 0):Float
	{
		if (strumLine < 0 || strumLine >= getStrumLinesLength())
			return 1;
		if (strumIndex < 0)
			strumIndex = 0;

		var idx = getIndex(strumLine, strumIndex);
		if (idx < 0 || idx >= strumCurrentSpeed.length)
			return 1;
		var speed = strumCurrentSpeed[idx];
		return (speed == 0 || Math.isNaN(speed)) ? 1 : speed;
	}

	/**
	 * Whether any active modifier currently targets this receptor column.
	 */
	function laneHasMods(strumLine:Int, strumIndex:Int):Bool
	{
		for (pm in activeModsList)
		{
			if (pm != null && pm.instance != null && targetsStrum(pm, strumLine, strumIndex))
				return true;
		}
		return false;
	}

	/**
	 * Whether any active modifier currently changes alpha on this column.
	 */
	function laneHasAlphaMods(strumLine:Int, strumIndex:Int):Bool
	{
		for (pm in activeModsList)
		{
			if (pm != null && pm.instance != null && pm.instance.affectsAlpha && targetsStrum(pm, strumLine, strumIndex))
				return true;
		}
		return false;
	}

	/**
	 * Aggregates every modifier targeting a column at an arbitrary beat.
	 * Used for sustain segments, which are sampled at their own beat offset.
	 */
	function getModAggregate(strumLine:Int, strumIndex:Int, beat:Float):ModAggregate
	{
		var out:ModAggregate = {x: 0, y: 0, z: 0, angle: 0, alpha: 1, scaleX: 1, scaleY: 1, skewX: 0, skewY: 0};

		for (pm in activeModsList)
		{
			if (pm == null || pm.instance == null || !targetsStrum(pm, strumLine, strumIndex))
				continue;

			var r = pm.instance.calculate(beat, strumIndex);
			if (r == null)
				continue;

			out.x += r.x;
			out.y += r.y;
			out.z += r.z;
			out.angle += r.angle;
			out.alpha *= r.alpha;
			out.scaleX *= r.scaleX;
			out.scaleY *= r.scaleY;
			out.skewX += r.skewX;
			out.skewY += r.skewY;
		}

		return out;
	}

	/**
	 * Applies the current modifier results of one column to a falling note.
	 * The note is anchored to the already-transformed receptor of its column,
	 * so it stays aligned while the modifiers (including Z) change.
	 *
	 * @param note The note to transform.
	 * @param strumLine 0 = opponent, 1 = player (same order as the lanes array).
	 * @param strumIndex The column (Note.noteData).
	 */
	public function applyNoteModchart(note:Note, strumLine:Int, strumIndex:Int):Void
	{
		if (note == null || strumLine < 0 || strumLine >= getStrumLinesLength())
			return;
		if (strumIndex < 0)
			strumIndex = 0;

		var idx = getIndex(strumLine, strumIndex);
		if (idx < 0 || idx >= strumCurrentX.length)
			return;

		if (!note.modchartBaseCaptured)
		{
			note.modchartBaseX = note.x;
			note.modchartBaseAngle = note.angle;
			note.modchartBaseScaleX = note.scale.x;
			note.modchartBaseScaleY = note.scale.y;
			note.modchartBaseCaptured = true;
		}

		var hasLaneMods:Bool = laneHasMods(strumLine, strumIndex);

		var rx:Float = strumCurrentX[idx];
		var ry:Float = strumCurrentY[idx];
		var rz:Float = strumCurrentZ[idx];
		var rangle:Float = strumCurrentAngle[idx];
		var ralpha:Float = strumCurrentAlpha[idx];
		var rscaleX:Float = strumCurrentScaleX[idx];
		var rscaleY:Float = strumCurrentScaleY[idx];
		var rskewX:Float = strumCurrentSkewX[idx];
		var rskewY:Float = strumCurrentSkewY[idx];
		var hasAlphaMods:Bool = laneHasAlphaMods(strumLine, strumIndex);

		// Sustain segments are separate sprites. Sample the modifier math for
		// each one at its own distance from the receptor, so a hold bends or
		// waves with the modchart instead of moving like a rigid stick.
		if (note.isSustainNote && hasLaneMods && sustainDeform != 0 && Conductor.crochet > 0)
		{
			// currentBeat + this distance is the note's own beat: every sustain
			// segment gets the modifier math evaluated at its own time, so the
			// hold becomes a curve instead of a straight stick.
			var distance:Float = (note.strumTime - Conductor.songPosition) / Conductor.crochet;
			if (distance != 0)
			{
				var mods = getModAggregate(strumLine, strumIndex, getCurrentBeat() + distance * sustainDeform);
				rx = mods.x;
				ry = mods.y;
				rz = mods.z;
				rangle = mods.angle;
				ralpha = mods.alpha;
				rscaleX = mods.scaleX;
				rscaleY = mods.scaleY;
				rskewX = mods.skewX;
				rskewY = mods.skewY;
			}
		}

		// With no active modifier on this column (or without a captured
		// baseline), leave the note in its vanilla position.
		if (!strumBaseCaptured[idx] || !hasLaneMods)
		{
			note.scale.set(note.modchartBaseScaleX, note.modchartBaseScaleY);
			note.centerOffsets();
			note.x = note.modchartBaseX;
			note.angle = note.modchartBaseAngle;
			note.skewX = 0;
			note.skewY = 0;
			restoreNoteAlpha(note);
			return;
		}

		// The note keeps its vanilla origin (frame center), so its visual
		// center is always `x + width / 2`. Keep that center as the anchor
		// for both movement and Z, just like the receptors.
		var halfW:Float = note.width * 0.5;
		var halfH:Float = note.height * 0.5;
		var centerX:Float = note.modchartBaseX + halfW + rx;
		var centerY:Float = note.y + halfH + ry;

		var finalScaleX:Float = note.modchartBaseScaleX * rscaleX;
		var finalScaleY:Float = note.modchartBaseScaleY * rscaleY;

		if (rz != 0)
		{
			var perspective:Float = focalLength / (focalLength + rz);
			centerX = FlxG.width * 0.5 + (centerX - FlxG.width * 0.5) * perspective;
			centerY = FlxG.height * 0.5 + (centerY - FlxG.height * 0.5) * perspective;
			finalScaleX *= perspective;
			finalScaleY *= perspective;
		}

		note.angle = note.modchartBaseAngle + rangle;
		note.scale.set(finalScaleX, finalScaleY);
		note.skewX = rskewX;
		note.skewY = rskewY;
		note.centerOffsets();
		note.x = centerX - halfW;
		note.y = centerY - halfH;

		if (hasAlphaMods)
		{
			if (!note.modchartBaseAlphaCaptured)
			{
				note.modchartBaseAlpha = note.alpha;
				note.modchartBaseAlphaCaptured = true;
			}
			note.alpha = note.modchartBaseAlpha * ralpha;
			note.modchartAlphaModified = true;
		}
		else
		{
			restoreNoteAlpha(note);
		}
	}

	/**
	 * Restores the vanilla alpha of a note once no alpha modifier affects it.
	 * This keeps the sustain fade and the tooLate fade working normally.
	 */
	function restoreNoteAlpha(note:Note):Void
	{
		if (!note.modchartAlphaModified)
			return;
		note.alpha = note.modchartBaseAlpha;
		note.modchartAlphaModified = false;
	}

	/**
	 * Rebuilds the modchart state for the given beat.
	 *
	 * Used when seeking: every modifier is reset to its initial state, then
	 * all scheduled events up to the target beat are replayed. Events after
	 * the target stay pending and will run when the song reaches them again.
	 */
	public function seekToBeat(beat:Float):Void
	{
		// Note colors are global, so restore the defaults before replaying
		// the events that belong to the target beat.
		setNoteColors([1.0, 1.0, 1.0, 1.0]);
		setNoteRGB([0xFFFFFFFF]);
		setNoteWhite(0);

		// Restore the HUD before replaying the mask events for the target beat.
		if (hudMaskCallback != null)
			hudMaskCallback(false, 0);

		for (pm in preparedModsList)
		{
			if (pm == null || pm.instance == null)
				continue;

			var instance = pm.instance;
			instance.value = pm.defaultValue;
			instance.subValues = pm.defaultSubValues.copy();
			instance.markDirty();
		}

		activeTweens = [];

		for (ev in scheduledEvents)
		{
			if (ev != null)
				ev.executed = false;
		}

		scheduledEvents.sort(sortEvents);
		_eventsDirty = false;

		for (ev in scheduledEvents)
		{
			if (ev == null || ev.beat > beat)
				break;

			try
			{
				if (ev.callback != null)
					ev.callback();
			}
			catch (e:Dynamic)
			{
				trace('[ModchartManager] Error while seeking event at beat ${ev.beat}: $e');
			}

			ev.executed = true;
		}

		// Eases that started before the target beat need to be advanced to
		// their correct mid-point value.
		for (tween in activeTweens)
		{
			if (tween != null && tween.active)
				tween.update(beat);
		}

		var j = activeTweens.length - 1;
		while (j >= 0)
		{
			if (activeTweens[j] == null || activeTweens[j].finished)
				activeTweens.splice(j, 1);
			j--;
		}

		applyModifiers(beat);

		for (pm in preparedModsList)
		{
			if (pm != null && pm.instance != null)
				pm.instance.finishBeatUpdate(beat);
		}
	}

	public function clearScheduled():Void
	{
		scheduledEvents = [];
	}

	public function clear():Void
	{
		preparedMods.clear();
		preparedModsList = [];
		activeModsList = [];
		activeTweens = [];
		scheduledEvents = [];
	}

	inline function getIndex(strumLine:Int, strumIndex:Int):Int
	{
		return strumLine * 10 + strumIndex;
	}

	/**
	 * Finds the original index of a receptor sprite, used to restore the
	 * original draw order when no Z modifier is active.
	 */
	function getOriginalIndex(sprite:FlxSprite):Int
	{
		for (slIndex in 0...originalStrums.length)
		{
			var laneStrums = originalStrums[slIndex];
			if (laneStrums == null)
				continue;
			for (sIndex in 0...laneStrums.length)
			{
				if (laneStrums[sIndex] == sprite)
					return getIndex(slIndex, sIndex);
			}
		}
		return -1;
	}

	function sortReceptors():Void
	{
		if (receptorGroup == null || receptorGroup.members == null)
			return;

		receptorGroup.members.sort(function(a:FlxSprite, b:FlxSprite):Int
		{
			var idxA = getOriginalIndex(a);
			var idxB = getOriginalIndex(b);

			var zA = (idxA >= 0 && idxA < strumCurrentZ.length) ? strumCurrentZ[idxA] : 0;
			var zB = (idxB >= 0 && idxB < strumCurrentZ.length) ? strumCurrentZ[idxB] : 0;

			if (zA == zB)
				return idxA - idxB;

			return zA > zB ? -1 : 1;
		});
	}

	public function sortEvents(a:ScheduledEvent, b:ScheduledEvent):Int
	{
		if (a == null || b == null)
			return 0;
		return a.beat < b.beat ? -1 : a.beat > b.beat ? 1 : 0;
	}
}
