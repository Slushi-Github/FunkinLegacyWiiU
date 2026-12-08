package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class RealGamesModifier extends BaseModifier
{
	public function new()
	{
		super("RealGames");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var keyCount:Int = manager.getKeyCount(strumLineIndex == -1 ? 0 : strumLineIndex);
		if (keyCount <= 0)
			keyCount = 4;

		var laneThing:Int = lane % keyCount;
		if (laneThing == 0 || laneThing == 3)
			result.x += Note.swagWidth * (laneThing == 0 ? 1 : -1) * value * 3;
	}
}

