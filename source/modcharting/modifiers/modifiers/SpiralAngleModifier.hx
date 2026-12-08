package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

import modcharting.modifiers.modifiers.SpiralModifier;
class SpiralAngleModifier extends SpiralModifier
{
	public function new() super("SpiralAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += spiralMath(spiralPos());
}

