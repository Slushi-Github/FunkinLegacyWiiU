package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class SkewYModifier extends BaseModifier
{
	public function new()
	{
		super("SkewY");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.skewY += value;
	}
}
