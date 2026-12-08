package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class XModifier extends BaseModifier
{
	public function new()
	{
		super("X");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += value;
	}
}
