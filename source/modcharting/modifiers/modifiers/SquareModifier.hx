package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class SquareModifier extends BaseModifier
{
	public function new(name:String = "Square")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("mult", 1.0);
		subValues.set("yoffset", 0.0);
		subValues.set("xoffset", 0.0);
	}

	public function squareMath(lane:Int, curPos:Float):Float
	{
		var mult:Float = getSubValue("mult") / (Note.swagWidth * 2);
		var xVal:Float = FlxMath.fastSin(((curPos * 0.45) + getSubValue("yoffset")) * Math.PI * mult);
		xVal = Math.floor(xVal) + 0.5 + getSubValue("xoffset");
		return xVal;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += squareMath(lane, Conductor.songPosition) * value;
	}
}

