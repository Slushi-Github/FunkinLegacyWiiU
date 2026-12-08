package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class DigitalModifier extends BaseModifier
{
	public function new(name:String = "Digital")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("mult", 1.0);
		subValues.set("steps", 4.0);
	}

	public function digitalMath(curPos:Float):Float
	{
		var s:Float = getSubValue("steps") / 2;
		var funny:Float = FlxMath.fastSin((curPos * 0.45) * Math.PI * getSubValue("mult") / 250) * s;
		funny = Math.floor(funny);
		return funny / s;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += (digitalMath(Conductor.songPosition) * value) * (Note.swagWidth / 2.0);
	}
}

