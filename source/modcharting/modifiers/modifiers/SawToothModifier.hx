package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

class SawToothModifier extends BaseModifier
{
	public function new(name:String = "SawTooth")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("mult", 1.0);
	}

	public static inline function mod(a:Float, b:Float):Float
	{
		b = Math.abs(b);
		return a - b * Math.floor(a / b);
	}

	public function sawToothMath(lane:Int, curPos:Float):Float
	{
		return mod(curPos * 0.45, Note.swagWidth * getSubValue("mult"));
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += sawToothMath(lane, Conductor.songPosition) * value;
	}
}

