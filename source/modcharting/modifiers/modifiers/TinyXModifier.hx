package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class TinyXModifier extends BaseModifier
{
	public function new()
	{
		super("TinyX");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleX *= (1 - value);
	}
}

