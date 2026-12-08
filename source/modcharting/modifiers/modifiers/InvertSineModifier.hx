package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class InvertSineModifier extends BaseModifier
{
	public function new()
	{
		super("InvertSine");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += FlxMath.fastSin(Conductor.songPosition * 0.004) * (Note.swagWidth * (lane % 2 == 0 ? 1 : -1) * value * 0.5);
	}
}

