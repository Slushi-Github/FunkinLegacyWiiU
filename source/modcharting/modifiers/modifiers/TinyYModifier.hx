package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class TinyYModifier extends BaseModifier
{
	public function new()
	{
		super("TinyY");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleY *= (1 - value);
	}
}

