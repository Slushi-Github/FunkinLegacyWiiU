package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class TanWavyScaleModifier extends WavyModifier
{
	public function new() super("TanWavyScale");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var m:Float = tanWavyMath(lane) - 1;
		result.scaleX += m;
		result.scaleY += m;
	}
}

