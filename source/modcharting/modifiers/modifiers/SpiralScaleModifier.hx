package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralScaleModifier extends SpiralModifier
{
	public function new() super("SpiralScale");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var m:Float = spiralMath(spiralPos()) * 0.01;
		result.scaleX += m;
		result.scaleY += m;
	}
}

