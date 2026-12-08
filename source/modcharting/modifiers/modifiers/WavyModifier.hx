package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

class WavyModifier extends BaseModifier
{
	public function new(name:String = "Wavy")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("speed", 1.0);
		subValues.set("desync", 0.2);
		subValues.set("time_add", 0.0);
		subValues.set("timertype", 0.0);
		subValues.set("oldmath", 0.0);
		subValues.set("useAlt", 0.0);
		subValues.set("legacy", 0.0);
	}

	public function wavyMath(lane:Int):Float
	{
		var legacy:Bool = getSubValue("legacy") >= 0.5;
		var oldMath:Bool = getSubValue("oldmath") >= 0.5;
		var usesAlt:Bool = getSubValue("useAlt") >= 0.5;

		var speed:Float = getSubValue("speed");
		var add:Float = getSubValue("time_add");
		var desync:Float = getSubValue("desync");
		var timerType:Float = getSubValue("timertype");

		var returnValue:Float = 0.0;

		if (!legacy)
		{
			if (oldMath)
			{
				var t:Float = ((manager.getCurrentBeat() + add / Conductor.stepCrochet) * speed) + (lane * desync);
				if (!usesAlt)
					returnValue = value * (FlxMath.fastSin(t * Math.PI) * Note.swagWidth / 2);
				else
					returnValue = value * (FlxMath.fastCos(t * Math.PI) * Note.swagWidth / 2);
			}
			else
			{
				var time:Float = (timerType >= 0.5 ? manager.getCurrentBeat() : Conductor.songPosition * 0.001);
				time *= speed;
				time += add;
				if (!usesAlt)
					returnValue = value * FlxMath.fastSin(time + (lane * desync) * Math.PI) * (Note.swagWidth / 2);
				else
					returnValue = value * FlxMath.fastCos(time + (lane * desync) * Math.PI) * (Note.swagWidth / 2);
			}
		}
		else
		{
			if (usesAlt)
				returnValue = 260 * value * FlxMath.fastCos((Conductor.songPosition * speed * 0.0008) + (lane / 4)) * 0.2;
			else
				returnValue = 260 * value * FlxMath.fastSin((Conductor.songPosition * speed * 0.0008) + (lane / 4)) * 0.2;
		}

		return returnValue;
	}

	public function tanWavyMath(lane:Int):Float
	{
		var legacy:Bool = getSubValue("legacy") >= 0.5;
		var oldMath:Bool = getSubValue("oldmath") >= 0.5;
		var usesAlt:Bool = getSubValue("useAlt") >= 0.5;

		var speed:Float = getSubValue("speed");
		var add:Float = getSubValue("time_add");
		var desync:Float = getSubValue("desync");
		var timerType:Float = getSubValue("timertype");

		var returnValue:Float = 0.0;

		if (!legacy)
		{
			if (oldMath)
			{
				var t:Float = ((manager.getCurrentBeat() + add / Conductor.stepCrochet) * speed) + (lane * desync);
				if (!usesAlt)
					returnValue = value * (Math.tan(t * Math.PI) * Note.swagWidth / 2);
				else
					returnValue = value * (1 / Math.sin(t * Math.PI) * Note.swagWidth / 2);
			}
			else
			{
				var time:Float = (timerType >= 0.5 ? manager.getCurrentBeat() : Conductor.songPosition * 0.001);
				time *= speed;
				time += add;
				if (!usesAlt)
					returnValue = value * Math.tan(time + (lane * desync) * Math.PI) * (Note.swagWidth / 2);
				else
					returnValue = value * (1 / Math.sin(time + (lane * desync) * Math.PI) * (Note.swagWidth / 2));
			}
		}
		else
		{
			if (usesAlt)
				returnValue = 260 * value * (1 / Math.sin((Conductor.songPosition * speed * 0.0008) + (lane / 4))) * 0.2;
			else
				returnValue = 260 * value * Math.tan((Conductor.songPosition * speed * 0.0008) + (lane / 4)) * 0.2;
		}

		return returnValue;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += wavyMath(lane);
	}
}

