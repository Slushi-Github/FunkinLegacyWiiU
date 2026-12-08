package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralXModifier extends SpiralModifier
{
	public function new() super("SpiralX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += spiralMath(spiralPos());
}

