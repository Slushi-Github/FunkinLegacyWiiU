package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class TinyModifier extends BaseModifier
{
	public function new()
	{
		super("Tiny");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleX *= (1 - value);
		result.scaleY *= (1 - value);
	}
}

