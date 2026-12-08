package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralScaleXModifier extends SpiralModifier
{
	public function new() super("SpiralScaleX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleX += spiralMath(spiralPos()) * 0.01;
}

