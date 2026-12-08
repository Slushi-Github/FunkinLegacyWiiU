package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class FlipSineModifier extends BaseModifier
{
	public function new()
	{
		super("FlipSine");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var keyCount:Int = manager.getKeyCount(strumLineIndex == -1 ? 0 : strumLineIndex);
		if (keyCount <= 0)
			keyCount = 4;

		var nd:Int = lane % keyCount;
		var newPos:Float = (nd - 1.5) * -2;

		result.x += FlxMath.fastSin(Conductor.songPosition * 0.004) * (Note.swagWidth * newPos * value * 0.5);
	}
}
