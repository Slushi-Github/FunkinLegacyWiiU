package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagYModifier extends ZigZagModifier
{
	public function new() super("ZigZagY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += zigZagMath(lane, Conductor.songPosition) * value;
}

