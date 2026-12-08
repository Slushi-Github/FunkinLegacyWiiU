package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagScaleModifier extends ZigZagModifier
{
	public function new() super("ZigZagScale");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var m:Float = (zigZagMath(lane, Conductor.songPosition) * (value * 0.01)) - 1;
		result.scaleX += m;
		result.scaleY += m;
	}
}

