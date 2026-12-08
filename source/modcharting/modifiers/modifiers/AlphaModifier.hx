package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

/**
 * Changes the opacity of the receptor and its falling notes.
 * The value is the final alpha (1 = normal, 0 = invisible).
 */
class AlphaModifier extends BaseModifier
{
	public function new()
	{
		super("Alpha");
		value = 1;
		affectsAlpha = true;
	}

	override public function isActive():Bool
	{
		return value != 1;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.alpha *= Math.max(0, Math.min(1, value));
	}
}
