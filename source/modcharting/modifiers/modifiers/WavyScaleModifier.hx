package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyScaleModifier extends WavyModifier
{
	public function new() super("WavyScale");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var m:Float = wavyMath(lane) - 1;
		result.scaleX += m;
		result.scaleY += m;
	}
}

