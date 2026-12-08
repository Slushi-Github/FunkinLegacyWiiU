package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class ScaleModifier extends BaseModifier
{
	public function new()
	{
		super("Scale");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleX += (value - 1);
		result.scaleY += (value - 1);
	}
}

