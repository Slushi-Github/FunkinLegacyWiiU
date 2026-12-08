package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

/**
 * Rotates the receptor and its falling notes. The value is in degrees.
 */
class AngleModifier extends BaseModifier
{
	public function new()
	{
		super("Angle");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.angle += value;
	}
}
