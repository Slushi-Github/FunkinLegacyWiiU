package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class ShrinkModifier extends BaseModifier
{
	public function new()
	{
		super("Shrink");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var scaleMult:Float = 1 + (Conductor.songPosition * 0.001 * value);
		result.scaleX *= scaleMult;
		result.scaleY *= scaleMult;
	}
}

