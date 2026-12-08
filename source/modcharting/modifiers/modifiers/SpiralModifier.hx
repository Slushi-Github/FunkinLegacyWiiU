package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class SpiralModifier extends BaseModifier
{
	public function new(name:String = "Spiral")
	{
		super(name);
	}

	override public function initDefaults():Void
	{
		subValues.set("offset", 0.0);
		subValues.set("mult", 0.05);
		subValues.set("force", 0.0);
		subValues.set("useAlt", 0.0);
	}

	public function spiralMath(curPos:Float):Float
	{
		curPos *= -0.1;
		var curposWithOffset:Float = curPos - getSubValue("offset");

		if (getSubValue("useAlt") > 0.5)
			return (Math.cos(curposWithOffset * Math.PI * getSubValue("mult")) * curPos * curPos) * value / 100;
		return (Math.sin(curposWithOffset * Math.PI * getSubValue("mult")) * curPos * curPos) * value / 100;
	}

	public function spiralPos():Float
	{
		return Conductor.songPosition * 0.001;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += spiralMath(spiralPos());
	}
}

