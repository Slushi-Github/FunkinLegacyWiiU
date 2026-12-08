package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagScaleXModifier extends ZigZagModifier
{
	public function new() super("ZigZagScaleX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleX += ((zigZagMath(lane, Conductor.songPosition) * (value * 0.01)) - 1);
}

