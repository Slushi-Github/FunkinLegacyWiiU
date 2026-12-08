package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class MiniModifier extends BaseModifier
{
	public function new()
	{
		super("Mini");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.scaleX *= value;
		result.scaleY *= value;
		result.x -= (Note.swagWidth / 2) * (result.scaleX - 1);
		result.y += (Note.swagWidth / 2) * (result.scaleY - 1);
	}
}
