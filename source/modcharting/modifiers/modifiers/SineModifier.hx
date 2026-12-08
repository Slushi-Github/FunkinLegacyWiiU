package modcharting.modifiers.modifiers;

import flixel.FlxG;
import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class SineModifier extends BaseModifier
{
	public function new(name:String = "Sine")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("speed", 1.0);
	}

	public function sineMath(lane:Int):Float
	{
		var keyCount = manager.getKeyCount(strumLineIndex == -1 ? 0 : strumLineIndex);
		return value * (FlxMath.fastSin(((Conductor.songPosition * 0.001)
			+ ((lane % keyCount) * 0.2) * (10 / FlxG.height)) * (getSubValue("speed") * 0.2)) * Note.swagWidth * 0.5);
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += sineMath(lane);
	}
}

