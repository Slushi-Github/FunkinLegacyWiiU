package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;

class TornadoXModifier extends BaseModifier
{
	public function new()
	{
		super("TornadoX");
	}

	override public function initDefaults():Void
	{
		subValues.set('speed', 1.0);
		subValues.set('offset', 0.0);
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		result.x += value * tornadoMath(lane, beat);
	}

	public function tornadoMath(lane:Int, beat:Float):Float
	{
		var columnPhaseShift = Math.PI / 3;
		var phaseShift = beat * getSubValue('speed') * 10.0 + lane * columnPhaseShift;
		var returnToZeroOffset = (-Math.cos(-columnPhaseShift) + 1) / 2 * 3;

		return (-Math.cos(phaseShift - columnPhaseShift) + 1) / 2 * 30 - returnToZeroOffset;
	}
}
