package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class SpeedModifier extends BaseModifier
{
	public function new()
	{
		super("Speed");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		if (value == 0)
			return;

		var line = strumLineIndex == -1 ? 0 : strumLineIndex;
		result.speed = manager.getStrumSpeed(line) * value;
	}
}
