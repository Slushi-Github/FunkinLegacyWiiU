package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagAngleModifier extends ZigZagModifier
{
	public function new() super("ZigZagAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += zigZagMath(lane, Conductor.songPosition) * value;
}

