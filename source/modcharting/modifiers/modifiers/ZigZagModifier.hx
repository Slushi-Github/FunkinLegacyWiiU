package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class ZigZagModifier extends BaseModifier
{
	public function new(name:String = "ZigZag")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("mult", 1.0);
	}

	public function zigZagMath(lane:Int, curPos:Float):Float
	{
		var mult:Float = Note.swagWidth * getSubValue("mult");
		var mm:Float = mult * 2;
		var p:Float = curPos * 0.45;
		if (p < 0)
		{
			p *= -1;
			p += mult;
		}

		var ppp:Float = p + (mult / 2);
		var funny:Float = (ppp + mult) % mm;
		var result:Float = funny - mult;

		if (ppp % mm * 2 >= mm)
			result *= -1;
		result -= mult / 2;
		return result;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += zigZagMath(lane, Conductor.songPosition) * value;
	}
}

