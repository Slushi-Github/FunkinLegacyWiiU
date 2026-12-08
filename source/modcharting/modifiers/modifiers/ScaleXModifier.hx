package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class ScaleXModifier extends BaseModifier
{
	public function new()
	{
		super("ScaleX");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleX += (value - 1);
	}
}

