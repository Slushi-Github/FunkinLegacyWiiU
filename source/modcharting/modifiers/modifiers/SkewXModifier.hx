package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class SkewXModifier extends BaseModifier
{
	public function new()
	{
		super("SkewX");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.skewX += value;
	}
}
