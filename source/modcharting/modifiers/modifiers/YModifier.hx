package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class YModifier extends BaseModifier
{
	public function new()
	{
		super("Y");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.y += value;
	}
}
