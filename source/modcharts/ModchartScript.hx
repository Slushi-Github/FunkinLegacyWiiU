package modcharts;

import crowplexus.iris.Iris;
import crowplexus.iris.IrisConfig;
import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import modcharting.ModchartManager;
import modcharting.modifiers.BaseModifier;
import modcharting.modifiers.modifiers.*;
import modcharting.modifiers.modifiers.AlphaModifier;
import modcharting.modifiers.modifiers.AngleModifier;
import modcharting.modifiers.modifiers.BeatXModifier;
import modcharting.modifiers.modifiers.DrunkModifier;
import modcharting.modifiers.modifiers.DrunkXModifier;
import modcharting.modifiers.modifiers.ShakyNotesModifier;
import modcharting.modifiers.modifiers.SpeedModifier;
import modcharting.modifiers.modifiers.TanDrunkXModifier;
import modcharting.modifiers.modifiers.TipsyZModifer;
import modcharting.modifiers.modifiers.TornadoXModifier;
import modcharting.modifiers.modifiers.ZModifier;
import openfl.utils.AssetType;
import openfl.utils.Assets;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

/**
 * Simple HScript support for modcharts.
 *
 * The script lives next to the song JSON:
 *   assets/preload/data/<songFolder>/modchart.hx
 *
 * Example:
 *   prepareMod('drunk', 'DrunkModifier');
 *   prepareMod('alpha', 'AlphaModifier');
 *   easeMod(0, 4, FlxEase.quadOut, {drunk: 1.0, alpha: 0.0});
 *   addEvent(8, function() { trace('beat 8!'); });
 */
class ModchartScript
{
	public var manager:ModchartManager;
	public var script:Iris;

	// Keep the modifier classes alive so Type.resolveClass can find them after
	// hxcpp dead-code elimination.
	static var KEPT_MODIFIERS:Array<Dynamic> = [
		AlphaModifier,
		AngleModifier,
		BeatXModifier,
		DrunkModifier,
		DrunkXModifier,
		ShakyNotesModifier,
		SpeedModifier,
		TanDrunkXModifier,
		TipsyZModifer,
		TornadoXModifier,
		XModifier,
		YModifier,
		ZModifier,
		// Bumpy
		BumpyModifier,
		BumpyXModifier,
		BumpyYModifier,
		BumpyAngleModifier,
		TanBumpyModifier,
		TanBumpyXModifier,
		TanBumpyYModifier,
		TanBumpyAngleModifier,
		// Bounce
		BounceModifier,
		BounceXModifier,
		BounceYModifier,
		BounceZModifier,
		BounceAngleModifier,
		TanBounceXModifier,
		TanBounceYModifier,
		TanBounceZModifier,
		TanBounceAngleModifier,
		// Sine
		SineModifier,
		SineXModifier,
		SineYModifier,
		SineZModifier,
		SineAngleModifier,
		// Digital
		DigitalModifier,
		DigitalXModifier,
		DigitalYModifier,
		DigitalZModifier,
		DigitalAngleModifier,
		// SawTooth
		SawToothModifier,
		SawToothXModifier,
		SawToothYModifier,
		SawToothZModifier,
		SawToothAngleModifier,
		// Square
		SquareModifier,
		SquareXModifier,
		SquareYModifier,
		SquareZModifier,
		SquareAngleModifier,
		// Wavy
		WavyModifier,
		WavyXModifier,
		WavyYModifier,
		WavyZModifier,
		WavyAngleModifier,
		WavyScaleModifier,
		WavyScaleXModifier,
		WavyScaleYModifier,
		TanWavyXModifier,
		TanWavyYModifier,
		TanWavyZModifier,
		TanWavyAngleModifier,
		TanWavyScaleModifier,
		TanWavyScaleXModifier,
		TanWavyScaleYModifier,
		// ZigZag
		ZigZagModifier,
		ZigZagXModifier,
		ZigZagYModifier,
		ZigZagZModifier,
		ZigZagAngleModifier,
		ZigZagScaleModifier,
		ZigZagScaleXModifier,
		ZigZagScaleYModifier,
		// Spiral
		SpiralXModifier,
		SpiralYModifier,
		SpiralZModifier,
		SpiralAngleModifier,
		SpiralScaleModifier,
		SpiralScaleXModifier,
		SpiralScaleYModifier,
		// Flip / invert
		FlipVertModifier,
		InvertModifier,
		VideoGamesModifier,
		RealGamesModifier,
		InvertSineModifier,
		FlipSineModifier,
		// Scale
		MiniModifier,
		ShrinkModifier,
		TinyModifier,
		TinyXModifier,
		TinyYModifier,
		ScaleModifier,
		ScaleXModifier,
		ScaleYModifier,
		// Skew
		SkewModifier,
		SkewXModifier,
		SkewYModifier,
		// Rotate
		StrumLineRotateModifier
	];

	public function new(manager:ModchartManager)
	{
		this.manager = manager;
	}

	static function songFolder(song:String):String
	{
		return song == null ? '' : song.toLowerCase();
	}

	static function filePath(song:String):String
	{
		return 'assets/data/${songFolder(song)}/modchart.hx';
	}

	static function assetPath(song:String):String
	{
		return 'assets/data/${songFolder(song)}/modchart.hx';
	}

	public static function existsFor(song:String):Bool
	{
		if (song == null || song == '')
			return false;

		#if sys
		if (FileSystem.exists(filePath(song)))
			return true;
		#end

		return Assets.exists(assetPath(song), AssetType.TEXT);
	}

	public static function loadForSong(manager:ModchartManager):ModchartScript
	{
		if (manager == null || PlayState.SONG == null)
			return null;

		var song:String = PlayState.SONG.song;
		if (!existsFor(song))
			return null;

		var code:String = null;

		#if sys
		try
		{
			if (FileSystem.exists(filePath(song)))
				code = File.getContent(filePath(song));
			else 
				trace('[ModchartScript] File does not exist: ${filePath(song)}');

			if (code == null || code.trim() == '')
				trace('[ModchartScript] File is empty: ${filePath(song)}');
		}
		catch (e:Dynamic)
		{
			trace('[ModchartScript] Could not read ${filePath(song)}: $e');
		}
		#end

		if (code == null && Assets.exists(assetPath(song), AssetType.TEXT))
			code = Assets.getText(assetPath(song));

		if (code == null || code.trim() == '')
			return null;

		var modchartScript = new ModchartScript(manager);
		modchartScript.load(code, song);
		return modchartScript;
	}

	function load(code:String, song:String):Void
	{
		// Just referencing the array keeps the classes from being stripped.
		if (KEPT_MODIFIERS.length == 0)
			return;

		script = new Iris(code, new IrisConfig('modchart_' + songFolder(song), false, true));

		script.set('manager', manager);
		script.set('Conductor', Conductor);
		script.set('FlxEase', FlxEase);
		script.set('FlxG', FlxG);
		script.set('FlxTween', FlxTween);
		script.set('song', PlayState.SONG);

		script.set('getBeat', function() return manager.getCurrentBeat());
		script.set('getStep', function() return Conductor.songPosition / Conductor.stepCrochet);
		script.set('getSongPosition', function() return Conductor.songPosition);
		script.set('addEvent', function(beat:Float, callback:Void->Void) manager.scheduleEvent(beat, callback));

		// Shortcuts so scripts can call setMod/easeMod directly.
		script.set('setMod', function(beat:Float, props:Dynamic) manager.setMod(beat, props));
		script.set('easeMod', function(beat:Float, duration:Float, easeFunc:Float->Float, props:Dynamic) manager.easeMod(beat, duration, easeFunc, props));
		script.set('setModSubValue', function(tag:String, beat:Float, props:Dynamic) manager.setModSubValue(tag, beat, props));
		script.set('easeModSubValue', function(tag:String, beat:Float, duration:Float, easeFunc:Float->Float, props:Dynamic)
			manager.easeModSubValue(tag, beat, duration, easeFunc, props));
		script.set('removeMod', function(tag:String) manager.removeMod(tag));
		script.set('clearScheduled', function() manager.clearScheduled());
		script.set('setNoteColors', function(beat:Float, colors:Array<Float>) manager.setNoteColorsAt(beat, colors));

		// setNoteRGB(beat, r, g, b) aplica el mismo RGB a todas las columnas.
		script.set('setNoteRGB', function(beat:Float, r:Float, g:Float, b:Float)
		{
			manager.setNoteRGBAt(beat, [FlxColor.fromRGB(Std.int(r), Std.int(g), Std.int(b))]);
		});

		// setNoteRGBLanes(beat, [colorIzq, colorAbajo, colorArriba, colorDer])
		script.set('setNoteRGBLanes', function(beat:Float, colors:Array<Int>) manager.setNoteRGBAt(beat, colors));

		// setNoteWhite(beat, amount): 0 = normal, 1 = totalmente blanco.
		script.set('setNoteWhite', function(beat:Float, amount:Float) manager.setNoteWhiteAt(beat, amount));
		script.set('easeNoteWhite', function(beat:Float, duration:Float, easeFunc:Float->Float, target:Float)
			manager.easeNoteWhiteAt(beat, duration, easeFunc, target));

		// setHUDMask(beat, active, duration): active=true oculta el HUD y
		// convierte las notas en ventanas hacia camGame.
		script.set('setHUDMask', function(beat:Float, active:Bool, duration:Float) manager.setHUDMaskAt(beat, active, duration));

		// prepareMod(tag, 'ClassName', ?strumLine, ?strumIndex)
		script.set('prepareMod', Reflect.makeVarArgs(function(args:Array<Dynamic>):Dynamic
		{
			if (args.length < 2)
				return null;

			var tag:String = Std.string(args[0]);
			var className:String = Std.string(args[1]);
			var strumLine:Int = args.length > 2 ? Std.int(args[2]) : -1;
			var strumIndex:Int = args.length > 3 ? Std.int(args[3]) : -1;

			var cls:Class<Dynamic> = resolveModifierClass(className);
			if (cls == null)
			{
				trace('[ModchartScript] Unknown modifier class: $className');
				return null;
			}

			manager.prepareMod(tag, function() return cast Type.createInstance(cls, []), strumLine, strumIndex);
			return null;
		}));

		try
		{
			script.execute();
		}
		catch (e:Dynamic)
		{
			trace('[ModchartScript] Error running ${filePath(song)}: $e');
		}
	}

	static function resolveModifierClass(name:String):Class<Dynamic>
	{
		if (name == null || name == '')
			return null;

		var cls:Class<Dynamic> = Type.resolveClass(name);
		if (cls == null && !name.contains('.'))
			cls = Type.resolveClass('modcharting.modifiers.modifiers.' + name);

		return cls;
	}

	public function destroy():Void
	{
		if (script != null)
		{
			script.destroy();
			script = null;
		}
	}
}
