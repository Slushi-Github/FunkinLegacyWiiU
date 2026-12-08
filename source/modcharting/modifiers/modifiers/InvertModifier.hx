package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class InvertModifier extends BaseModifier
{
	public function new()
	{
		super("Invert");
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += Note.swagWidth * (lane % 2 == 0 ? 1 : -1) * value;
	}
}

