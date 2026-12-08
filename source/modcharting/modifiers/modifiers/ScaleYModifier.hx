package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class ScaleYModifier extends BaseModifier
{
	public function new()
	{
		super("ScaleY");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleY += (value - 1);
	}
}
