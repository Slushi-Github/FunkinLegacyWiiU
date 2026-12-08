package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class BounceModifier extends BaseModifier
{
	public function new(name:String = "Bounce")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("speed", 1.0);
		subValues.set("useAlt", 0.0);
	}

	public function bounceMath(curPos:Float):Float
	{
		var speed:Float = getSubValue("speed");
		var usesAlt:Bool = getSubValue("useAlt") >= 0.5;

		if (usesAlt)
			return Note.swagWidth * Math.abs(FlxMath.fastCos(curPos * 0.005 * (speed * 2))) * value;
		return Note.swagWidth * Math.abs(FlxMath.fastSin(curPos * 0.005 * (speed * 2))) * value;
	}

	public function tanBounceMath(curPos:Float):Float
	{
		var speed:Float = getSubValue("speed");
		var usesAlt:Bool = getSubValue("useAlt") >= 0.5;

		if (usesAlt)
			return Note.swagWidth * Math.abs(1 / Math.sin(curPos * 0.005 * (speed * 2))) * value;
		return Note.swagWidth * Math.abs(Math.tan(curPos * 0.005 * (speed * 2))) * value;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += bounceMath(Conductor.songPosition);
	}
}

