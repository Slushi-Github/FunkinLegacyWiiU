package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class BumpyModifier extends BaseModifier
{
	public function new(name:String = "Bumpy")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("speed", 1.0);
		subValues.set("useAlt", 0.0);
		subValues.set("oldMath", 0.0);
	}

	public function bumpyMath(curPos:Float):Float
	{
		var speed:Float = getSubValue("speed");
		var usesAlt:Bool = getSubValue("useAlt") >= 0.5;

		if (getSubValue("oldMath") >= 0.5)
		{
			if (usesAlt)
				return 40 * FlxMath.fastCos(curPos * 0.01 * speed) * value;
			return 40 * FlxMath.fastSin(curPos * 0.01 * speed) * value;
		}

		if (usesAlt)
			return FlxMath.fastCos(curPos / (Note.swagWidth / 3.0) * speed) * (Note.swagWidth / 2.0) * value;
		return FlxMath.fastSin(curPos / (Note.swagWidth / 3.0) * speed) * (Note.swagWidth / 2.0) * value;
	}

	public function tanBumpyMath(curPos:Float):Float
	{
		var speed:Float = getSubValue("speed");
		var usesAlt:Bool = getSubValue("useAlt") >= 0.5;

		if (getSubValue("oldMath") >= 0.5)
		{
			if (usesAlt)
				return 40 * (1 / Math.sin(curPos * 0.01 * speed)) * value;
			return 40 * Math.tan(curPos * 0.01 * speed) * value;
		}

		if (usesAlt)
			return (1 / Math.sin(curPos / (Note.swagWidth / 3.0) * speed)) * (Note.swagWidth / 2.0) * value;
		return Math.tan(curPos / (Note.swagWidth / 3.0) * speed) * (Note.swagWidth / 2.0) * value;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.z += bumpyMath(Conductor.songPosition);
	}
}

