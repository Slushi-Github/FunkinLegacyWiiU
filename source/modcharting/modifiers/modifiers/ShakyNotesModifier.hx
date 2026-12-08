package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;

class ShakyNotesModifier extends BaseModifier
{
	public function new()
	{
		super("ShakyNotes");
	}

	override public function initDefaults():Void
	{
		subValues.set("speed", 1.0);
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var keyCount = manager.getKeyCount(strumLineIndex == -1 ? 0 : strumLineIndex);

		result.x += FlxMath.fastSin(500)
			+ value * (Math.cos(Conductor.songPosition * 4 * 0.2)
				+ ((lane % keyCount) * 0.2) - 0.002) * (Math.sin(100
				- (120 * getSubValue('speed') * 0.4)));

		result.y += FlxMath.fastSin(500)
			+ value * (Math.cos(Conductor.songPosition * 8 * 0.2)
				+ ((lane % keyCount) * 0.2) - 0.002) * (Math.sin(100
				- (120 * getSubValue('speed') * 0.4)));
	}
}
