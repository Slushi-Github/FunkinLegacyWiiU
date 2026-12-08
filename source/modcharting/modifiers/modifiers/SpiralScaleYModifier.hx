package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralScaleYModifier extends SpiralModifier
{
	public function new() super("SpiralScaleY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleY += spiralMath(spiralPos()) * 0.01;
}
