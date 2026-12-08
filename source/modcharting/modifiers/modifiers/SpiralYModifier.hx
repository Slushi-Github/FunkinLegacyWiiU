package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralYModifier extends SpiralModifier
{
	public function new() super("SpiralY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += spiralMath(spiralPos());
}

