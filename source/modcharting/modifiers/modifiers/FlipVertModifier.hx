package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class FlipVertModifier extends BaseModifier
{
	public function new(name:String = "Flip")
	{
		super(name);
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var keyCount:Int = manager.getKeyCount(strumLineIndex == -1 ? 0 : strumLineIndex);
		if (keyCount <= 0)
			keyCount = 4;

		var nd:Int = lane % keyCount;
		var newPos:Float = FlxMath.remapToRange(nd, 0, keyCount, keyCount, -keyCount);

		result.x += Note.swagWidth * newPos * value;
		result.x -= Note.swagWidth * value;
	}
}

