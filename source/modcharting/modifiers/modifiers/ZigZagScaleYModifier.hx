package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagScaleYModifier extends ZigZagModifier
{
	public function new() super("ZigZagScaleY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleY += ((zigZagMath(lane, Conductor.songPosition) * (value * 0.01)) - 1);
}
