package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralZModifier extends SpiralModifier
{
	public function new() super("SpiralZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += spiralMath(spiralPos());
}

